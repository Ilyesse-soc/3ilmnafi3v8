// 📁 DataManager simplifié pour votre serveur existant
// Compatible avec votre structure actuelle (PostgreSQL + index-final.js)

const fs = require('fs');
const path = require('path');

// ==========================================
// 📂 GESTION DES FICHIERS DE DONNÉES
// ==========================================

const DATA_DIR = path.join(__dirname, 'data');
const FOLLOWS_FILE = path.join(DATA_DIR, 'follows.json');
const NOTIFICATIONS_FILE = path.join(DATA_DIR, 'notifications.json');

// Créer le dossier data s'il n'existe pas
if (!fs.existsSync(DATA_DIR)) {
  fs.mkdirSync(DATA_DIR, { recursive: true });
  console.log('✅ DataManager: Dossier data créé');
}

// ==========================================
// 🔧 UTILITAIRES
// ==========================================

function generateId() {
  return Date.now().toString() + Math.random().toString(36).substr(2, 9);
}

// ==========================================
// 👥 GESTION DES FOLLOWS
// ==========================================

function loadFollows() {
  try {
    if (fs.existsSync(FOLLOWS_FILE)) {
      const data = fs.readFileSync(FOLLOWS_FILE, 'utf8');
      return JSON.parse(data);
    }
  } catch (error) {
    console.error('❌ Erreur lecture follows:', error);
  }
  return [];
}

function saveFollows(follows) {
  try {
    fs.writeFileSync(FOLLOWS_FILE, JSON.stringify(follows, null, 2));
    return true;
  } catch (error) {
    console.error('❌ Erreur sauvegarde follows:', error);
    return false;
  }
}

function addFollow(fromUserId, toUserId) {
  try {
    const follows = loadFollows();
    
    // Vérifier si le follow existe déjà
    const existingFollow = follows.find(f => f.from_user_id === fromUserId && f.to_user_id === toUserId);
    if (existingFollow) {
      return { success: false, message: 'Follow already exists' };
    }
    
    const newFollow = {
      id: generateId(),
      from_user_id: fromUserId,
      to_user_id: toUserId,
      user_id: toUserId, // Pour compatibilité
      created_at: new Date().toISOString(),
      followed_since: new Date().toISOString()
    };
    
    follows.push(newFollow);
    const saved = saveFollows(follows);
    
    return { 
      success: saved, 
      message: saved ? 'Follow added successfully' : 'Failed to save follow',
      follow: newFollow
    };
  } catch (error) {
    console.error('❌ Erreur addFollow:', error);
    return { success: false, message: 'Error adding follow' };
  }
}

function removeFollow(fromUserId, toUserId) {
  try {
    const follows = loadFollows();
    const initialLength = follows.length;
    
    // Filtrer pour retirer le follow
    const updatedFollows = follows.filter(f => 
      !(f.from_user_id === fromUserId && f.to_user_id === toUserId)
    );
    
    if (updatedFollows.length === initialLength) {
      return { success: false, message: 'Follow not found' };
    }
    
    const saved = saveFollows(updatedFollows);
    return { 
      success: saved, 
      message: saved ? 'Unfollow successful' : 'Failed to save changes'
    };
  } catch (error) {
    console.error('❌ Erreur removeFollow:', error);
    return { success: false, message: 'Error removing follow' };
  }
}

function getFollowStats(userId) {
  try {
    const follows = loadFollows();
    const followers = follows.filter(f => f.to_user_id === userId).length;
    const following = follows.filter(f => f.from_user_id === userId).length;
    
    return {
      user_id: userId,
      followers: followers,
      following: following
    };
  } catch (error) {
    console.error('❌ Erreur getFollowStats:', error);
    return { user_id: userId, followers: 0, following: 0 };
  }
}

function getFollowing(userId) {
  try {
    const follows = loadFollows();
    return follows.filter(f => f.from_user_id === userId);
  } catch (error) {
    console.error('❌ Erreur getFollowing:', error);
    return [];
  }
}

function getFollowers(userId) {
  try {
    const follows = loadFollows();
    return follows.filter(f => f.to_user_id === userId);
  } catch (error) {
    console.error('❌ Erreur getFollowers:', error);
    return [];
  }
}

// ==========================================
// 🔔 GESTION DES NOTIFICATIONS
// ==========================================

function loadNotifications() {
  try {
    if (fs.existsSync(NOTIFICATIONS_FILE)) {
      const data = fs.readFileSync(NOTIFICATIONS_FILE, 'utf8');
      return JSON.parse(data);
    }
  } catch (error) {
    console.error('❌ Erreur lecture notifications:', error);
  }
  return [];
}

function saveNotifications(notifications) {
  try {
    fs.writeFileSync(NOTIFICATIONS_FILE, JSON.stringify(notifications, null, 2));
    return true;
  } catch (error) {
    console.error('❌ Erreur sauvegarde notifications:', error);
    return false;
  }
}

function addNotification(userId, type, title, message, data = {}) {
  try {
    const notifications = loadNotifications();
    
    const newNotification = {
      id: generateId(),
      user_id: userId,
      from_user_id: data.from_user_id || null,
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
      message: saved ? 'Notification créée' : 'Erreur création notification',
      notification: saved ? newNotification : null
    };
  } catch (error) {
    console.error('❌ Erreur addNotification:', error);
    return { success: false, message: 'Erreur création notification' };
  }
}

function getUserNotifications(userId, limit = 20, unreadOnly = false) {
  try {
    const notifications = loadNotifications();
    let userNotifications = notifications.filter(n => n.user_id === userId);
    
    if (unreadOnly) {
      userNotifications = userNotifications.filter(n => !n.is_read);
    }
    
    // Trier par date (plus récent en premier)
    userNotifications.sort((a, b) => new Date(b.created_at) - new Date(a.created_at));
    
    return userNotifications.slice(0, limit);
  } catch (error) {
    console.error('❌ Erreur getUserNotifications:', error);
    return [];
  }
}

function markNotificationAsRead(notificationId, userId) {
  try {
    const notifications = loadNotifications();
    const notification = notifications.find(n => n.id === notificationId && n.user_id === userId);
    
    if (notification) {
      notification.is_read = true;
      const saved = saveNotifications(notifications);
      return { success: saved, message: 'Notification marquée comme lue' };
    }
    
    return { success: false, message: 'Notification introuvable' };
  } catch (error) {
    console.error('❌ Erreur markNotificationAsRead:', error);
    return { success: false, message: 'Erreur marquage notification' };
  }
}

// ==========================================
// 👤 GESTION DES UTILISATEURS (BASIC)
// ==========================================

// Utilisateurs de test pour que le système fonctionne
function loadUsers() {
  return [
    { id: "1", username: "admin;admin123;admin@3ilmnafi3.fr", email: "admin@3ilmnafi3.fr" },
    { id: "2", username: "john;password123;john@email.com", email: "john@email.com" },
    { id: "3", username: "marie;password456;marie@email.com", email: "marie@email.com" },
    { id: "4", username: "ahmed;password789;ahmed@email.com", email: "ahmed@email.com" }
  ];
}

function saveUsers(users) {
  // Pour l'instant, on ne sauvegarde pas les utilisateurs
  // Ils viennent de votre base PostgreSQL existante
  return true;
}

// ==========================================
// 📤 EXPORT
// ==========================================

console.log('✅ DataManager simplifié initialisé');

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
  
  // Users
  loadUsers,
  saveUsers,
  
  // Utilitaires
  generateId
};