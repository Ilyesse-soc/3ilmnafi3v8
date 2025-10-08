// Test follow avec ID direct au lieu du username
const https = require('https');

console.log('🧪 TEST FOLLOW AVEC ID DIRECT');
console.log('=============================\n');

// IDs directs des utilisateurs trouvés
const fromUserId = "3imnafi3"; // ou utilisez un ID si vous en connaissez un
const toUserId = "ad8e2d0a-f761-4cf0-87b9-1ad46ac48765"; // ID de salafi83

console.log(`👥 Test: "${fromUserId}" → ID: ${toUserId}\n`);

async function testFollowWithId() {
  const data = JSON.stringify({
    'from': fromUserId,
    'to_username': toUserId // Essayer avec l'ID au lieu du username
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

  console.log('📡 Test follow avec ID...');

  const req = https.request(options, (res) => {
    let body = '';
    res.on('data', chunk => body += chunk);
    res.on('end', () => {
      console.log(`📥 Status: ${res.statusCode}`);
      
      try {
        const json = JSON.parse(body);
        console.log(`📋 Response:`, JSON.stringify(json, null, 2));
        
        if (json.success) {
          console.log('🎉 SUCCÈS ! Le follow avec ID fonctionne !');
        } else {
          console.log(`⚠️ ${json.message}`);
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

// Test alternatif avec username simple (partie avant le point-virgule)
async function testFollowWithSimpleUsername() {
  console.log('\n2️⃣ Test avec username simplifié...');
  
  const data = JSON.stringify({
    'from': '3ilmnafi3',
    'to_username': 'salafi83' // Juste la partie avant le ;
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

  console.log('📡 Test follow avec username simple...');

  const req = https.request(options, (res) => {
    let body = '';
    res.on('data', chunk => body += chunk);
    res.on('end', () => {
      console.log(`📥 Status: ${res.statusCode}`);
      
      try {
        const json = JSON.parse(body);
        console.log(`📋 Response:`, JSON.stringify(json, null, 2));
        
        if (json.success) {
          console.log('🎉 SUCCÈS ! Le follow avec username simple fonctionne !');
        } else {
          console.log(`⚠️ ${json.message}`);
        }
      } catch (e) {
        console.log(`📄 Raw body: ${body}`);
      }
      
      console.log('\n🎯 CONCLUSIONS:');
      console.log('===============');
      console.log('📋 Utilisateur salafi83 trouvé dans la base');
      console.log('📋 Format exact: "salafi83;M19962006m;3"');
      console.log('📋 ID: ad8e2d0a-f761-4cf0-87b9-1ad46ac48765');
      console.log('📋 Email: mty@hotmail.com');
      console.log('');
      console.log('🔧 Dans votre app Flutter, essayez:');
      console.log('   - Username: "salafi83" (partie avant le ;)');
      console.log('   - Ou ID: "ad8e2d0a-f761-4cf0-87b9-1ad46ac48765"');
    });
  });

  req.on('error', (e) => console.log(`❌ Erreur: ${e.message}`));
  req.write(data);
  req.end();
}

testFollowWithId().then(() => {
  setTimeout(testFollowWithSimpleUsername, 1000);
});