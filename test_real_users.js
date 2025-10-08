// Test avec des utilisateurs qui existent vraiment dans votre app
const https = require('https');

console.log('🔥 TEST AVEC VRAIS UTILISATEURS');
console.log('===============================\n');

// Remplacez ces valeurs par de vrais utilisateurs de votre app
const realUser1 = "admin";  // Changez par un vrai username
const realUser2 = "test";   // Changez par un autre vrai username

console.log(`👥 Test avec utilisateurs: ${realUser1} → ${realUser2}\n`);

function testWithRealUsers(method, path, data, callback) {
  const jsonData = JSON.stringify(data);
  
  const options = {
    hostname: '3ilmnafi3.digilocx.fr',
    port: 443,
    path: path,
    method: method,
    headers: {
      'Content-Type': 'application/json',
      'Content-Length': Buffer.byteLength(jsonData)
    },
    timeout: 10000
  };

  console.log(`📤 ${method} ${path} avec:`, data);

  const req = https.request(options, (res) => {
    let responseData = '';
    res.on('data', (chunk) => { responseData += chunk; });
    res.on('end', () => {
      console.log(`📥 Status: ${res.statusCode}`);
      try {
        const json = JSON.parse(responseData);
        console.log(`📋 Response:`, JSON.stringify(json, null, 2));
        
        if (json.success) {
          console.log(`🎉 SUCCÈS !`);
        } else {
          console.log(`⚠️ ${json.message}`);
        }
      } catch (e) {
        console.log(`📄 Raw: ${responseData}`);
      }
      console.log('');
      if (callback) setTimeout(callback, 1000);
    });
  });

  req.on('error', (e) => {
    console.log(`❌ Erreur: ${e.message}\n`);
    if (callback) setTimeout(callback, 1000);
  });

  req.write(jsonData);
  req.end();
}

// Test follow
testWithRealUsers('POST', '/api/follow', {
  from: realUser1,
  to_username: realUser2
}, () => {
  
  console.log('📋 INSTRUCTIONS POUR TESTER AVEC VOS VRAIS UTILISATEURS:');
  console.log('=======================================================');
  console.log('1. Modifiez les variables realUser1 et realUser2');
  console.log('2. Utilisez des usernames qui existent dans votre app');
  console.log('3. Relancez: node test_real_users.js');
  console.log('4. Si success: true → Testez dans Flutter !');
});

console.log('🚀 Démarrage du test...\n');