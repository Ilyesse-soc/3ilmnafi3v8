// Test complet avec données JSON pour vérifier que tout fonctionne
const https = require('https');

console.log('🧪 TEST COMPLET FOLLOW/UNFOLLOW AVEC DONNÉES');
console.log('============================================\n');

function testApiWithData(method, path, data, callback) {
  const jsonData = JSON.stringify(data);
  
  const options = {
    hostname: '3ilmnafi3.digilocx.fr',
    port: 443,
    path: path,
    method: method,
    headers: {
      'Content-Type': 'application/json',
      'Content-Length': Buffer.byteLength(jsonData),
      'User-Agent': 'test-app/1.0'
    },
    timeout: 15000
  };

  console.log(`📤 Test ${method} ${path}`);
  console.log(`📝 Data:`, data);

  const req = https.request(options, (res) => {
    let responseData = '';
    
    res.on('data', (chunk) => {
      responseData += chunk;
    });
    
    res.on('end', () => {
      console.log(`📥 Status: ${res.statusCode}`);
      
      try {
        const jsonResponse = JSON.parse(responseData);
        console.log(`📋 Response:`, JSON.stringify(jsonResponse, null, 2));
        
        if (jsonResponse.success) {
          console.log(`✅ ${method} ${path} - SUCCÈS !`);
        } else {
          console.log(`⚠️ ${method} ${path} - Échec: ${jsonResponse.message}`);
        }
      } catch (e) {
        console.log(`📄 Raw response: ${responseData.substring(0, 300)}`);
      }
      
      console.log(''); // Ligne vide
      if (callback) setTimeout(callback, 1000);
    });
  });

  req.on('error', (e) => {
    console.log(`❌ Erreur: ${e.message}\n`);
    if (callback) setTimeout(callback, 1000);
  });

  req.on('timeout', () => {
    console.log(`❌ Timeout\n`);
    req.destroy();
    if (callback) setTimeout(callback, 1000);
  });

  req.write(jsonData);
  req.end();
}

// Données de test
const testUser1 = "user123";
const testUser2 = "target456";

// Test 1: Follow
console.log('1️⃣ Test FOLLOW...');
testApiWithData('POST', '/api/follow', {
  from: testUser1,
  to_username: testUser2
}, () => {

  // Test 2: Notification
  console.log('2️⃣ Test NOTIFICATION...');
  testApiWithData('POST', '/api/notify/follow', {
    from: testUser1,
    to_username: testUser2
  }, () => {

    // Test 3: Récupérer notifications
    console.log('3️⃣ Test RÉCUPÉRATION NOTIFICATIONS...');
    const options = {
      hostname: '3ilmnafi3.digilocx.fr',
      port: 443,
      path: `/api/notifications/${testUser2}`,
      method: 'GET',
      timeout: 10000
    };

    console.log(`📤 GET /api/notifications/${testUser2}`);

    const req = https.request(options, (res) => {
      let data = '';
      res.on('data', (chunk) => { data += chunk; });
      res.on('end', () => {
        console.log(`📥 Status: ${res.statusCode}`);
        try {
          const json = JSON.parse(data);
          console.log(`📋 Notifications:`, JSON.stringify(json, null, 2));
          console.log(`✅ Notifications récupérées: ${json.count || 0} notification(s)`);
        } catch (e) {
          console.log(`📄 Raw: ${data.substring(0, 200)}`);
        }
        
        setTimeout(() => {
          // Test 4: Unfollow
          console.log('\n4️⃣ Test UNFOLLOW...');
          testApiWithData('POST', '/api/unfollow', {
            from: testUser1,
            to_username: testUser2
          }, () => {
            
            console.log('\n🎯 RÉSUMÉ DES TESTS:');
            console.log('==================');
            console.log('✅ Si tous les tests montrent "success": true');
            console.log('   → Votre système follow/unfollow fonctionne parfaitement !');
            console.log('✅ Testez maintenant dans votre app Flutter');
            console.log('✅ Les notifications devraient apparaître dans la page notifications');
          });
        }, 1000);
      });
    });

    req.on('error', (e) => console.log(`❌ Erreur GET: ${e.message}`));
    req.end();
  });
});

console.log('Démarrage des tests...\n');