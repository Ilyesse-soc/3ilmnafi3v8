const express = require('express');
const router = express.Router();

// Route de test pour vérifier que le module fonctionne
router.get('/test', (req, res) => {
  res.json({
    success: true,
    message: 'Route videos fonctionnelle',
    timestamp: new Date().toISOString()
  });
});

// Route pour récupérer toutes les vidéos
router.get('/', (req, res) => {
  try {
    // TODO: Implémenter la logique pour récupérer les vidéos
    res.json({
      success: true,
      videos: [],
      message: 'Endpoint vidéos à implémenter'
    });
  } catch (error) {
    console.error('❌ Erreur récupération vidéos:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur serveur'
    });
  }
});

// Route pour récupérer les vidéos par thème
router.get('/theme/:themeId', (req, res) => {
  try {
    const { themeId } = req.params;
    
    // TODO: Implémenter la logique pour récupérer les vidéos par thème
    res.json({
      success: true,
      videos: [],
      themeId: themeId,
      message: 'Endpoint vidéos par thème à implémenter'
    });
  } catch (error) {
    console.error('❌ Erreur récupération vidéos par thème:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur serveur'
    });
  }
});

// Route pour récupérer les vidéos valides d'un thème (pour le système de profils)
router.get('/isvalid/theme/:themeId', (req, res) => {
  try {
    const { themeId } = req.params;
    const { includeAuthorInfo, userId } = req.query;
    
    console.log(`🔍 Récupération vidéos thème ${themeId}, includeAuthorInfo=${includeAuthorInfo}, userId=${userId}`);
    
    // TODO: Implémenter la logique réelle avec base de données
    // Pour l'instant, renvoyer des données de test
    const mockVideos = [
      {
        _id: 'video_1',
        title: 'Vidéo de test 1',
        description: 'Description test',
        url: 'uploads/test1.mp4',
        themeId: themeId,
        subcategories: ['test'],
        isValid: true,
        createdAt: new Date().toISOString(),
        uploader: {
          id: 'user_1',
          username: 'Test User 1'
        },
        // Infos profil si demandées
        ...(includeAuthorInfo === 'true' && {
          authorId: 'user_1',
          authorName: 'Test User 1',
          authorAvatar: null,
          authorLikesCount: 5,
          isAuthorLikedByCurrentUser: false
        })
      }
    ];
    
    res.json({
      success: true,
      videos: mockVideos,
      total: mockVideos.length,
      themeId
    });
  } catch (error) {
    console.error('❌ Erreur récupération vidéos valides:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur serveur'
    });
  }
});

module.exports = router;