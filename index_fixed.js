require("dotenv").config();
const express = require("express");
const path = require("path");
const fs = require("fs");
const cors = require("cors");

console.log("🚀 Démarrage du serveur 3ilm Nafi3...");

// Application Express
const app = express();

// Middlewares de base
app.use(express.json());
app.use(cors());

// Route de base
app.get("/", (req, res) => {
  res.json({
    message: "🕌 3ilm Nafi3 - API Server",
    status: "✅ Opérationnel",
    timestamp: new Date().toISOString(),
    version: "1.0.0"
  });
});

// Fonction pour charger les routes en sécurité
function loadRoute(routePath, routeName) {
  try {
    const route = require(routePath);
    console.log(`✅ Route ${routeName} chargée`);
    return route;
  } catch (err) {
    console.warn(`⚠️ Route ${routeName} non disponible:`, err.message);
    return null;
  }
}

// Chargement des routes
const videoRoutes = loadRoute("./routes/videoRoute", "videos");
const userRoutes = loadRoute("./routes/users", "users");
const profileRoute = loadRoute("./routes/profileRoute", "profiles");
const followRoute = loadRoute("./routes/followRoute", "follow");
const likeRoute = loadRoute("./routes/likeRoute", "likes");
const subcategoryRoutes = loadRoute("./routes/subcategoryRoute", "subcategories");
const notificationRoute = loadRoute("./routes/notificationRoute", "notifications");

// Configuration des routes API
if (videoRoutes) {
  app.use("/api/videos", videoRoutes);
} else {
  app.get("/api/videos*", (req, res) => {
    res.status(503).json({ 
      error: "Service vidéos temporairement indisponible" 
    });
  });
}

if (userRoutes) {
  app.use("/api/users", userRoutes);
} else {
  app.get("/api/users*", (req, res) => {
    res.status(503).json({ 
      error: "Service utilisateurs temporairement indisponible" 
    });
  });
}

if (profileRoute) {
  app.use("/api/profiles", profileRoute);
} else {
  app.get("/api/profiles*", (req, res) => {
    res.status(503).json({ 
      error: "Service profils temporairement indisponible" 
    });
  });
}

if (followRoute) {
  app.use("/api/follow", followRoute);
}

if (likeRoute) {
  app.use("/api/like", likeRoute);
}

if (subcategoryRoutes) {
  app.use("/api/subcategories", subcategoryRoutes);
}

if (notificationRoute) {
  app.use("/api/notifications", notificationRoute);
}

// Route pour les uploads (statique)
app.use("/uploads", express.static(path.join(__dirname, "uploads")));

// Route catch-all pour les APIs non trouvées
app.use("/api/*", (req, res) => {
  res.status(404).json({
    error: "Endpoint non trouvé",
    path: req.path,
    availableEndpoints: [
      "/api/videos",
      "/api/users", 
      "/api/profiles",
      "/api/follow",
      "/api/like"
    ]
  });
});

// Middleware de gestion d'erreurs
app.use((err, req, res, next) => {
  console.error("❌ Erreur:", err.message);
  res.status(500).json({
    error: "Erreur interne du serveur",
    message: process.env.NODE_ENV === 'development' ? err.message : 'Une erreur est survenue'
  });
});

// Fonction de démarrage du serveur
async function startServer() {
  try {
    // Connexion à la base de données (optionnelle)
    try {
      const { connection, sequelize } = require("./config/postgressDB");
      if (connection && typeof connection === 'function') {
        connection();
        console.log("✅ Connexion à la base de données établie");
      }
      
      if (sequelize) {
        // Test de connexion simple
        await sequelize.authenticate();
        console.log("✅ Base de données PostgreSQL connectée");
      }
    } catch (dbError) {
      console.warn("⚠️ Base de données non disponible:", dbError.message);
      console.log("ℹ️ Le serveur continuera sans base de données");
    }

    // Démarrage du serveur
    const PORT = process.env.PORT || 3000;
    const server = app.listen(PORT, () => {
      console.log(`
🕌 ======================================
   3ilm Nafi3 - Serveur API Démarré
======================================

✅ Serveur opérationnel sur le port ${PORT}
🌐 URL: http://localhost:${PORT}

📋 Routes disponibles:
   ${videoRoutes ? '✅' : '❌'} /api/videos
   ${userRoutes ? '✅' : '❌'} /api/users
   ${profileRoute ? '✅' : '❌'} /api/profiles
   ${followRoute ? '✅' : '❌'} /api/follow
   ${likeRoute ? '✅' : '❌'} /api/like

======================================
      `);
    });

    // Gestion propre de l'arrêt
    process.on('SIGTERM', () => {
      console.log('🛑 Signal SIGTERM reçu, arrêt propre du serveur...');
      server.close(() => {
        console.log('✅ Serveur arrêté proprement');
        process.exit(0);
      });
    });

    process.on('SIGINT', () => {
      console.log('🛑 Signal SIGINT reçu, arrêt propre du serveur...');
      server.close(() => {
        console.log('✅ Serveur arrêté proprement');
        process.exit(0);
      });
    });

    return server;

  } catch (error) {
    console.error("❌ Erreur fatale lors du démarrage:", error);
    process.exit(1);
  }
}

// Démarrage de l'application
startServer().catch(error => {
  console.error("❌ Erreur critique:", error);
  process.exit(1);
});

module.exports = app;