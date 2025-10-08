const express = require("express");
const multer = require('multer');
const path = require('path');
require("dotenv").config()
// const authRoutes = require("./routes/authRoute");
const videoRoutes = require("./routes/videoRoute");
const themeRoutes = require("./routes/themeRoute");
const userRoutes = require("./routes/userRoute");
const uploadRoute = require('./routes/uploadRoute');
const subcategoryRoutes = require('./routes/subcategoryRoute');
const followRoute = require('./routes/followRoute'); // 👈 NOUVEAU
const notificationRoute = require('./routes/notificationRoute'); // 👈 NOUVEAU
const { connection, sequelize } = require("./config/postgressDB");
const globalErrorMiddleware = require("./middleware/ErrorMiddleware");
const ApiError = require("./utils/ApiError");
const cors = require("cors");
const morgan = require('morgan')
const fs = require('fs')
const accessLogStream = fs.createWriteStream(path.join(__dirname, 'access.log'), { flags: 'a' })
const app = express();
app.use(express.json());

connection();

// setup the logger
app.use(morgan('combined', { stream: accessLogStream }))

// cors
app.use(cors());
async function initializeDatabase() {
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

  const createUserMedia = `
    CREATE TABLE IF NOT EXISTS usersmedia (
      id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
      "user" UUID REFERENCES users(id) ON DELETE CASCADE,
      media UUID REFERENCES media(id) ON DELETE CASCADE,
      createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    );
  `;

  try {
    await sequelize.query(createTableQuery);
    await sequelize.query(createUserMedia);
    console.log("Tables 'media' and 'usersmedia' created or verified successfully.");
  } catch (error) {
    console.error("Error creating tables:", error);
  }
}
initializeDatabase();

// cette ligne qui permet d'exposer les fichiers uploadés (images ou vidéos) pour qu'ils soient accessibles via une URL depuis le frontend.

app.use('/uploads', express.static(path.join(__dirname, 'uploads')));


app.get('/', (req, res) => {
    res.send(`
    <!DOCTYPE html>
    <html>
      <head>
        <title>Home</title>
      </head>
      <body>
        <h1>Hello, World!</h1>
      </body>
    </html>
  `);
});
// routes

app.use("/api/videos", videoRoutes);
app.use("/api/themes", themeRoutes);
app.use("/api/users", userRoutes);
app.use("/api/upload", uploadRoute);
app.use("/api", subcategoryRoutes);
app.use("/api", followRoute); // 👈 NOUVEAU - Routes follow/unfollow
app.use("/api", notificationRoute); // 👈 NOUVEAU - Routes notifications


// global error handling midleware
app.use(globalErrorMiddleware);

// run listen
const server = app.listen(process.env.PORT || 3000, () => {
  console.log("listening on port " + (process.env.PORT || 3000));
});

// Handle rejection outside express
process.on("unhandledRejection", (err) => {
  console.log("UNHANDLED REJECTION! 💥 Shutting down...");
  console.log(err.name, err.message);
  server.close(() => {
    process.exit(1);
  });
});

console.log('✅ Serveur avec routes Follow/Unfollow/Notifications démarré');