// Test rapide pour vérifier que l'API follow fonctionne
const http = require('http');

const testData = JSON.stringify({
  from: "test-user-id",
  to_username: "target-user"
});

const options = {
  hostname: '3ilmnafi3.digilocx.fr', // Remplace par ton domaine
  port: 443, // ou 80 selon ton config
  path: '/api/follow',
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    'Content-Length': Buffer.byteLength(testData)
  }
};

const req = http.request(options, (res) => {
  console.log(`📡 Status: ${res.statusCode}`);
  console.log(`📡 Headers:`, res.headers);
  
  let data = '';
  res.on('data', (chunk) => {
    data += chunk;
  });
  
  res.on('end', () => {
    console.log(`📥 Response: ${data}`);
  });
});

req.on('error', (e) => {
  console.error(`❌ Erreur: ${e.message}`);
});

req.write(testData);
req.end();

console.log('🧪 Test de l\'API /api/follow envoyé...');