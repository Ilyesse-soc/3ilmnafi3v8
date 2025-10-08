// 🚀 SERVEUR COMPLET AVEC TOUTES LES APIS FOLLOW/UNFOLLOW
// Fichier: server_complete.js

const express = require('express');
const cors = require('cors');
const mysql = require('mysql2/promise');

// Importer les modules API
const { followUser, getFollowing, getFollowers } = require('./api_follow');
const { unfollowUser, checkIfFollowing, getFollowStats } = require('./api_unfollow');
const { notifyFollow, getUserNotifications, markNotificationAsRead } = require('./api_notify_follow');

const app = express();
const PORT = process.env.PORT || 3000;

// ==========================================
// MIDDLEWARE
// ==========================================

app.use(cors({
  origin: '*', // En production, spécifier les domaines autorisés
  methods: ['GET', 'POST', 'PUT', 'DELETE'],
  allowedHeaders: ['Content-Type', 'Authorization']
}));

app.use(express.json({ limit: '50mb' }));
app.use(express.urlencoded({ extended: true, limit: '50mb' }));

// Middleware de logging
app.use((req, res, next) => {
  console.log(`${new Date().toISOString()} - ${req.method} ${req.path}`);
  next();
});

// ==========================================
// CONFIGURATION BASE DE DONNÉES
// ==========================================

const dbConfig = {
  host: process.env.DB_HOST || 'localhost',
  user: process.env.DB_USER || 'your_username',
  password: process.env.DB_PASSWORD || 'your_password',
  database: process.env.DB_NAME || '3ilmnafi3_db',
  connectionLimit: 10,
  acquireTimeout: 60000,
  timeout: 60000
};

// Pool de connexions
const pool = mysql.createPool(dbConfig);

// Test de connexion au démarrage
async function testDatabaseConnection() {
  try {
    const connection = await pool.getConnection();
    console.log('✅ Connexion à la base de données réussie');
    connection.release();
  } catch (error) {
    console.error('❌ Erreur de connexion à la base de données:', error);
    process.exit(1);
  }
}

// ==========================================
// ROUTES FOLLOW/UNFOLLOW SYSTÈME
// ==========================================

// 👥 FOLLOW - Suivre un utilisateur
app.post('/api/follow', followUser);

// 👥 UNFOLLOW - Ne plus suivre un utilisateur  
app.post('/api/unfollow', unfollowUser);

// 🔔 NOTIFY - Notification de suivi
app.post('/api/notify/follow', notifyFollow);

// ==========================================
// ROUTES BONUS - STATISTIQUES ET INFOS
// ==========================================

// 📋 Liste des utilisateurs suivis par un utilisateur
app.get('/api/users/:userId/following', getFollowing);

// 📋 Liste des followers d'un utilisateur
app.get('/api/users/:userId/followers', getFollowers);

// 🔍 Vérifier si un utilisateur en suit un autre
app.get('/api/follow/check/:fromUserId/:toUserId', checkIfFollowing);

// 📊 Statistiques de suivi d'un utilisateur
app.get('/api/users/:userId/follow-stats', getFollowStats);

// 🔔 Récupérer les notifications d'un utilisateur
app.get('/api/users/:userId/notifications', getUserNotifications);

// 🔄 Marquer une notification comme lue
app.put('/api/notifications/:notificationId/read', markNotificationAsRead);

// ==========================================
// ROUTES EXISTANTES (à garder si tu les as déjà)
// ==========================================

// 👤 USERS - Récupérer tous les utilisateurs (pour login)
app.get('/api/users', async (req, res) => {
  try {
    const { uploaderId } = req.query;
    let query = 'SELECT * FROM users';
    let params = [];
    
    if (uploaderId) {
      query += ' WHERE id = ?';
      params = [uploaderId];
    }
    
    const [users] = await pool.execute(query, params);
    res.json(users);
  } catch (error) {
    console.error('Erreur /api/users:', error);
    res.status(500).json({ error: 'Erreur serveur' });
  }
});

// 👤 USER - Créer un nouvel utilisateur (inscription)
app.post('/api/users', async (req, res) => {
  try {
    const { username, email, password } = req.body;
    
    // Insérer le nouvel utilisateur
    const [result] = await pool.execute(
      'INSERT INTO users (username, email, created_at) VALUES (?, ?, NOW())',
      [username, email]
    );
    
    res.status(201).json({
      success: true,
      user: {
        id: result.insertId,
        username,
        email
      }
    });
  } catch (error) {
    console.error('Erreur /api/users POST:', error);
    res.status(500).json({ success: false, message: 'Erreur serveur' });
  }
});

// 👤 USER - Récupérer un utilisateur spécifique
app.get('/api/users/:userID', async (req, res) => {
  try {
    const { userID } = req.params;
    const [users] = await pool.execute(
      'SELECT * FROM users WHERE id = ?',
      [userID]
    );
    
    if (users.length === 0) {
      return res.status(404).json({ error: 'Utilisateur introuvable' });
    }
    
    res.json(users[0]);
  } catch (error) {
    console.error('Erreur /api/users/:userID:', error);
    res.status(500).json({ error: 'Erreur serveur' });
  }
});

// ==========================================
// ROUTES DE TEST ET HEALTH CHECK
// ==========================================

// 🏥 Health check
app.get('/health', (req, res) => {
  res.json({
    status: 'OK',
    timestamp: new Date().toISOString(),
    uptime: process.uptime(),
    version: '1.0.0'
  });
});

// 🧪 Test API
app.get('/api/test', (req, res) => {
  res.json({
    success: true,
    message: 'API fonctionnelle',
    timestamp: new Date().toISOString()
  });
});

// ==========================================
// GESTION DES ERREURS
// ==========================================

// Route 404
app.use('*', (req, res) => {
  res.status(404).json({
    success: false,
    message: `Route ${req.method} ${req.originalUrl} introuvable`,
    available_routes: [
      'POST /api/follow',
      'POST /api/unfollow', 
      'POST /api/notify/follow',
      'GET /api/users/:userId/following',
      'GET /api/users/:userId/followers',
      'GET /api/follow/check/:fromUserId/:toUserId',
      'GET /api/users/:userId/follow-stats',
      'GET /api/users/:userId/notifications',
      'PUT /api/notifications/:notificationId/read',
      'GET /api/test',
      'GET /health'
    ]
  });
});

// Gestionnaire d'erreurs global
app.use((error, req, res, next) => {
  console.error('❌ Erreur non gérée:', error);
  res.status(500).json({
    success: false,
    message: 'Erreur serveur interne',
    error: process.env.NODE_ENV === 'development' ? error.message : undefined
  });
});

// ==========================================
// DÉMARRAGE DU SERVEUR
// ==========================================
// ROUTES VIDÉOS ÉTUDIANTS
const studentVideosRouter = require('./routes/studentVideos');
app.use('/api/student-videos', studentVideosRouter);
// ==========================================

async function startServer() {
  try {
    // Tester la connexion à la base
    await testDatabaseConnection();
    
    // Démarrer le serveur
    app.listen(PORT, () => {
      console.log('🚀 ==========================================');
      console.log(`🚀 Serveur 3ilm Nafi3 démarré sur le port ${PORT}`);
      console.log('🚀 ==========================================');
      console.log('📋 Routes disponibles:');
      console.log('   POST /api/follow - Suivre un utilisateur');
      console.log('   POST /api/unfollow - Ne plus suivre');
      console.log('   POST /api/notify/follow - Notifier suivi');
      console.log('   GET  /api/users/:userId/following - Liste following');
      console.log('   GET  /api/users/:userId/followers - Liste followers');
      console.log('   GET  /api/follow/check/:from/:to - Vérifier suivi');
      console.log('   GET  /api/users/:userId/follow-stats - Statistiques');
      console.log('   GET  /api/users/:userId/notifications - Notifications');
      console.log('   PUT  /api/notifications/:id/read - Marquer lu');
      console.log('   GET  /api/test - Test API');
      console.log('   GET  /health - Health check');
      console.log('🚀 ==========================================');
    });
  } catch (error) {
    console.error('❌ Erreur démarrage serveur:', error);
    process.exit(1);
  }
}

// Gestion propre de l'arrêt
process.on('SIGTERM', () => {
  console.log('🛑 Arrêt du serveur...');
  pool.end();
  process.exit(0);
});

process.on('SIGINT', () => {
  console.log('🛑 Arrêt du serveur (Ctrl+C)...');
  pool.end();
  process.exit(0);
});

// Démarrer le serveur
startServer();

module.exports = app;