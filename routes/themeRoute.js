const express = require('express');
const router = express.Router();

// Routes pour les thèmes

// GET /api/themes - Récupérer tous les thèmes
router.get('/', async (req, res) => {
  try {
    // TODO: Implémenter la logique pour récupérer les thèmes
    // selon votre base de données (PostgreSQL/MongoDB)
    
    // Réponse temporaire
    const themes = [
      { id: 'tawhid', name: 'Tawhid', color: '#345d42' },
      { id: 'science', name: 'Science', color: '#345d42' },
      { id: 'priere', name: 'Prière', color: '#ff751f' },
      { id: 'ramadan', name: 'Ramadan', color: '#ff751f' },
    ];

    res.json({
      success: true,
      themes: themes
    });
  } catch (error) {
    console.error('❌ Erreur récupération thèmes:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Erreur serveur' 
    });
  }
});

// GET /api/themes/:id - Récupérer un thème spécifique
router.get('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    
    // TODO: Récupérer le thème depuis la base de données
    
    // Réponse temporaire
    const theme = {
      id: id,
      name: id.charAt(0).toUpperCase() + id.slice(1),
      description: `Description du thème ${id}`,
      color: '#345d42'
    };

    res.json({
      success: true,
      theme: theme
    });
  } catch (error) {
    console.error('❌ Erreur récupération thème:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Erreur serveur' 
    });
  }
});

module.exports = router;