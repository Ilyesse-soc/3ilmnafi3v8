const express = require('express');
const router = express.Router();
const Playlist = require('./Playlist');

// Créer une playlist
router.post('/', async (req, res) => {
  const { name, ownerId, videoIds } = req.body;
  const playlist = new Playlist({ name, ownerId, videoIds });
  await playlist.save();
  res.status(201).json(playlist);
});

// Récupérer toutes les playlists
router.get('/', async (req, res) => {
  const playlists = await Playlist.find().populate('ownerId').populate('videoIds');
  res.json(playlists);
});


// Modifier une playlist
router.put('/:id', async (req, res) => {
  const { name, videoIds } = req.body;
  const playlist = await Playlist.findByIdAndUpdate(
    req.params.id,
    { name, videoIds },
    { new: true }
  );
  if (!playlist) return res.status(404).json({ message: 'Playlist non trouvée.' });
  res.json(playlist);
});

// Supprimer une playlist
router.delete('/:id', async (req, res) => {
  const playlist = await Playlist.findByIdAndDelete(req.params.id);
  if (!playlist) return res.status(404).json({ message: 'Playlist non trouvée.' });
  res.json({ message: 'Playlist supprimée.' });
});

module.exports = router;
