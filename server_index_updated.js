const express = require("express");
const multer = require('multer');
const path = require('path');
require("dotenv").config();
// const authRoutes = require("./routes/authRoute");
const videoRoutes = require("./routes/videoRoute");
const themeRoutes = require("./routes/themeRoute");
const userRoutes = require("./routes/userRoute");
const uploadRoute = require('./routes/uploadRoute');
const subcategoryRoutes = require('./routes/subcategoryRoute');
const followRoute = require('./routes/followRoute'); // 👈 EXISTANT
const notificationRoute = require('./routes/notificationRoute'); // 👈 EXISTANT
const friendsRoute = require('./routes/friendsRoute'); // 👈 NOUVEAU - Routes d'amitié
const { connection, sequelize } = require("./config/postgressDB");
const globalErrorMiddleware = require("./middleware/ErrorMiddleware");
const ApiError = require("./utils/ApiError");
const cors = require("cors");
const morgan = require('morgan');
const fs = require('fs');
const accessLogStream = fs.createWriteStream(path.join(__dirname, 'access.log'), { flags: 'a' });

const app = express();
app.use(express.json());

connection();

// Setup the logger
app.use(morgan('combined', { stream: accessLogStream }));

// CORS
app.use(cors());

async function initializeDatabase() {
  // Table media existante
  const createTableQuery = `
    CREATE TABLE IF NOT EXISTS media (
      id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
      title VARCHAR(255) NOT NULL,
      video TEXT,
      image TEXT,
      "user" UUID,
      "isValid" BOOLEAN DEFAULT false,
      createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY ("user") REFERENCES users(id) ON DELETE CASCADE
    );
  `;

  // Table usersmedia existante
  const createUserMedia = `
    CREATE TABLE IF NOT EXISTS usersmedia (
      id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
      "user" UUID REFERENCES users(id) ON DELETE CASCADE,
      media UUID REFERENCES media(id) ON DELETE CASCADE,
      createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    );
  `;

  // Nouvelle table pour les demandes d'amitié
  const createFriendRequestsTable = `
    CREATE TABLE IF NOT EXISTS friend_requests (
      id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
      sender_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
      receiver_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
      status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'accepted', 'rejected')),
      message TEXT,
      createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      UNIQUE(sender_id, receiver_id)
    );
  `;

  // Nouvelle table pour les amitiés confirmées
  const createFriendsTable = `
    CREATE TABLE IF NOT EXISTS friends (
      id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
      user1_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
      user2_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
      createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      UNIQUE(user1_id, user2_id),
      CHECK (user1_id != user2_id)
    );
  `;

  // Nouvelle table pour les notifications d'amitié
  const createFriendNotificationsTable = `
    CREATE TABLE IF NOT EXISTS friend_notifications (
      id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
      user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
      friend_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
      video_id UUID REFERENCES media(id) ON DELETE CASCADE,
      type VARCHAR(50) NOT NULL CHECK (type IN ('friend_request', 'video_shared', 'friend_accepted')),
      message TEXT,
      is_read BOOLEAN DEFAULT false,
      createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    );
  `;

  // Index pour optimiser les requêtes
  const createIndexes = `
    CREATE INDEX IF NOT EXISTS idx_friend_requests_receiver ON friend_requests(receiver_id);
    CREATE INDEX IF NOT EXISTS idx_friend_requests_sender ON friend_requests(sender_id);
    CREATE INDEX IF NOT EXISTS idx_friends_user1 ON friends(user1_id);
    CREATE INDEX IF NOT EXISTS idx_friends_user2 ON friends(user2_id);
    CREATE INDEX IF NOT EXISTS idx_friend_notifications_user ON friend_notifications(user_id);
    CREATE INDEX IF NOT EXISTS idx_friend_notifications_unread ON friend_notifications(user_id, is_read);
  `;

  try {
    await sequelize.query(createTableQuery);
    await sequelize.query(createUserMedia);
    await sequelize.query(createFriendRequestsTable);
    await sequelize.query(createFriendsTable);
    await sequelize.query(createFriendNotificationsTable);
    await sequelize.query(createIndexes);
    console.log("✅ Toutes les tables (media, usersmedia, friend_requests, friends, friend_notifications) créées ou vérifiées avec succès.");
  } catch (error) {
    console.error("❌ Erreur lors de la création des tables:", error);
  }
}

initializeDatabase();

// Cette ligne permet d'exposer les fichiers uploadés (images ou vidéos) pour qu'ils soient accessibles via une URL depuis le frontend
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

app.get('/', (req, res) => {
    res.send(`
    <!DOCTYPE html>
    <html>
      <head>
        <title>3ilm Nafi3 API Server</title>
        <style>
          body { 
            font-family: Arial, sans-serif; 
            margin: 40px; 
            background: linear-gradient(135deg, #1C8B6C, #2E7D32);
            color: white;
            min-height: 100vh;
          }
          .container { 
            max-width: 800px; 
            margin: 0 auto; 
            background: rgba(255,255,255,0.1);
            padding: 30px;
            border-radius: 15px;
            backdrop-filter: blur(10px);
          }
          h1 { color: #FFB300; text-align: center; }
          .endpoint { 
            margin: 10px 0; 
            padding: 10px; 
            background: rgba(255,255,255,0.1);
            border-radius: 8px;
            border-left: 4px solid #FFB300;
          }
          .method { 
            font-weight: bold; 
            color: #FFB300;
            display: inline-block;
            width: 80px;
          }
          .new-feature { 
            background: rgba(255, 179, 0, 0.2);
            border-left-color: #FF6B6B;
          }
        </style>
      </head>
      <body>
        <div class="container">
          <h1>🕌 3ilm Nafi3 API Server</h1>
          <p><strong>Statut:</strong> ✅ Serveur en ligne</p>
          <p><strong>Version:</strong> 2.0 - Avec système d'amitié</p>
          
          <h2>📋 Endpoints disponibles:</h2>
          
          <h3>👥 Gestion des utilisateurs</h3>
          <div class="endpoint"><span class="method">GET</span> /api/users</div>
          <div class="endpoint"><span class="method">POST</span> /api/users</div>
          
          <h3>🎥 Gestion des vidéos</h3>
          <div class="endpoint"><span class="method">GET</span> /api/videos</div>
          <div class="endpoint"><span class="method">POST</span> /api/videos</div>
          
          <h3>🎨 Gestion des thèmes</h3>
          <div class="endpoint"><span class="method">GET</span> /api/themes</div>
          <div class="endpoint"><span class="method">POST</span> /api/themes</div>
          
          <h3>📁 Upload de fichiers</h3>
          <div class="endpoint"><span class="method">POST</span> /api/upload</div>
          
          <h3>🔔 Notifications & Suivi</h3>
          <div class="endpoint"><span class="method">GET</span> /api/notifications</div>
          <div class="endpoint"><span class="method">POST</span> /api/follow</div>
          <div class="endpoint"><span class="method">POST</span> /api/unfollow</div>
          
          <h3>🤝 Système d'amitié (NOUVEAU)</h3>
          <div class="endpoint new-feature"><span class="method">POST</span> /api/friends/send-request</div>
          <div class="endpoint new-feature"><span class="method">POST</span> /api/friends/accept-request</div>
          <div class="endpoint new-feature"><span class="method">POST</span> /api/friends/reject-request</div>
          <div class="endpoint new-feature"><span class="method">GET</span> /api/friends/list/:userID</div>
          <div class="endpoint new-feature"><span class="method">GET</span> /api/friends/pending-requests/:userID</div>
          <div class="endpoint new-feature"><span class="method">POST</span> /api/friends/notify-video</div>
          <div class="endpoint new-feature"><span class="method">DELETE</span> /api/friends/remove</div>
          
          <h3>📊 Sous-catégories</h3>
          <div class="endpoint"><span class="method">GET</span> /api/subcategories</div>
          
          <p style="text-align: center; margin-top: 30px; color: #FFB300;">
            💚 Serveur 3ilm Nafi3 - Propager le savoir bénéfique
          </p>
        </div>
      </body>
    </html>
  `);
});

// Routes existantes
app.use("/api/videos", videoRoutes);
app.use("/api/themes", themeRoutes);
app.use("/api/users", userRoutes);
app.use("/api/upload", uploadRoute);
app.use("/api", subcategoryRoutes);
app.use("/api", followRoute); // 👈 Routes follow/unfollow existantes
app.use("/api", notificationRoute); // 👈 Routes notifications existantes

// Nouvelle route pour le système d'amitié
app.use("/api/friends", friendsRoute); // 👈 NOUVEAU - Routes d'amitié

// Global error handling middleware
app.use(globalErrorMiddleware);

// Run listen
const server = app.listen(process.env.PORT || 3000, () => {
  console.log("🚀 Serveur démarré sur le port " + (process.env.PORT || 3000));
});

// Handle rejection outside express
process.on("unhandledRejection", (err) => {
  console.log("UNHANDLED REJECTION! 💥 Shutting down...");
  console.log(err.name, err.message);
  server.close(() => {
    process.exit(1);
  });
});

console.log('✅ Serveur 3ilm Nafi3 avec système d\'amitié complet démarré');
console.log('🤝 Nouvelles fonctionnalités disponibles:');
console.log('   - Demandes d\'amitié');
console.log('   - Acceptation/Rejet d\'amis');  
console.log('   - Liste des amis');
console.log('   - Notifications de vidéos entre amis');
console.log('   - Suppression d\'amis');
console.log('📡 API prête à recevoir les requêtes Flutter/Dart');