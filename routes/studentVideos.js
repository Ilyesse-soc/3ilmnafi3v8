const express = require('express');
const multer = require('multer');
const path = require('path');
const router = express.Router();

// Stockage local des vidéos et images
const storage = multer.diskStorage({
  destination: function (req, file, cb) {
    cb(null, 'uploads/');
  },
  filename: function (req, file, cb) {
    cb(null, Date.now() + '-' + file.originalname);
  }
});
const upload = multer({ storage });

// Mock DB
let studentVideos = [];

// POST /api/student-videos : upload vidéo + infos
router.post('/', upload.fields([{ name: 'video' }, { name: 'image' }]), (req, res) => {
  const { title, bio, name, userId } = req.body;
  const videoFile = req.files['video']?.[0];
  const imageFile = req.files['image']?.[0];
  
  if (!videoFile) return res.status(400).json({ error: 'Vidéo manquante' });
  if (!userId) return res.status(400).json({ error: 'ID utilisateur manquant' });
  
  const videoUrl = '/uploads/' + videoFile.filename;
  const imageUrl = imageFile ? '/uploads/' + imageFile.filename : '';
  const videoObj = {
    id: Date.now().toString(),
    title,
    bio,
    name,
    userId, // Associer la vidéo à l'utilisateur
    video: videoUrl,
    image: imageUrl,
    createdAt: new Date().toISOString()
  };
  studentVideos.push(videoObj);
  res.json(videoObj);
});

// GET /api/student-videos : liste des vidéos (filtrées par utilisateur)
router.get('/', (req, res) => {
  const { userId } = req.query;
  
  if (userId) {
    // Filtrer les vidéos pour l'utilisateur spécifié
    const userVideos = studentVideos.filter(video => video.userId === userId);
    res.json(userVideos);
  } else {
    // Si pas d'utilisateur spécifié, retourner toutes les vidéos (pour admin)
    res.json(studentVideos);
  }
});

// DELETE /api/student-videos/:id : supprimer une vidéo
router.delete('/:id', (req, res) => {
  const { id } = req.params;
  const { userId } = req.query; // L'utilisateur qui demande la suppression
  
  const videoIndex = studentVideos.findIndex(video => video.id === id);
  if (videoIndex === -1) {
    return res.status(404).json({ error: 'Vidéo non trouvée' });
  }
  
  const video = studentVideos[videoIndex];
  
  // Vérifier que l'utilisateur peut supprimer cette vidéo (seulement sa propre vidéo)
  if (video.userId !== userId) {
    return res.status(403).json({ error: 'Vous ne pouvez supprimer que vos propres vidéos' });
  }
  
  // Supprimer la vidéo
  studentVideos.splice(videoIndex, 1);
  res.json({ message: 'Vidéo supprimée avec succès', deletedVideo: video });
});

module.exports = router;
