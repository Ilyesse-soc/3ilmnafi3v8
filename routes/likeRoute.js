const express = require('express');
const router = express.Router();
const Video = require('../models/VideoModel');
const User = require('../models/UserModel');

// Like une vidéo
router.post('/video', async (req, res) => {
  try {
    const { videoId, userId } = req.body;
    if (!videoId || !userId) {
      return res.status(400).json({ message: 'videoId et userId requis' });
    }

    console.log(`Tentative de like - videoId: ${videoId}, userId: ${userId}`);

    // Trouver la vidéo
    const video = await Video.findById(videoId);
    if (!video) return res.status(404).json({ message: 'Vidéo non trouvée' });

    // Empêcher le double like
    video.likesUsers = video.likesUsers || [];
    if (video.likesUsers.includes(userId)) {
      return res.status(400).json({ message: 'Déjà liké' });
    }

    // Incrémenter le compteur de la vidéo
    video.likes = (video.likes || 0) + 1;
    video.likesUsers.push(userId);
    await video.save();

    // Incrémenter le compteur de likes reçus du créateur
    if (video.uploaderId) {
      const uploader = await User.findById(video.uploaderId);
      if (uploader) {
        uploader.likesReceived = (uploader.likesReceived || 0) + 1;
        await uploader.save();
      }
    }

    console.log(`Like ajouté avec succès - likes: ${video.likes}`);

    res.json({ 
      success: true,
      message: 'Like ajouté', 
      likes: video.likes,
      videoId: videoId,
      userId: userId
    });
  } catch (err) {
    console.error('Erreur like:', err);
    res.status(500).json({ message: 'Erreur serveur', error: err.message });
  }
});

// Unlike une vidéo
router.delete('/video', async (req, res) => {
  try {
    const { videoId, userId } = req.body;
    if (!videoId || !userId) {
      return res.status(400).json({ message: 'videoId et userId requis' });
    }

    console.log(`Tentative de unlike - videoId: ${videoId}, userId: ${userId}`);

    const video = await Video.findById(videoId);
    if (!video) return res.status(404).json({ message: 'Vidéo non trouvée' });

    // Retirer le like
    video.likesUsers = video.likesUsers || [];
    const index = video.likesUsers.indexOf(userId);
    if (index === -1) {
      return res.status(400).json({ message: 'Pas encore liké' });
    }

    video.likes = Math.max((video.likes || 0) - 1, 0);
    video.likesUsers.splice(index, 1);
    await video.save();

    // Décrémenter le compteur du créateur
    if (video.uploaderId) {
      const uploader = await User.findById(video.uploaderId);
      if (uploader) {
        uploader.likesReceived = Math.max((uploader.likesReceived || 0) - 1, 0);
        await uploader.save();
      }
    }

    console.log(`Like retiré avec succès - likes: ${video.likes}`);

    res.json({ 
      success: true,
      message: 'Like retiré', 
      likes: video.likes,
      videoId: videoId,
      userId: userId
    });
  } catch (err) {
    console.error('Erreur unlike:', err);
    res.status(500).json({ message: 'Erreur serveur', error: err.message });
  }
});

module.exports = router;