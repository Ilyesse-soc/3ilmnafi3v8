
require("dotenv").config();
const express = require("express");
const path = require("path");
const fs = require("fs");
const cors = require("cors");

console.log("🚀 Démarrage du serveur 3ilm Nafi3...");

const app = express();
app.use(express.json());
app.use(cors());

// 🩺 Route de santé / home
app.get("/", (req, res) => {
  res.send(`
    <!DOCTYPE html>
    <html lang="fr">
      <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Home</title>
      </head>
      <body>
        <h1>Hello, World! </h1>
      </body>
    </html>
  `);
});

// 🔒 Fonction sécurisée pour charger les routes
function loadRoute(routePath, routeName) {
  try {
    const route = require(routePath);
    console.log(`✅ Route ${routeName} chargée`);
    return route;
  } catch (err) {
    console.warn(`⚠️ Route ${routeName} non disponible : ${err.message}`);
    return null;
  }
}

// 📦 Chargement des routes
const videoRoutes = loadRoute("./routes/videoRoute", "videos");
const themeRoutes = loadRoute("./routes/themeRoute", "themes");

// Route users dummy pour éviter le warning
let userRoutes;
try {
  userRoutes = require("./routes/users");
  console.log(`✅ Route users chargée`);
} catch {
  const express = require("express");
  const router = express.Router();
  userRoutes = router;
  console.log(`⚠️ Route users non trouvée, route dummy créée`);
}

const uploadRoute = loadRoute("./routes/uploadRoute", "upload");
const subcategoryRoutes = loadRoute("./routes/subcategoryRoute", "subcategories");
const followRoute = loadRoute("./routes/followRoute", "follow");
const notificationRoute = loadRoute("./routes/notificationRoute", "notifications");
const likeRoute = loadRoute("./routes/likeRoute", "likes");
const profileRoute = loadRoute("./routes/profileRoute", "profiles");

// 🗄️ Configuration de la base de données
let connection, sequelize;
try {
  const dbConfig = require("./config/postgressDB");
  connection = dbConfig.connection;
  sequelize = dbConfig.sequelize;
  console.log("✅ Configuration DB chargée");
} catch (err) {
  console.warn(`⚠️ Configuration DB non disponible : ${err.message}`);
}

// ⚙️ Middleware global d'erreur
let globalErrorMiddleware;
try {
  globalErrorMiddleware = require("./middleware/ErrorMiddleware");
  console.log("✅ Middleware d'erreur chargé");
} catch (err) {
  console.warn("⚠️ Middleware d'erreur non disponible, utilisation d'une version par défaut");
  globalErrorMiddleware = (err, req, res, next) => {
    console.error("❌ Erreur :", err.message);
    res.status(500).json({ error: "Erreur interne du serveur" });
  };
}

// 🧾 Logger
try {
  const accessLogStream = fs.createWriteStream(
    path.join(__dirname, "access.log"),
    { flags: "a" }
  );
  const morgan = require("morgan");
  app.use(morgan("combined", { stream: accessLogStream }));
  console.log("✅ Logger activé");
} catch (err) {
  console.warn(`⚠️ Logger non disponible : ${err.message}`);
}

// 🖼️ Fichiers statiques
app.use("/uploads", express.static(path.join(__dirname, "uploads")));

// 🚦 Déclaration des routes
if (videoRoutes) app.use("/api/videos", videoRoutes);
else app.get("/api/videos/*", (req, res) => res.status(503).json({ error: "Service temporairement indisponible" }));

if (userRoutes) app.use("/api/users", userRoutes);
if (subcategoryRoutes) app.use("/api", subcategoryRoutes);
if (followRoute) app.use("/api", followRoute);
if (notificationRoute) app.use("/api", notificationRoute);
if (likeRoute) app.use("/api/like", likeRoute);
if (profileRoute) app.use("/api/profiles", profileRoute);

app.use(globalErrorMiddleware);

// 🚀 Démarrage du serveur et DB (mode allégé)
async function startServer() {
  let server;
  try {
    if (connection) connection();


if (sequelize) {
      // 🔹 Création tables désactivée pour éviter Out of Memory sur mutualisé
      console.log("⚠️ Création des tables Sequelize désactivée pour l'instant");
      // Pour réactiver plus tard :
      // await sequelize.query(`CREATE TABLE IF NOT EXISTS media (...)`);
      // await sequelize.query(`CREATE TABLE IF NOT EXISTS usersmedia (...)`);
    }

    const port = process.env.PORT || 3000;
    server = app.listen(port, () => {
      console.log(`🚀 Serveur démarré sur le port ${port}`);
      console.log(`🌐 URL: http://localhost:${port}`);
    });

    process.on("unhandledRejection", err => {
      console.error("❌ UNHANDLED REJECTION!", err);
      server?.close(() => process.exit(1));
    });

    process.on("uncaughtException", err => {
      console.error("❌ UNCAUGHT EXCEPTION!", err);
      server?.close(() => process.exit(1));
    });

  } catch (error) {
    console.error("❌ Erreur lors de l'initialisation :", error);
    process.exit(1);
  }
}

startServer();

module.exports = app;