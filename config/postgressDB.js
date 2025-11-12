require("dotenv").config();
const { Sequelize } = require('sequelize');

console.log("[DB] Configuration de la base de données PostgreSQL...");

// Configuration de la base de données depuis les variables d'environnement
const sequelize = new Sequelize(
  process.env.DB_NAME || 'ilmnafi3_db', 
  process.env.DB_USER || 'postgres',
  process.env.DB_PASS || 'password',
  {
    host: process.env.DB_HOST || 'localhost',
    port: process.env.DB_PORT || 5432,
    dialect: 'postgres',
    logging: (sql) => console.log("[SQL]", sql.substring(0, 100) + "..."),
    pool: {
      max: 5,
      min: 0,
      acquire: 30000,
      idle: 10000
    }
  }
);

// Fonction de connexion
const connection = async () => {
  try {
    await sequelize.authenticate();
    console.log("[OK] Connexion PostgreSQL réussie");
    
    // Créer les tables nécessaires si elles n'existent pas
    await initializeTables();
    
  } catch (error) {
    console.error("[ERROR] Impossible de se connecter à PostgreSQL:", error.message);
    throw error;
  }
};

// Initialiser les tables principales
async function initializeTables() {
  try {
    console.log("[DB] Création des tables si nécessaires...");

    // Table des utilisateurs
    await sequelize.query(`
      CREATE TABLE IF NOT EXISTS users (
        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        username VARCHAR(255) UNIQUE NOT NULL,
        email VARCHAR(255) UNIQUE NOT NULL,
        password VARCHAR(255) NOT NULL,
        profile_image TEXT,
        bio TEXT,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      );
    `);

    // Table des vidéos
    await sequelize.query(`
      CREATE TABLE IF NOT EXISTS videos (
        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        title VARCHAR(255) NOT NULL,
        description TEXT,
        video_url TEXT,
        image_url TEXT,
        uploader_id UUID REFERENCES users(id) ON DELETE CASCADE,
        theme_id UUID,
        is_valid BOOLEAN DEFAULT false,
        likes_count INTEGER DEFAULT 0,
        views_count INTEGER DEFAULT 0,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      );
    `);

    // Table des likes sur vidéos
    await sequelize.query(`
      CREATE TABLE IF NOT EXISTS video_likes (
        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        user_id UUID REFERENCES users(id) ON DELETE CASCADE,
        video_id UUID REFERENCES videos(id) ON DELETE CASCADE,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        UNIQUE(user_id, video_id)
      );
    `);

    // Table des likes sur profils
    await sequelize.query(`
      CREATE TABLE IF NOT EXISTS profile_likes (
        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        user_id UUID REFERENCES users(id) ON DELETE CASCADE,
        profile_id UUID REFERENCES users(id) ON DELETE CASCADE,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        UNIQUE(user_id, profile_id)
      );
    `);

    // Table des relations de suivi
    await sequelize.query(`
      CREATE TABLE IF NOT EXISTS follows (
        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        follower_id UUID REFERENCES users(id) ON DELETE CASCADE,
        followed_id UUID REFERENCES users(id) ON DELETE CASCADE,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        UNIQUE(follower_id, followed_id)
      );
    `);

    // Index pour les performances
    await sequelize.query(`
      CREATE INDEX IF NOT EXISTS idx_videos_uploader ON videos(uploader_id);
      CREATE INDEX IF NOT EXISTS idx_video_likes_user ON video_likes(user_id);
      CREATE INDEX IF NOT EXISTS idx_video_likes_video ON video_likes(video_id);
      CREATE INDEX IF NOT EXISTS idx_follows_follower ON follows(follower_id);
      CREATE INDEX IF NOT EXISTS idx_follows_followed ON follows(followed_id);
    `);

    console.log("[OK] Tables créées avec succès");

  } catch (error) {
    console.error("[ERROR] Erreur lors de la création des tables:", error.message);
  }
}

// Fonction pour récupérer les vraies statistiques d'un utilisateur
async function getUserRealStats(userId) {
  try {
    console.log(`[STATS] Récupération des vraies stats pour ${userId}`);

    // 1. Compter les vidéos uploadées par l'utilisateur
    const [videoStats] = await sequelize.query(
      'SELECT COUNT(*) as videos_count FROM videos WHERE uploader_id = :userId AND is_valid = true',
      { 
        replacements: { userId }, 
        type: sequelize.QueryTypes.SELECT 
      }
    );

    // 2. Compter les likes reçus sur toutes ses vidéos
    const [likeStats] = await sequelize.query(`
      SELECT COUNT(vl.*) as likes_received 
      FROM video_likes vl 
      INNER JOIN videos v ON vl.video_id = v.id 
      WHERE v.uploader_id = :userId AND v.is_valid = true
    `, { 
        replacements: { userId }, 
        type: sequelize.QueryTypes.SELECT 
      }
    );

    // 3. Compter ses followers
    const [followerStats] = await sequelize.query(
      'SELECT COUNT(*) as followers_count FROM follows WHERE followed_id = :userId',
      { 
        replacements: { userId }, 
        type: sequelize.QueryTypes.SELECT 
      }
    );

    // 4. Compter combien il suit
    const [followingStats] = await sequelize.query(
      'SELECT COUNT(*) as following_count FROM follows WHERE follower_id = :userId',
      { 
        replacements: { userId }, 
        type: sequelize.QueryTypes.SELECT 
      }
    );

    const stats = {
      videos: parseInt(videoStats?.videos_count || 0),
      likes: parseInt(likeStats?.likes_received || 0),
      followers: parseInt(followerStats?.followers_count || 0),
      following: parseInt(followingStats?.following_count || 0)
    };

    // Calculer le score selon la formule officielle
    stats.score = (stats.videos * 10) + (stats.likes * 2) + (stats.followers * 5);

    console.log(`[OK] Stats réelles pour ${userId}:`, stats);
    return stats;

  } catch (error) {
    console.error(`[ERROR] Erreur récupération stats pour ${userId}:`, error.message);
    throw error;
  }
}

module.exports = {
  sequelize,
  connection,
  getUserRealStats,
  initializeTables
};