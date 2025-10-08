// Script simple pour tester si vos routes API fonctionnent
const https = require('https');

console.log('Test des routes API...\n');

function testRoute(path, callback) {
  const options = {
    hostname: '3ilmnafi3.digilocx.fr',
    port: 443,
    path: path,
    method: 'GET',
    timeout: 10000
  };

  console.log('Test GET ' + path + '...');

  const req = https.request(options, (res) => {
    console.log('Status: ' + res.statusCode);
    
    if (res.statusCode === 200) {
      console.log('Route ' + path + ' fonctionne!\n');
    } else if (res.statusCode === 404) {
      console.log('Route ' + path + ' introuvable (404)\n');
    } else if (res.statusCode === 429) {
      console.log('Route ' + path + ' rate-limitee (429)\n');
    } else {
      console.log('Route ' + path + ' - code: ' + res.statusCode + '\n');
    }
    
    if (callback) callback();
  });

  req.on('error', (e) => {
    console.log('Erreur sur ' + path + ': ' + e.message + '\n');
    if (callback) callback();
  });

  req.on('timeout', () => {
    console.log('Timeout sur ' + path + '\n');
    req.destroy();
    if (callback) callback();
  });

  req.end();
}

// Tester les routes une par une
testRoute('/', () => {
  testRoute('/api/subcategories', () => {
    console.log('DIAGNOSTIC:');
    console.log('===========');
    console.log('Si les routes retournent 404:');
    console.log('1. Verifiez que server_o2switch.js est actif sur votre serveur');
    console.log('2. Verifiez que les fichiers routes/ sont uploades');
    console.log('3. Redemarrez votre serveur Node.js');
    console.log('4. Utilisez: node server_o2switch.js');
    console.log('\nFichiers requis:');
    console.log('- server_o2switch.js');
    console.log('- dataManager.js');
    console.log('- routes/followRoute.js');
    console.log('- routes/notificationRoute.js');
    console.log('- routes/subcategoryRoute.js');
  });
});