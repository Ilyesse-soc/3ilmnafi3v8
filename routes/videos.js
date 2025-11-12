const express = require('express');
const router = express.Router();

// Modèle Video temporaire (à remplacer par le vrai modèle)
const Video = {
  save: async function() { return this; },
  find: async function() { return { populate: () => [] }; },
  findByIdAndUpdate: async function() { return null; },
  findByIdAndDelete: async function() { return null; }
};

// Upload vidéo (version simplifiée)
router.post('/', async (req, res) => {
  try {
    const { title, description, studentId } = req.body;
    const video = {
      id: Date.now(),
      title,
      description,
      student: studentId,
      createdAt: new Date()
    };
    res.json({ success: true, video, message: "Vidéo créée avec succès (mode temporaire)" });
  } catch (error) {
    res.status(500).json({ error: "Erreur lors de la création de la vidéo" });
  }
});

// Liste des vidéos
router.get('/', async (req, res) => {
  try {
    const videos = [
      { id: 1, title: "Vidéo test 1", description: "Description test", student: "user1" },
      { id: 2, title: "Vidéo test 2", description: "Description test", student: "user2" }
    ];
    res.json({ success: true, videos, message: "Mode temporaire - vidéos de test" });
  } catch (error) {
    res.status(500).json({ error: "Erreur lors de la récupération des vidéos" });
  }
});


// Détail d'une vidéo
router.get('/:id', async (req, res) => {
  try {
    const video = { 
      id: req.params.id, 
      title: "Vidéo test " + req.params.id, 
      description: "Description test",
      student: "user1"
    };
    res.json({ success: true, video, message: "Mode temporaire" });
  } catch (error) {
    res.status(500).json({ error: "Erreur lors de la récupération de la vidéo" });
  }
});

// Modifier une vidéo
router.put('/:id', async (req, res) => {
  try {
    const { title, description } = req.body;
    const video = { 
      id: req.params.id, 
      title, 
      description,
      updatedAt: new Date()
    };
    res.json({ success: true, video, message: "Vidéo modifiée avec succès (mode temporaire)" });
  } catch (error) {
    res.status(500).json({ error: "Erreur lors de la modification de la vidéo" });
  }
});

// Supprimer une vidéo
router.delete('/:id', async (req, res) => {
  try {
    res.json({ 
      success: true, 
      message: `Vidéo ${req.params.id} supprimée avec succès (mode temporaire)` 
    });
  } catch (error) {
    res.status(500).json({ error: "Erreur lors de la suppression de la vidéo" });
  }
});

module.exports = router;
