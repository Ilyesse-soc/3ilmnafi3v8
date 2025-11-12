// 🚀 SERVEUR PRINCIPAL AVEC ROUTES FOLLOW/UNFOLLOW
// Fichier: server_o2switch.js
// Compatible avec l'hébergement O2Switch (pas de MySQL)

const express = require('express');
const cors = require('cors');
const path = require('path');

// Import des routes existantes
const subcategoryRoute = require('./routes/subcategoryRoute');
const followRoute = require('./routes/followRoute'); // 👈 ROUTES FOLLOW/UNFOLLOW
const notificationRoute = require('./routes/notificationRoute'); // 👈 NOUVELLE ROUTE NOTIFICATIONS
const profileRoute = require('./routes/profileRoute'); // 👈 ROUTES PROFILE LIKE/UNLIKE

const app = express();
const PORT = process.env.PORT || 3000;

// ==========================================
// 📋 STOCKAGE EN MÉMOIRE (SIMPLE POUR O2SWITCH)
// ==========================================

// En production sur O2Switch, tu peux utiliser des fichiers JSON pour persister les données
// Exemple: fs.writeFileSync('data/follows.json', JSON.stringify(followsData));

// ==========================================
// 🔧 MIDDLEWARE
// ==========================================

app.use(cors({
  origin: '*', // En production, spécifier ton domaine
  methods: ['GET', 'POST', 'PUT', 'DELETE'],
  allowedHeaders: ['Content-Type', 'Authorization']
}));

app.use(express.json({ limit: '50mb' }));
app.use(express.urlencoded({ extended: true, limit: '50mb' }));

// Middleware de logging simple
app.use((req, res, next) => {
  const timestamp = new Date().toISOString();
  console.log(`${timestamp} - ${req.method} ${req.path}`);
  next();
});

// ==========================================
// 🗂️ ROUTES STATIQUES 
// ==========================================

// Servir les fichiers uploadés (si tu as un dossier uploads)
app.use('/uploads', express.static('uploads'));

// ==========================================
// 🚀 ROUTES API
// ==========================================

// 📂 Routes sous-catégories (existantes)
app.use('/api', subcategoryRoute);

// 👥 Routes follow/unfollow (NOUVELLES)
app.use('/api', followRoute);

// 🔔 Routes notifications (NOUVELLES)
app.use('/api', notificationRoute);

// ❤️ Routes profile like/unlike (NOUVELLES)
app.use('/api/profiles', profileRoute);

// ==========================================
// 👤 ROUTES UTILISATEURS (EXEMPLE DE BASE)
// ==========================================

// Simuler une base d'utilisateurs simple (tu peux adapter selon ton système existant)
let usersData = [
  { id: "1", username: "/admin;admin123;admin@3ilmnafi3.fr", email: "admin@3ilmnafi3.fr" },
  { id: "2", username: "/john;password123;john@email.com", email: "john@email.com" },
  { id: "3", username: "/marie;password456;marie@email.com", email: "marie@email.com" },
  { id: "4", username: "/ahmed;password789;ahmed@email.com", email: "ahmed@email.com" }
];

// GET /api/users - Récupérer tous les utilisateurs (pour login)
app.get('/api/users', (req, res) => {
  try {
    const { uploaderId } = req.query;
    
    if (uploaderId) {
      const user = usersData.find(u => u.id === uploaderId);
      return res.json(user ? [user] : []);
    }
    
    res.json(usersData);
  } catch (error) {
    console.error('❌ Erreur /api/users:', error);
    res.status(500).json({ error: 'Erreur serveur' });
  }
});

// POST /api/users - Créer un nouvel utilisateur (inscription)
app.post('/api/users', (req, res) => {
  try {
    const { username, email, password } = req.body;
    
    // Générer un ID unique
    const newId = (Date.now() + Math.random()).toString();
    
    // Format du username compatible avec ton système
    const formattedUsername = `/${username};${password};${email}`;
    
    const newUser = {
      id: newId,
      username: formattedUsername,
      email: email
    };
    
    usersData.push(newUser);
    
    console.log(`✅ Nouvel utilisateur créé: ${username} (ID: ${newId})`);
    
    res.status(201).json({
      success: true,
      user: newUser
    });
    
  } catch (error) {
    console.error('❌ Erreur /api/users POST:', error);
    res.status(500).json({ success: false, message: 'Erreur serveur' });
  }
});

// GET /api/users/:userID - Récupérer un utilisateur spécifique
app.get('/api/users/:userID', (req, res) => {
  try {
    const { userID } = req.params;
    const user = usersData.find(u => u.id === userID);
    
    if (!user) {
      return res.status(404).json({ error: 'Utilisateur introuvable' });
    }
    
    res.json(user);
  } catch (error) {
    console.error('❌ Erreur /api/users/:userID:', error);
    res.status(500).json({ error: 'Erreur serveur' });
  }
});

// GET /api/users/:userID/stats - Statistiques utilisateur 
app.get('/api/users/:userID/stats', (req, res) => {
  try {
    const { userID } = req.params;
    
    // Ici tu peux calculer les vraies stats depuis tes données
    // Pour l'instant, on retourne des valeurs par défaut
    const stats = {
      likes: 0,
      followers: 0,
      following: 0
    };
    
    res.json(stats);
  } catch (error) {
    console.error('❌ Erreur /api/users/:userID/stats:', error);
    res.status(500).json({ likes: 0, followers: 0, following: 0 });
  }
});

// ==========================================
// 🎥 ROUTES VIDÉOS (EXEMPLE DE BASE)
// ==========================================

// Simuler une base de vidéos simple
let videosData = [];

// GET /api/videos - Récupérer les vidéos
app.get('/api/videos', (req, res) => {
  try {
    const { uploaderId } = req.query;
    
    let filteredVideos = videosData;
    
    if (uploaderId) {
      filteredVideos = videosData.filter(v => v.uploaderId === uploaderId);
    }
    
    res.json(filteredVideos);
  } catch (error) {
    console.error('❌ Erreur /api/videos:', error);
    res.status(500).json({ error: 'Erreur serveur' });
  }
});

// GET /api/videos/isvalid/theme/:themeId - Vidéos validées par thème
app.get('/api/videos/isvalid/theme/:themeId', (req, res) => {
  try {
    const { themeId } = req.params;
    
    // Filtrer les vidéos validées pour ce thème
    const validVideos = videosData.filter(v => 
      v.themeId === parseInt(themeId) && v.isValid === true
    );
    
    res.json(validVideos);
  } catch (error) {
    console.error('❌ Erreur /api/videos/isvalid/theme:', error);
    res.status(500).json([]);
  }
});

// ==========================================
// 🏥 ROUTES DE TEST ET HEALTH CHECK
// ==========================================

// Health check
app.get('/health', (req, res) => {
  res.json({
    status: 'OK',
    timestamp: new Date().toISOString(),
    uptime: process.uptime(),
    version: '1.0.0',
    environment: 'O2Switch'
  });
});

// Test API général
app.get('/api/test', (req, res) => {
  res.json({
    success: true,
    message: 'API 3ilm Nafi3 fonctionnelle sur O2Switch',
    timestamp: new Date().toISOString(),
    available_endpoints: {
      users: ['GET /api/users', 'POST /api/users', 'GET /api/users/:id'],
      videos: ['GET /api/videos', 'GET /api/videos/isvalid/theme/:id'],
      subcategories: ['GET /api/subcategories', 'GET /api/subcategories/theme/:id'],
      follow: ['POST /api/follow', 'POST /api/unfollow', 'POST /api/notify/follow'],
      stats: ['GET /api/users/:id/follow-stats', 'GET /api/users/:id/following'],
      test: ['GET /api/test', 'GET /health']
    }
  });
});

// ==========================================
// 🚫 GESTION DES ERREURS
// ==========================================

// Route 404 - Route non trouvée
app.use('*', (req, res) => {
  console.log(`❌ Route non trouvée: ${req.method} ${req.originalUrl}`);
  res.status(404).json({
    success: false,
    message: `Route ${req.method} ${req.originalUrl} introuvable`,
    suggestion: 'Consultez GET /api/test pour voir les routes disponibles'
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
// 🚀 DÉMARRAGE DU SERVEUR
// ==========================================

app.listen(PORT, () => {
  console.log('🚀 ==========================================');
  console.log(`🚀 Serveur 3ilm Nafi3 démarré sur le port ${PORT}`);
  console.log('🚀 Compatible O2Switch (stockage en mémoire)');
  console.log('🚀 ==========================================');
  console.log('📋 Nouvelles routes Follow/Unfollow:');
  console.log('   POST /api/follow - Suivre un utilisateur ✅');
  console.log('   POST /api/unfollow - Ne plus suivre ✅');
  console.log('   POST /api/notify/follow - Notifier suivi ✅');
  console.log('   GET  /api/users/:id/following - Liste following');
  console.log('   GET  /api/users/:id/followers - Liste followers');
  console.log('   GET  /api/users/:id/follow-stats - Statistiques');
  console.log('🚀 ==========================================');
  console.log('🔗 Test: http://localhost:' + PORT + '/api/test');
  console.log('🔗 Follow test: http://localhost:' + PORT + '/api/follow/test');
  console.log('🚀 ==========================================');
});

// Gestion propre de l'arrêt du serveur
process.on('SIGTERM', () => {
  console.log('🛑 Arrêt du serveur...');
  process.exit(0);
});

process.on('SIGINT', () => {
  console.log('🛑 Arrêt du serveur (Ctrl+C)...');
  process.exit(0);
});

module.exports = app;