-- 📋 STRUCTURE DE BASE DE DONNÉES POUR LE SYSTÈME DE SUIVI
-- Fichier: database_schema_follow.sql

-- ==========================================
-- TABLE PRINCIPALE: RELATIONS DE SUIVI
-- ==========================================

CREATE TABLE IF NOT EXISTS follows (
  id INT AUTO_INCREMENT PRIMARY KEY,
  from_user_id VARCHAR(36) NOT NULL COMMENT 'ID de l\'utilisateur qui suit',
  to_user_id VARCHAR(36) NOT NULL COMMENT 'ID de l\'utilisateur suivi',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Date de début du suivi',
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  
  -- CONTRAINTES
  UNIQUE KEY unique_follow (from_user_id, to_user_id) COMMENT 'Éviter les doublons de suivi',
  
  -- INDEX POUR PERFORMANCES
  INDEX idx_from_user (from_user_id) COMMENT 'Recherche rapide par utilisateur qui suit',
  INDEX idx_to_user (to_user_id) COMMENT 'Recherche rapide par utilisateur suivi',
  INDEX idx_created_at (created_at) COMMENT 'Tri chronologique'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Relations de suivi entre utilisateurs';

-- ==========================================
-- TABLE: NOTIFICATIONS (OPTIONNELLE)
-- ==========================================

CREATE TABLE IF NOT EXISTS notifications (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id VARCHAR(36) NOT NULL COMMENT 'Utilisateur qui reçoit la notification',
  type ENUM('follow', 'like', 'comment', 'mention', 'video_upload') NOT NULL COMMENT 'Type de notification',
  title VARCHAR(255) NOT NULL COMMENT 'Titre de la notification',
  message TEXT NOT NULL COMMENT 'Contenu de la notification',
  data JSON COMMENT 'Données supplémentaires en format JSON',
  is_read BOOLEAN DEFAULT FALSE COMMENT 'Notification lue ou non',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  
  -- INDEX POUR PERFORMANCES
  INDEX idx_user_id (user_id) COMMENT 'Recherche par utilisateur',
  INDEX idx_type (type) COMMENT 'Filtrage par type',
  INDEX idx_is_read (is_read) COMMENT 'Filtrage lues/non lues',
  INDEX idx_created_at (created_at) COMMENT 'Tri chronologique'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Notifications système';

-- ==========================================
-- TABLE: TOKENS PUSH (OPTIONNELLE)
-- ==========================================

CREATE TABLE IF NOT EXISTS push_tokens (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id VARCHAR(36) NOT NULL COMMENT 'Utilisateur propriétaire du token',
  token VARCHAR(500) NOT NULL COMMENT 'Token de notification push',
  platform ENUM('ios', 'android', 'web') NOT NULL COMMENT 'Plateforme mobile',
  is_active BOOLEAN DEFAULT TRUE COMMENT 'Token actif ou expiré',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  
  -- CONTRAINTES
  UNIQUE KEY unique_user_token (user_id, token) COMMENT 'Éviter les doublons de token',
  
  -- INDEX POUR PERFORMANCES
  INDEX idx_user_id (user_id) COMMENT 'Recherche par utilisateur',
  INDEX idx_platform (platform) COMMENT 'Filtrage par plateforme'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Tokens pour notifications push';

-- ==========================================
-- DONNÉES DE TEST (OPTIONNEL)
-- ==========================================

-- Exemple de relations de suivi
-- INSERT INTO follows (from_user_id, to_user_id) VALUES 
-- ('user123', 'user456'),
-- ('user456', 'user789'),
-- ('user789', 'user123');

-- ==========================================
-- VUES UTILES POUR STATISTIQUES
-- ==========================================

-- Vue pour compter les followers/following rapidement
CREATE OR REPLACE VIEW user_follow_stats AS
SELECT 
    u.id as user_id,
    u.username,
    COALESCE(followers.count, 0) as followers_count,
    COALESCE(following.count, 0) as following_count
FROM users u
LEFT JOIN (
    SELECT to_user_id, COUNT(*) as count 
    FROM follows 
    GROUP BY to_user_id
) followers ON u.id = followers.to_user_id
LEFT JOIN (
    SELECT from_user_id, COUNT(*) as count 
    FROM follows 
    GROUP BY from_user_id
) following ON u.id = following.from_user_id;

-- ==========================================
-- PROCÉDURES STOCKÉES UTILES
-- ==========================================

DELIMITER $$

-- Procédure pour suivre un utilisateur avec vérifications
CREATE PROCEDURE FollowUser(
    IN p_from_user_id VARCHAR(36),
    IN p_to_username VARCHAR(255),
    OUT p_success BOOLEAN,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_to_user_id VARCHAR(36);
    DECLARE v_exists INT DEFAULT 0;
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION 
    BEGIN
        SET p_success = FALSE;
        SET p_message = 'Erreur base de données';
        ROLLBACK;
    END;
    
    START TRANSACTION;
    
    -- Trouver l'utilisateur cible
    SELECT id INTO v_to_user_id 
    FROM users 
    WHERE username LIKE CONCAT('%', p_to_username, '%') 
    LIMIT 1;
    
    IF v_to_user_id IS NULL THEN
        SET p_success = FALSE;
        SET p_message = 'Utilisateur cible introuvable';
        ROLLBACK;
    ELSE
        -- Vérifier si déjà suivi
        SELECT COUNT(*) INTO v_exists
        FROM follows 
        WHERE from_user_id = p_from_user_id AND to_user_id = v_to_user_id;
        
        IF v_exists > 0 THEN
            SET p_success = TRUE;
            SET p_message = 'Utilisateur déjà suivi';
            COMMIT;
        ELSE
            -- Insérer la relation
            INSERT INTO follows (from_user_id, to_user_id) 
            VALUES (p_from_user_id, v_to_user_id);
            
            SET p_success = TRUE;
            SET p_message = 'Utilisateur suivi avec succès';
            COMMIT;
        END IF;
    END IF;
END$$

-- Procédure pour ne plus suivre un utilisateur
CREATE PROCEDURE UnfollowUser(
    IN p_from_user_id VARCHAR(36),
    IN p_to_username VARCHAR(255),
    OUT p_success BOOLEAN,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_to_user_id VARCHAR(36);
    DECLARE v_deleted INT DEFAULT 0;
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION 
    BEGIN
        SET p_success = FALSE;
        SET p_message = 'Erreur base de données';
        ROLLBACK;
    END;
    
    START TRANSACTION;
    
    -- Trouver l'utilisateur cible
    SELECT id INTO v_to_user_id 
    FROM users 
    WHERE username LIKE CONCAT('%', p_to_username, '%') 
    LIMIT 1;
    
    IF v_to_user_id IS NULL THEN
        SET p_success = FALSE;
        SET p_message = 'Utilisateur cible introuvable';
        ROLLBACK;
    ELSE
        -- Supprimer la relation
        DELETE FROM follows 
        WHERE from_user_id = p_from_user_id AND to_user_id = v_to_user_id;
        
        SET v_deleted = ROW_COUNT();
        
        IF v_deleted > 0 THEN
            SET p_success = TRUE;
            SET p_message = 'Utilisateur retiré des suivis';
        ELSE
            SET p_success = TRUE;
            SET p_message = 'Vous ne suiviez pas cet utilisateur';
        END IF;
        
        COMMIT;
    END IF;
END$$

DELIMITER ;

-- ==========================================
-- REQUÊTES UTILES POUR TESTS
-- ==========================================

-- Compter tous les follows
-- SELECT COUNT(*) as total_follows FROM follows;

-- Top utilisateurs les plus suivis
-- SELECT u.username, COUNT(f.to_user_id) as followers_count
-- FROM users u
-- JOIN follows f ON u.id = f.to_user_id
-- GROUP BY u.id, u.username
-- ORDER BY followers_count DESC
-- LIMIT 10;

-- Utilisateurs qui suivent le plus de personnes
-- SELECT u.username, COUNT(f.from_user_id) as following_count
-- FROM users u
-- JOIN follows f ON u.id = f.from_user_id
-- GROUP BY u.id, u.username
-- ORDER BY following_count DESC
-- LIMIT 10;

-- Relations de suivi mutuel
-- SELECT 
--     u1.username as user1,
--     u2.username as user2
-- FROM follows f1
-- JOIN follows f2 ON f1.from_user_id = f2.to_user_id AND f1.to_user_id = f2.from_user_id
-- JOIN users u1 ON f1.from_user_id = u1.id
-- JOIN users u2 ON f1.to_user_id = u2.id
-- WHERE f1.from_user_id < f1.to_user_id; -- Éviter les doublons