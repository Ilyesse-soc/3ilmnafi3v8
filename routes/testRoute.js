const express = require('express');
const router = express.Router();

// Route de test simple
router.get('/test', (req, res) => {
  res.json({ success: true, message: 'Route de test fonctionne!' });
});

module.exports = router;