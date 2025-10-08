// 🔔 API NOTIFY FOLLOW - Notifications de suivi
// Fichier: notify_follow.js

const express = require('express');
const mysql = require('mysql2/promise');

// Configuration de la base de données
const dbConfig = {
  host: 'localhost',
  user: 'your_username',
  password: 'your_password',
  database: '3ilmnafi3_db'
};

/**
 * 📋 TABLES NÉCESSAIRES DANS LA BASE DE DONNÉES :
 * 
 * CREATE TABLE IF NOT EXISTS notifications (
 *   id INT AUTO_INCREMENT PRIMARY KEY,
 *   user_id VARCHAR(36) NOT NULL,
 *   type ENUM('follow', 'like', 'comment', 'mention') NOT NULL,
 *   title VARCHAR(255) NOT NULL,
 *   message TEXT NOT NULL,
 *   data JSON,
 *   is_read BOOLEAN DEFAULT FALSE,
 *   created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 *   INDEX idx_user_id (user_id),
 *   INDEX idx_type (type),
 *   INDEX idx_created_at (created_at)
 * );
 * 
 * CREATE TABLE IF NOT EXISTS push_tokens (
 *   id INT AUTO_INCREMENT PRIMARY KEY,
 *   user_id VARCHAR(36) NOT NULL,
 *   token VARCHAR(500) NOT NULL,
 *   platform ENUM('ios', 'android', 'web') NOT NULL,
 *   created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 *   updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 *   INDEX idx_user_id (user_id)
 * );
 */

// POST /api/notify/follow - Envoyer notification de suivi
async function notifyFollow(req, res) {
  let connection;
  
  try {
    const { from, to_username } = req.body;
    
    // 🔍 VALIDATION DES PARAMÈTRES
    if (!from || !to_username) {
      return res.status(400).json({
        success: false,
        message: 'Paramètres manquants: from (ID utilisateur) et to_username requis'
      });
    }

    // 📱 LOG POUR DEBUG
    console.log(`🔔 [NOTIFY] Notification de suivi: ${from} → ${to_username}`);

    // 🔌 CONNEXION À LA BASE DE DONNÉES
    connection = await mysql.createConnection(dbConfig);

    // 🔍 RÉCUPÉRER LES INFOS DE L'UTILISATEUR QUI SUIT
    const [fromUser] = await connection.execute(
      'SELECT id, username FROM users WHERE id = ? LIMIT 1',
      [from]
    );

    if (fromUser.length === 0) {
      await connection.end();
      return res.status(404).json({
        success: false,
        message: 'Utilisateur source introuvable'
      });
    }

    // 🔍 RÉCUPÉRER LES INFOS DE L'UTILISATEUR CIBLE
    const [toUser] = await connection.execute(
      'SELECT id, username FROM users WHERE username LIKE ? LIMIT 1',
      [`%${to_username}%`]
    );

    if (toUser.length === 0) {
      await connection.end();
      return res.status(404).json({
        success: false,
        message: 'Utilisateur cible introuvable'
      });
    }

    const fromUsername = extractUsernameFromField(fromUser[0].username);
    const targetUserId = toUser[0].id;

    // 📝 CRÉER LA NOTIFICATION DANS LA BASE
    const notificationData = {
      from_user_id: from,
      from_username: fromUsername,
      action: 'follow'
    };

    const [notificationResult] = await connection.execute(`
      INSERT INTO notifications (user_id, type, title, message, data)
      VALUES (?, 'follow', ?, ?, ?)
    `, [
      targetUserId,
      'Nouveau follower',
      `${fromUsername} vous suit maintenant`,
      JSON.stringify(notificationData)
    ]);

    // 🔔 RÉCUPÉRER LES TOKENS PUSH DE L'UTILISATEUR CIBLE
    const [pushTokens] = await connection.execute(
      'SELECT token, platform FROM push_tokens WHERE user_id = ?',
      [targetUserId]
    );

    await connection.end();

    // 📲 ENVOYER LES NOTIFICATIONS PUSH (optionnel)
    if (pushTokens.length > 0) {
      await sendPushNotifications(pushTokens, {
        title: 'Nouveau follower',
        body: `${fromUsername} vous suit maintenant`,
        data: notificationData
      });
    }

    // ✅ RÉPONSE DE SUCCÈS
    console.log(`✅ [NOTIFY] Notification créée (ID: ${notificationResult.insertId})`);
    
    res.status(201).json({
      success: true,
      message: 'Notification envoyée avec succès',
      data: {
        notification_id: notificationResult.insertId,
        target_user_id: targetUserId,
        push_tokens_count: pushTokens.length
      }
    });

  } catch (error) {
    console.error('❌ [NOTIFY] Erreur:', error);
    
    if (connection) {
      await connection.end();
    }
    
    res.status(500).json({
      success: false,
      message: 'Erreur serveur lors de l\'envoi de notification',
      error: process.env.NODE_ENV === 'development' ? error.message : undefined
    });
  }
}

// 📲 FONCTION POUR ENVOYER LES PUSH NOTIFICATIONS
async function sendPushNotifications(tokens, notification) {
  // Cette fonction dépend de ton service de push notifications
  // Exemples: Firebase FCM, OneSignal, Apple Push Notifications, etc.
  
  console.log(`📲 [PUSH] Envoi de ${tokens.length} notification(s) push`);
  
  // Exemple avec Firebase FCM (décommente si tu utilises Firebase)
  /*
  const admin = require('firebase-admin');
  
  const tokensList = tokens.map(t => t.token);
  
  const message = {
    notification: {
      title: notification.title,
      body: notification.body
    },
    data: notification.data,
    tokens: tokensList
  };
  
  try {
    const response = await admin.messaging().sendMulticast(message);
    console.log(`✅ [FCM] ${response.successCount} notifications envoyées avec succès`);
    
    if (response.failureCount > 0) {
      console.log(`⚠️ [FCM] ${response.failureCount} notifications échouées`);
    }
  } catch (error) {
    console.error('❌ [FCM] Erreur envoi push:', error);
  }
  */
  
  // Pour l'instant, on simule l'envoi
  return Promise.resolve({
    sent: tokens.length,
    failed: 0
  });
}

// 📋 FONCTION BONUS: Récupérer les notifications d'un utilisateur
async function getUserNotifications(req, res) {
  let connection;
  
  try {
    const { userId } = req.params;
    const { limit = 20, offset = 0, unread_only = false } = req.query;
    
    if (!userId) {
      return res.status(400).json({
        success: false,
        message: 'ID utilisateur requis'
      });
    }

    connection = await mysql.createConnection(dbConfig);

    let whereClause = 'WHERE user_id = ?';
    let queryParams = [userId];
    
    if (unread_only === 'true') {
      whereClause += ' AND is_read = FALSE';
    }

    // 📋 RÉCUPÉRER LES NOTIFICATIONS
    const [notifications] = await connection.execute(`
      SELECT id, type, title, message, data, is_read, created_at
      FROM notifications
      ${whereClause}
      ORDER BY created_at DESC
      LIMIT ? OFFSET ?
    `, [...queryParams, parseInt(limit), parseInt(offset)]);

    // 📊 COMPTER LE TOTAL
    const [countResult] = await connection.execute(`
      SELECT COUNT(*) as total FROM notifications ${whereClause}
    `, queryParams);

    await connection.end();

    res.json({
      success: true,
      data: notifications,
      pagination: {
        total: countResult[0].total,
        limit: parseInt(limit),
        offset: parseInt(offset),
        has_more: (parseInt(offset) + notifications.length) < countResult[0].total
      }
    });

  } catch (error) {
    console.error('❌ [GET_NOTIFICATIONS] Erreur:', error);
    
    if (connection) {
      await connection.end();
    }
    
    res.status(500).json({
      success: false,
      message: 'Erreur serveur'
    });
  }
}

// 🔄 FONCTION BONUS: Marquer une notification comme lue
async function markNotificationAsRead(req, res) {
  let connection;
  
  try {
    const { notificationId } = req.params;
    const { userId } = req.body; // Pour vérifier que c'est bien son notification
    
    connection = await mysql.createConnection(dbConfig);

    const [updateResult] = await connection.execute(
      'UPDATE notifications SET is_read = TRUE WHERE id = ? AND user_id = ?',
      [notificationId, userId]
    );

    await connection.end();

    if (updateResult.affectedRows > 0) {
      res.json({
        success: true,
        message: 'Notification marquée comme lue'
      });
    } else {
      res.status(404).json({
        success: false,
        message: 'Notification introuvable'
      });
    }

  } catch (error) {
    console.error('❌ [MARK_READ] Erreur:', error);
    
    if (connection) {
      await connection.end();
    }
    
    res.status(500).json({
      success: false,
      message: 'Erreur serveur'
    });
  }
}

// 🔧 FONCTION UTILITAIRE: Extraire le nom d'utilisateur du champ username
function extractUsernameFromField(usernameField) {
  // Le format dans la BD est souvent "/username;password;email"
  if (usernameField && usernameField.includes('/') && usernameField.includes(';')) {
    const parts = usernameField.split('/')[1]?.split(';');
    return parts ? parts[0] : usernameField;
  }
  return usernameField;
}

module.exports = {
  notifyFollow,
  getUserNotifications,
  markNotificationAsRead,
  sendPushNotifications
};

// 🚀 UTILISATION DANS EXPRESS:
/*
const { 
  notifyFollow, 
  getUserNotifications, 
  markNotificationAsRead 
} = require('./notify_follow');

app.post('/api/notify/follow', notifyFollow);
app.get('/api/users/:userId/notifications', getUserNotifications);
app.put('/api/notifications/:notificationId/read', markNotificationAsRead);
*/