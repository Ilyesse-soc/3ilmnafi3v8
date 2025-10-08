// Test avec de VRAIS utilisateurs de votre base de données
const https = require('https');

console.log('🔥 TEST AVEC VRAIS UTILISATEURS DE VOTRE APP');
console.log('=============================================\n');

// 🚨 REMPLACEZ CES VALEURS par de vrais usernames de votre app !
const realUser1 = "admin";    // 👈 Remplacez par un vrai username
const realUser2 = "isma";     // 👈 Remplacez par un autre vrai username

console.log(`👥 Test: ${realUser1} → ${realUser2}\n`);

async function testWithRealUsers() {
  const data = JSON.stringify({
    'from': realUser1,
    'to_username': realUser2
  });

  const options = {
    hostname: '3ilmnafi3.digilocx.fr',
    port: 443,
    path: '/api/follow',
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'User-Agent': '3ilm-nafi3-app/1.0',
      'Content-Length': Buffer.byteLength(data)
    }
  };

  console.log('📡 Test follow avec vrais utilisateurs...');

  const req = https.request(options, (res) => {
    let body = '';
    res.on('data', chunk => body += chunk);
    res.on('end', () => {
      console.log(`📥 Status: ${res.statusCode}`);
      
      try {
        const json = JSON.parse(body);
        console.log(`📋 Response:`, JSON.stringify(json, null, 2));
        
        if (json.success) {
          console.log('🎉 SUCCÈS ! Le follow fonctionne avec de vrais utilisateurs !');
          console.log('✅ Votre app Flutter devrait maintenant fonctionner');
        } else {
          console.log(`⚠️ ${json.message}`);
          if (json.message.includes('introuvable')) {
            console.log('💡 Changez realUser1 et realUser2 dans ce fichier');
            console.log('💡 Utilisez des usernames qui existent dans votre app');
          }
        }
      } catch (e) {
        console.log(`📄 Raw body: ${body}`);
      }
    });
  });

  req.on('error', (e) => console.log(`❌ Erreur: ${e.message}`));
  req.write(data);
  req.end();
}

testWithRealUsers();