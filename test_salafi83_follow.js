// Test follow avec l'utilisateur salafi83 trouvé
const https = require('https');

console.log('🧪 TEST FOLLOW AVEC UTILISATEUR SALAFI83');
console.log('=======================================\n');

const fromUser = "3ilmnafi3"; // Exemple d'utilisateur existant
const toUser = "salafi83;M19962006m;3"; // Username exact trouvé

console.log(`👥 Test: "${fromUser}" → "${toUser}"\n`);

async function testFollowSalafi83() {
  const data = JSON.stringify({
    'from': fromUser,
    'to_username': toUser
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

  console.log('📡 Test follow...');

  const req = https.request(options, (res) => {
    let body = '';
    res.on('data', chunk => body += chunk);
    res.on('end', () => {
      console.log(`📥 Status: ${res.statusCode}`);
      
      try {
        const json = JSON.parse(body);
        console.log(`📋 Response:`, JSON.stringify(json, null, 2));
        
        if (json.success) {
          console.log('🎉 SUCCÈS ! Le follow avec salafi83 fonctionne !');
          console.log('✅ Vous pouvez utiliser ce username dans votre app');
        } else {
          console.log(`⚠️ ${json.message}`);
          if (json.message.includes('introuvable')) {
            console.log('💡 L\'utilisateur source n\'existe peut-être pas');
            console.log('💡 Essayez avec "3imnafi3" ou "3ilmnafi3" comme source');
          }
        }
      } catch (e) {
        console.log(`📄 Raw body: ${body}`);
      }
      
      console.log('\n🎯 POUR VOTRE APP FLUTTER:');
      console.log('=========================');
      console.log('✅ Username à utiliser: "salafi83;M19962006m;3"');
      console.log('✅ Ou son ID: ad8e2d0a-f761-4cf0-87b9-1ad46ac48765');
      console.log('✅ Testez dans votre app maintenant !');
    });
  });

  req.on('error', (e) => console.log(`❌ Erreur: ${e.message}`));
  req.write(data);
  req.end();
}

testFollowSalafi83();