const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
const jwt = require('jsonwebtoken');
const multer = require('multer');
const bcrypt = require('bcrypt');
const path = require('path');

// Import des modèles depuis routes
const Student = require('../routes/Student');
const Live = require('../routes/Live');
const Video = require('../routes/Video');
const Playlist = require('../routes/Playlist');

const app = express();
app.use(cors());
app.use(express.json());
app.use('/uploads', express.static(path.join(__dirname, '../uploads')));

mongoose.connect('mongodb://localhost:27017/3ilmnafi3', { useNewUrlParser: true, useUnifiedTopology: true });

const JWT_SECRET = 'supersecret';

// Multer config
const storage = multer.diskStorage({
  destination: (req, file, cb) => cb(null, path.join(__dirname, '../uploads/')),
  filename: (req, file, cb) => cb(null, Date.now() + '-' + file.originalname)
});
const upload = multer({ storage });

function authMiddleware(req, res, next) {
  const token = req.headers.authorization?.split(' ')[1];
  if (!token) return res.status(401).json({ error: 'Token manquant' });
  try {
    req.user = jwt.verify(token, JWT_SECRET);
    next();
  } catch {
    res.status(401).json({ error: 'Token invalide' });
  }
}

// Inscription étudiant
app.post('/api/register', async (req, res) => {
  const { email, password, name } = req.body;
  const hash = await bcrypt.hash(password, 10);
  const student = new Student({ email, password: hash, name });
  await student.save();
  res.json({ success: true });
});

// Connexion étudiant
app.post('/api/login', async (req, res) => {
  const { email, password } = req.body;
  const student = await Student.findOne({ email });
  if (!student || !(await bcrypt.compare(password, student.password))) {
    return res.status(401).json({ error: 'Identifiants invalides' });
  }
  const token = jwt.sign({ id: student._id, email: student.email }, JWT_SECRET);
  res.json({ token, student: { id: student._id, name: student.name, email: student.email } });
});

// Routes API
app.use('/api/users', require('../routes/users'));
app.use('/api/lives', require('../routes/lives'));
app.use('/api/videos', require('../routes/videos'));
app.use('/api/playlists', require('../routes/playlists'));

const PORT = 3000;
app.listen(PORT, () => console.log('API 3ilmnafi3 backend démarrée sur le port', PORT));

// Terminer un live et enregistrer la vidéo
app.post('/api/lives/:id/finish', authMiddleware, async (req, res) => {
  const { videoUrl } = req.body;
  const live = await Live.findById(req.params.id);
  if (!live) return res.status(404).json({ error: 'Live non trouvé' });
  live.isActive = false;
  // You may want to save the videoUrl to a Video model here
  await live.save();
  res.json({ success: true, live });
});

