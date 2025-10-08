// Test complet pour diagnostiquer les problèmes avec les API follow/unfollow
const https = require('https');

console.log('🔍 DIAGNOSTIC COMPLET DES API FOLLOW/UNFOLLOW');
console.log('===============================================\n');

function testRoute(method, path, data = null, callback) {
  const options = {
    hostname: '3ilmnafi3.digilocx.fr',
    port: 443,
    path: path,
    method: method,
    timeout: 15000,
    headers: {
      'User-Agent': 'test-script/1.0'
    }
  };

  if (data) {
    options.headers['Content-Type'] = 'application/json';
    options.headers['Content-Length'] = Buffer.byteLength(data);
  }

  console.log(`📤 Test ${method} ${path}...`);

  const req = https.request(options, (res) => {
    let responseData = '';
    
    res.on('data', (chunk) => {
      responseData += chunk;
    });
    
    res.on('end', () => {
      console.log(`📥 Status: ${res.statusCode}`);
      
      if (res.statusCode === 200 || res.statusCode === 201) {
        console.log(`✅ ${method} ${path} fonctionne!`);
        if (responseData) {
          try {
            const json = JSON.parse(responseData);
            console.log(`📝 Response: ${JSON.stringify(json, null, 2)}`);
          } catch (e) {
            console.log(`📝 Response: ${responseData.substring(0, 200)}`);
          }
        }
      } else if (res.statusCode === 404) {
        console.log(`❌ ${method} ${path} - Route introuvable (404)`);
      } else if (res.statusCode === 429) {
        console.log(`⚠️ ${method} ${path} - Rate limite (429)`);
      } else if (res.statusCode === 500) {
        console.log(`❌ ${method} ${path} - Erreur serveur (500)`);
        console.log(`📝 Error: ${responseData.substring(0, 300)}`);
      } else {
        console.log(`⚠️ ${method} ${path} - Code: ${res.statusCode}`);
        console.log(`📝 Response: ${responseData.substring(0, 200)}`);
      }
      
      console.log(''); // Ligne vide
      if (callback) callback();
    });
  });

  req.on('error', (e) => {
    console.log(`❌ ${method} ${path} - Erreur: ${e.message}\n`);
    if (callback) callback();
  });

  req.on('timeout', () => {
    console.log(`❌ ${method} ${path} - Timeout\n`);
    req.destroy();
    if (callback) callback();
  });

  if (data) {
    req.write(data);
  }
  req.end();
}

// Test 1: Page d'accueil
console.log('1️⃣ Test de base...');
testRoute('GET', '/', null, () => {
  
  // Test 2: Routes API existantes
  console.log('2️⃣ Test routes API existantes...');
  testRoute('GET', '/api/subcategories', null, () => {
    
    // Test 3: Route follow avec GET
    console.log('3️⃣ Test route follow...');
    testRoute('GET', '/api/follow', null, () => {
      
      // Test 4: Route follow avec POST
      console.log('4️⃣ Test follow POST...');
      const followData = JSON.stringify({
        from: "test-user-123",
        to_username: "target-user"
      });
      
      testRoute('POST', '/api/follow', followData, () => {
        
        // Test 5: Route unfollow
        console.log('5️⃣ Test unfollow...');
        const unfollowData = JSON.stringify({
          from: "test-user-123",
          to_username: "target-user"
        });
        
        testRoute('POST', '/api/unfollow', unfollowData, () => {
          
          // Test 6: Route notifications
          console.log('6️⃣ Test notifications...');
          testRoute('GET', '/api/notifications/test-user-123', null, () => {
            
            // Conclusions
            setTimeout(() => {
              console.log('🎯 CONCLUSIONS ET PROCHAINES ÉTAPES:');
              console.log('=====================================');
              console.log('Si les routes follow/unfollow retournent 404:');
              console.log('1. Votre serveur n\'utilise pas encore les nouveaux fichiers');
              console.log('2. Vérifiez que index.js contient les imports followRoute/notificationRoute');
              console.log('3. Vérifiez que dataManager.js existe sur le serveur');
              console.log('4. Redémarrez le serveur: npm start ou node index.js');
              console.log('');
              console.log('Si vous voyez des erreurs 500:');
              console.log('1. Il y a une erreur dans le code côté serveur');
              console.log('2. Vérifiez les logs du serveur pour plus de détails');
              console.log('');
              console.log('Si vous voyez des 429:');
              console.log('1. TigerProtect bloque encore vos requêtes');
              console.log('2. Allez dans cPanel > TigerProtect > Désactiver rate-limiting');
            }, 1000);
          });
        });
      });
    });
  });
});

console.log('Début des tests...\n');