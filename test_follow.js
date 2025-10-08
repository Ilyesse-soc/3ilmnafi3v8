// Test spécifique de la route /api/follow
const https = require('https');

console.log('Test specifique de /api/follow...\n');

// Test 1: GET sur /api/follow (pour voir si la route existe)
const options1 = {
  hostname: '3ilmnafi3.digilocx.fr',
  port: 443,
  path: '/api/follow',
  method: 'GET',
  timeout: 10000
};

console.log('Test GET /api/follow...');

const req1 = https.request(options1, (res) => {
  console.log('Status GET /api/follow: ' + res.statusCode);
  
  if (res.statusCode === 404) {
    console.log('PROBLEME: La route /api/follow n\'existe pas!');
    console.log('SOLUTION: Votre serveur n\'utilise pas followRoute.js');
  } else {
    console.log('Route /api/follow existe, testons POST...');
    
    // Test 2: POST sur /api/follow
    setTimeout(() => {
      const testData = JSON.stringify({
        from: "test-user",
        to_username: "target"
      });

      const options2 = {
        hostname: '3ilmnafi3.digilocx.fr',
        port: 443,
        path: '/api/follow',
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'Content-Length': Buffer.byteLength(testData),
          'User-Agent': 'test-script'
        },
        timeout: 15000
      };

      console.log('\nTest POST /api/follow...');

      const req2 = https.request(options2, (res) => {
        console.log('Status POST /api/follow: ' + res.statusCode);
        
        let data = '';
        res.on('data', (chunk) => {
          data += chunk;
        });
        
        res.on('end', () => {
          if (res.statusCode === 429) {
            console.log('Rate-limite detectee (429)');
            console.log('SOLUTION: Attendez quelques minutes ou desactivez TigerProtect');
          } else if (res.statusCode === 404) {
            console.log('Route POST /api/follow introuvable');
            console.log('SOLUTION: Votre serveur n\'utilise pas followRoute.js');
          } else if (res.statusCode >= 200 && res.statusCode < 300) {
            console.log('POST /api/follow fonctionne!');
            console.log('Reponse: ' + data.substring(0, 200));
          } else {
            console.log('Code inattendu: ' + res.statusCode);
            console.log('Reponse: ' + data.substring(0, 200));
          }
          
          console.log('\nCONCLUSIONS:');
          console.log('============');
          if (res.statusCode === 404) {
            console.log('Votre serveur O2Switch n\'utilise PAS les nouveaux fichiers');
            console.log('Actions:');
            console.log('1. Uploadez server_o2switch.js sur votre serveur');
            console.log('2. Uploadez routes/followRoute.js');
            console.log('3. Uploadez dataManager.js');
            console.log('4. Redemarrez avec: node server_o2switch.js');
          } else if (res.statusCode === 429) {
            console.log('TigerProtect bloque vos requetes');
            console.log('Actions:');
            console.log('1. Allez dans cPanel > TigerProtect');
            console.log('2. Desactivez le rate-limiting pour /api/*');
            console.log('3. Ou attendez 5 minutes');
          }
        });
      });

      req2.on('error', (e) => {
        console.log('Erreur POST: ' + e.message);
      });

      req2.write(testData);
      req2.end();
    }, 2000);
  }
});

req1.on('error', (e) => {
  console.log('Erreur GET: ' + e.message);
});

req1.end();