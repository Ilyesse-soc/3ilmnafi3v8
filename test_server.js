// Fichier de test à mettre sur votre serveur O2Switch
const express = require('express');
const app = express();

app.use(express.json());

// Route de test simple
app.post('/api/follow', (req, res) => {
  console.log('Route /api/follow appelée !');
  res.json({ success: true, message: 'Route follow fonctionne!' });
});

app.get('/', (req, res) => {
  res.send('Serveur de test actif');
});

const port = process.env.PORT || 3000;
app.listen(port, () => {
  console.log('Serveur de test sur port ' + port);
});

// Test immédiat
console.log('Test serveur démarré - routes disponibles:');
console.log('GET  / -> Page d\'accueil');
console.log('POST /api/follow -> Route de test');