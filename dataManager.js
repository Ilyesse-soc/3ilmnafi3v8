// 💾 SYSTÈME DE PERSISTANCE SIMPLE POUR O2SWITCH
// Fichier: data/dataManager.js

const fs = require('fs');
const path = require('path');

// 📁 CHEMINS DES FICHIERS DE DONNÉES
const DATA_DIR = path.join(__dirname, '../data');
const FOLLOWS_FILE = path.join(DATA_DIR, 'follows.json');
const NOTIFICATIONS_FILE = path.join(DATA_DIR, 'notifications.json');
const USERS_FILE = path.join(DATA_DIR, 'users.json');

// ==========================================
// 🔧 FONCTIONS UTILITAIRES
// ==========================================

// Créer le dossier data s'il n'existe pas
function ensureDataDir() {
  if (!fs.existsSync(DATA_DIR)) {
    fs.mkdirSync(DATA_DIR, { recursive: true });
    console.log('📁 Dossier data créé');
  }
}

// Lire un fichier JSON de manière sécurisée
function readJSONFile(filePath, defaultValue = []) {
  try {
    if (fs.existsSync(filePath)) {
      const data = fs.readFileSync(filePath, 'utf8');
      return JSON.parse(data);
    }
    return defaultValue;
  } catch (error) {
    console.error(`❌ Erreur lecture ${filePath}:`, error);
    return defaultValue;
  }
}

// Écrire un fichier JSON de manière sécurisée
function writeJSONFile(filePath, data) {
  try {
    ensureDataDir();
    fs.writeFileSync(filePath, JSON.stringify(data, null, 2), 'utf8');
    return true;
  } catch (error) {
    console.error(`❌ Erreur écriture ${filePath}:`, error);
    return false;
  }
}

// ==========================================
// 📋 GESTION DES DONNÉES FOLLOWS
// ==========================================

// Charger les données de suivi
function loadFollows() {
  const follows = readJSONFile(FOLLOWS_FILE, []);
  console.log(`📋 ${follows.length} relations de suivi chargées`);
  return follows;
}

// Sauvegarder les données de suivi
function saveFollows(followsData) {
  const success = writeJSONFile(FOLLOWS_FILE, followsData);
  if (success) {
    console.log(`💾 ${followsData.length} relations de suivi sauvegardées`);
  }
  return success;
}

// Ajouter une relation de suivi
function addFollow(fromUserId, toUserId) {
  const follows = loadFollows();
  
  // Vérifier si la relation existe déjà
  const exists = follows.find(f => f.from_user_id === fromUserId && f.to_user_id === toUserId);
  if (exists) {
    return { success: false, message: 'Relation existante' };
  }
  
  // Ajouter la nouvelle relation
  const newFollow = {
    from_user_id: fromUserId,
    to_user_id: toUserId,
    created_at: new Date().toISOString()
  };
  
  follows.push(newFollow);
  const saved = saveFollows(follows);
  
  return { 
    success: saved, 
    message: saved ? 'Relation ajoutée' : 'Erreur sauvegarde',
    data: newFollow
  };
}

// Supprimer une relation de suivi
function removeFollow(fromUserId, toUserId) {
  const follows = loadFollows();
  const initialLength = follows.length;
  
  const updatedFollows = follows.filter(f => 
    !(f.from_user_id === fromUserId && f.to_user_id === toUserId)
  );
  
  const wasRemoved = updatedFollows.length < initialLength;
  
  if (wasRemoved) {
    const saved = saveFollows(updatedFollows);
    return { 
      success: saved, 
      message: saved ? 'Relation supprimée' : 'Erreur sauvegarde',
      removed: true
    };
  }
  
  return { success: true, message: 'Relation inexistante', removed: false };
}

// Obtenir les statistiques de suivi d'un utilisateur
function getFollowStats(userId) {
  const follows = loadFollows();
  
  const followersCount = follows.filter(f => f.to_user_id === userId).length;
  const followingCount = follows.filter(f => f.from_user_id === userId).length;
  
  return {
    user_id: userId,
    followers: followersCount,
    following: followingCount
  };
}

// Obtenir la liste des utilisateurs suivis
function getFollowing(userId) {
  const follows = loadFollows();
  return follows
    .filter(f => f.from_user_id === userId)
    .map(f => ({
      user_id: f.to_user_id,
      followed_since: f.created_at
    }));
}

// Obtenir la liste des followers
function getFollowers(userId) {
  const follows = loadFollows();
  return follows
    .filter(f => f.to_user_id === userId)
    .map(f => ({
      user_id: f.from_user_id,
      following_since: f.created_at
    }));
}

// ==========================================
// 🔔 GESTION DES NOTIFICATIONS
// ==========================================

// Générer un ID unique
function generateId() {
  return Date.now().toString() + Math.random().toString(36).substr(2, 5);
}

// Charger les notifications
function loadNotifications() {
  const notifications = readJSONFile(NOTIFICATIONS_FILE, []);
  console.log(`🔔 ${notifications.length} notifications chargées`);
  return notifications;
}

// Sauvegarder les notifications
function saveNotifications(notificationsData) {
  const success = writeJSONFile(NOTIFICATIONS_FILE, notificationsData);
  if (success) {
    console.log(`💾 ${notificationsData.length} notifications sauvegardées`);
  }
  return success;
}

// Ajouter une notification
function addNotification(userId, type, title, message, data = {}) {
  const notifications = loadNotifications();
  
  const newNotification = {
    id: generateId(),
    user_id: userId,
    type: type,
    title: title,
    message: message,
    data: data,
    is_read: false,
    created_at: new Date().toISOString()
  };
  
  notifications.push(newNotification);
  const saved = saveNotifications(notifications);
  
  return {
    success: saved,
    data: saved ? newNotification : null
  };
}

// Obtenir les notifications d'un utilisateur
function getUserNotifications(userId, limit = 20, unreadOnly = false) {
  const notifications = loadNotifications();
  
  let userNotifications = notifications.filter(n => n.user_id === userId);
  
  if (unreadOnly) {
    userNotifications = userNotifications.filter(n => !n.is_read);
  }
  
  // Trier par date (plus récent en premier)
  userNotifications.sort((a, b) => new Date(b.created_at) - new Date(a.created_at));
  
  // Limiter les résultats
  return userNotifications.slice(0, limit);
}

// Marquer une notification comme lue
function markNotificationAsRead(notificationId, userId) {
  const notifications = loadNotifications();
  
  const notification = notifications.find(n => n.id === notificationId && n.user_id === userId);
  
  if (notification) {
    notification.is_read = true;
    const saved = saveNotifications(notifications);
    return { success: saved, message: 'Notification marquée comme lue' };
  }
  
  return { success: false, message: 'Notification introuvable' };
}

// Supprimer une notification
function deleteNotification(notificationId, userId) {
  try {
    const notifications = loadNotifications();
    const index = notifications.findIndex(n => n.id === notificationId && n.user_id === userId);
    
    if (index !== -1) {
      notifications.splice(index, 1);
      saveNotifications(notifications);
      return { success: true, message: 'Notification supprimée' };
    }
    
    return { success: false, message: 'Notification introuvable' };
  } catch (error) {
    console.error('❌ DataManager deleteNotification:', error);
    return { success: false, message: 'Erreur lors de la suppression' };
  }
}

// Marquer toutes les notifications d'un utilisateur comme lues
function markAllNotificationsAsRead(userId) {
  try {
    const notifications = loadNotifications();
    let markedCount = 0;
    
    notifications.forEach(notification => {
      if (notification.user_id === userId && !notification.is_read) {
        notification.is_read = true;
        markedCount++;
      }
    });
    
    saveNotifications(notifications);
    return { success: true, marked_count: markedCount };
  } catch (error) {
    console.error('❌ DataManager markAllNotificationsAsRead:', error);
    return { success: false, marked_count: 0 };
  }
}

// ==========================================
// 👤 GESTION DES UTILISATEURS (SIMPLE)
// ==========================================

// Charger les utilisateurs - VERSION CORRIGÉE pour utiliser les vrais utilisateurs
function loadUsers() {
  // 🔧 SOLUTION TEMPORAIRE: Utiliser les utilisateurs factices qui correspondent aux vrais formats
  // Cette fonction devra être remplacée par un appel à votre vraie base de données
  
  const realFormatUsers = [
    // Utilisateurs avec le format réel de votre base
    { id: "09957837-87cb-4db2-a5ad-b3cc1db7d2ec", username: "Mohammed;Mohammed;3", email: "mohammed@example.com" },
    { id: "8a253571-321a-48c0-b0ba-5b4b90779a59", username: "/adminTest;adminTest;0;admin", email: "admin@example.com" },
    { id: "2622ace8-cf4a-4111-87dd-6c808e536172", username: "3imnafi3;M19962006m!;3", email: "3imnafi3@example.com" },
    { id: "ad15f566-3242-4c5d-914e-6bbaf86e102d", username: "3ilmnafi3;M19962006m;3", email: "3ilmnafi3@example.com" },
    { id: "ad8e2d0a-f761-4cf0-87b9-1ad46ac48765", username: "salafi83;M19962006m;3", email: "mty@hotmail.com" },
    { id: "abc38935-94cd-4b2d-b29b-d9a7601c3b3c", username: "salafi83;M19962006m;4", email: "azerty@gmail.com" }
  ];
  
  console.log(`👤 ${realFormatUsers.length} utilisateurs chargés (format réel)`);
  return realFormatUsers;
}

// Sauvegarder les utilisateurs
function saveUsers(usersData) {
  const success = writeJSONFile(USERS_FILE, usersData);
  if (success) {
    console.log(`💾 ${usersData.length} utilisateurs sauvegardés`);
  }
  return success;
}

// ==========================================
// 🧹 MAINTENANCE DES DONNÉES
// ==========================================

// Nettoyer les anciennes notifications (plus de 30 jours)
function cleanOldNotifications() {
  const notifications = loadNotifications();
  const thirtyDaysAgo = new Date(Date.now() - 30 * 24 * 60 * 60 * 1000);
  
  const cleanNotifications = notifications.filter(n => 
    new Date(n.created_at) > thirtyDaysAgo
  );
  
  if (cleanNotifications.length < notifications.length) {
    const saved = saveNotifications(cleanNotifications);
    const cleaned = notifications.length - cleanNotifications.length;
    console.log(`🧹 ${cleaned} anciennes notifications supprimées`);
    return { success: saved, cleaned: cleaned };
  }
  
  return { success: true, cleaned: 0 };
}

// Obtenir les statistiques globales
function getGlobalStats() {
  const follows = loadFollows();
  const notifications = loadNotifications();
  const users = loadUsers();
  
  return {
    total_users: users.length,
    total_follows: follows.length,
    total_notifications: notifications.length,
    unread_notifications: notifications.filter(n => !n.is_read).length,
    last_updated: new Date().toISOString()
  };
}

// ==========================================
// 📤 EXPORT DES FONCTIONS
// ==========================================

module.exports = {
  // Follows
  loadFollows,
  saveFollows,
  addFollow,
  removeFollow,
  getFollowStats,
  getFollowing,
  getFollowers,
  
  // Notifications
  loadNotifications,
  saveNotifications,
  addNotification,
  getUserNotifications,
  markNotificationAsRead,
  deleteNotification,
  markAllNotificationsAsRead,
  
  // Users
  loadUsers,
  saveUsers,
  
  // Maintenance
  cleanOldNotifications,
  getGlobalStats,
  
  // Utilitaires
  generateId
};