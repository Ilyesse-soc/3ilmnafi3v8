require("dotenv").config();
const express = require("express");
const path = require("path");
const fs = require("fs");
const cors = require("cors");

// Fonction pour charger les routes de manière sécurisée
function loadRoutesSafely() {
  const routes = {};
  const routeFiles = [
    { name: 'videos', path: './routes/videoRoute' },
    { name: 'users', path: './routes/users' },
    { name: 'subcategory', path: './routes/subcategoryRoute' },
    { name: 'follow', path: './routes/followRoute' },
    { name: 'notification', path: './routes/notificationRoute' },
    { name: 'like', path: './routes/likeRoute' },
    { name: 'profile', path: './routes/profileRoute' }
  ];

  routeFiles.forEach(({ name, path }) => {
    try {
      routes[name] = require(path);
      console.log(`✅ Route ${name} chargée avec succès`);
    } catch (err) {
      console.warn(`⚠️ Route ${name} non disponible:`, err.message);
      routes[name] = null;
    }
  });

  return routes;
}

// Middleware global de gestion des erreurs
const globalErrorMiddleware = (err, req, res, next) => {
  console.error('Erreur globale:', err);
  res.status(500).json({
    error: 'Erreur interne du serveur',
    message: process.env.NODE_ENV === 'development' ? err.message : 'Une erreur est survenue'
  });
};

// Création de l'application Express
const app = express();

// Middlewares de base
app.use(express.json());
app.use(cors());

// Chargement des routes
const routes = loadRoutesSafely();

// Page d'accueil
app.get("/", (req, res) => {
  res.json({
    message: "🕌 3ilm Nafi3 - API Server",
    status: "✅ Opérationnel",
    timestamp: new Date().toISOString(),
    availableEndpoints: {
      videos: routes.videos ? "✅ Disponible" : "❌ Non disponible",
      users: routes.users ? "✅ Disponible" : "❌ Non disponible",
      profiles: routes.profile ? "✅ Disponible" : "❌ Non disponible",
      subcategories: routes.subcategory ? "✅ Disponible" : "❌ Non disponible",
      follow: routes.follow ? "✅ Disponible" : "❌ Non disponible",
      notifications: routes.notification ? "✅ Disponible" : "❌ Non disponible",
      likes: routes.like ? "✅ Disponible" : "❌ Non disponible"
    }
  });
});

// Configuration des routes API avec vérification
if (routes.videos) {
  app.use("/api/videos", routes.videos);
} else {
  app.use("/api/videos", (req, res) => {
    res.status(503).json({ 
      error: "Service vidéos temporairement indisponible",
      message: "Route en cours de développement"
    });
  });
}

if (routes.users) {
  app.use("/api/users", routes.users);
} else {
  app.use("/api/users", (req, res) => {
    res.status(503).json({ 
      error: "Service utilisateurs temporairement indisponible" 
    });
  });
}

if (routes.profile) {
  app.use("/api/profiles", routes.profile);
} else {
  app.use("/api/profiles", (req, res) => {
    res.status(503).json({ 
      error: "Service profils temporairement indisponible" 
    });
  });
}

if (routes.subcategory) {
  app.use("/api", routes.subcategory);
}

if (routes.follow) {
  app.use("/api", routes.follow);
}

if (routes.notification) {
  app.use("/api", routes.notification);
}

if (routes.like) {
  app.use("/api/like", routes.like);
}

// Route catch-all pour les API non trouvées
app.use("/api/*", (req, res) => {
  res.status(404).json({
    error: "Endpoint non trouvé",
    path: req.path,
    message: "Vérifiez l'URL de votre requête"
  });
});

// Middleware de gestion des erreurs (doit être en dernier)
app.use(globalErrorMiddleware);

// Démarrage du serveur
const PORT = process.env.PORT || 3000;

app.listen(PORT, () => {
  console.log(`
  🕌 ======================================
     3ilm Nafi3 - Serveur API
  ======================================
  
  ✅ Serveur démarré sur le port ${PORT}
  🌐 URL: http://localhost:${PORT}
  
  📋 État des routes:
  ${Object.entries(routes).map(([name, route]) => 
    `   ${route ? '✅' : '❌'} ${name}`
  ).join('\n  ')}
  
  ======================================
  `);
});

module.exports = app;