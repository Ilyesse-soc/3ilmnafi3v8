// 🔔 API pour gérer les notifications utilisateur
// Fichier: routes/notificationRoute.js
// Compatible avec l'hébergement O2Switch

const express = require('express');
const dataManager = require('../dataManager');
const router = express.Router();

// Fonction utilitaire pour extraire le nom d'utilisateur
function extractUsername(rawUsername) {
  if (!rawUsername) return 'Inconnu';
  return rawUsername.split(';')[0] || 'Inconnu';
}

// ==========================================
// 🔔 ROUTES NOTIFICATIONS
// ==========================================

// GET /api/notifications/:userId - Récupérer les notifications d'un utilisateur
router.get('/notifications/:userId', (req, res) => {
  try {
    const { userId } = req.params;
    const { limit = 20, unread_only = false } = req.query;
    
    console.log(`📬 [NOTIFICATIONS] Récupération pour utilisateur: ${userId}`);
    
    const userNotifications = dataManager.getUserNotifications(
      userId, 
      parseInt(limit), 
      unread_only === 'true'
    );

    // Enrichir les notifications avec les infos utilisateur
    const users = dataManager.loadUsers();
    const enrichedNotifications = userNotifications.map(notification => {
      const fromUser = users.find(u => u.id === notification.from_user_id);
      return {
        ...notification,
        from_username: fromUser ? extractUsername(fromUser.username) : 'Utilisateur inconnu'
      };
    });

    console.log(`✅ [NOTIFICATIONS] ${enrichedNotifications.length} notification(s) trouvée(s)`);

    res.json({
      success: true,
      data: enrichedNotifications,
      count: enrichedNotifications.length
    });

  } catch (error) {
    console.error('❌ [NOTIFICATIONS] Erreur:', error);
    res.status(500).json({
      success: false,
      message: 'Erreur serveur lors de la récupération des notifications'
    });
  }
});

// PUT /api/notifications/:notificationId/read - Marquer une notification comme lue
router.put('/notifications/:notificationId/read', (req, res) => {
  try {
    const { notificationId } = req.params;
    const { userId } = req.body;
    
    console.log(`📖 [MARK_READ] Marquage notification ${notificationId} pour user ${userId}`);
    
    if (!userId) {
      return res.status(400).json({
        success: false,
        message: 'userId requis'
      });
    }
    
    const result = dataManager.markNotificationAsRead(notificationId, userId);
    
    if (result.success) {
      console.log(`✅ [MARK_READ] Notification ${notificationId} marquée comme lue`);
      res.json(result);
    } else {
      console.log(`❌ [MARK_READ] Notification ${notificationId} non trouvée`);
      res.status(404).json(result);
    }

  } catch (error) {
    console.error('❌ [MARK_READ] Erreur:', error);
    res.status(500).json({
      success: false,
      message: 'Erreur serveur'
    });
  }
});

// GET /api/notifications/:userId/count - Compter les notifications non lues
router.get('/notifications/:userId/count', (req, res) => {
  try {
    const { userId } = req.params;
    
    console.log(`🔢 [COUNT] Comptage notifications non lues pour: ${userId}`);
    
    const unreadNotifications = dataManager.getUserNotifications(userId, 1000, true);
    const count = unreadNotifications.length;

    console.log(`✅ [COUNT] ${count} notification(s) non lue(s)`);

    res.json({
      success: true,
      unread_count: count
    });

  } catch (error) {
    console.error('❌ [COUNT] Erreur:', error);
    res.status(500).json({
      success: false,
      message: 'Erreur serveur'
    });
  }
});

// DELETE /api/notifications/:notificationId - Supprimer une notification
router.delete('/notifications/:notificationId', (req, res) => {
  try {
    const { notificationId } = req.params;
    const { userId } = req.body;
    
    console.log(`🗑️ [DELETE] Suppression notification ${notificationId} pour user ${userId}`);
    
    if (!userId) {
      return res.status(400).json({
        success: false,
        message: 'userId requis'
      });
    }
    
    const result = dataManager.deleteNotification(notificationId, userId);
    
    if (result.success) {
      console.log(`✅ [DELETE] Notification ${notificationId} supprimée`);
      res.json(result);
    } else {
      console.log(`❌ [DELETE] Notification ${notificationId} non trouvée`);
      res.status(404).json(result);
    }

  } catch (error) {
    console.error('❌ [DELETE] Erreur:', error);
    res.status(500).json({
      success: false,
      message: 'Erreur serveur'
    });
  }
});

// POST /api/notifications/mark-all-read - Marquer toutes les notifications comme lues
router.post('/notifications/mark-all-read', (req, res) => {
  try {
    const { userId } = req.body;
    
    console.log(`📖 [MARK_ALL] Marquage toutes notifications pour user: ${userId}`);
    
    if (!userId) {
      return res.status(400).json({
        success: false,
        message: 'userId requis'
      });
    }
    
    const result = dataManager.markAllNotificationsAsRead(userId);
    
    console.log(`✅ [MARK_ALL] ${result.marked_count} notification(s) marquée(s) comme lues`);
    
    res.json({
      success: true,
      message: `${result.marked_count} notification(s) marquée(s) comme lues`,
      marked_count: result.marked_count
    });

  } catch (error) {
    console.error('❌ [MARK_ALL] Erreur:', error);
    res.status(500).json({
      success: false,
      message: 'Erreur serveur'
    });
  }
});

module.exports = router;