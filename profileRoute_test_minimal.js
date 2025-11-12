const express = require('express');
const router = express.Router();

// Version test minimale pour vérifier que ça marche
router.post('/:profileId/like', (req, res) => {
  res.json({
    success: true,
    message: "Route profiles fonctionne - version test",
    profileId: req.params.profileId,
    userId: req.body.userId,
    likesCount: 1
  });
});

module.exports = router;