// Test du nouveau système DIRECT
const https = require('https');

console.log('🚀 TEST DU NOUVEAU SYSTÈME DIRECT');
console.log('=================================\n');

console.log('📋 NOUVEAU COMPORTEMENT:');
console.log('✅ Username exact trouvé → Follow DIRECT');
console.log('❌ Username pas trouvé → Message clair "introuvable"');
console.log('✅ Messages améliorés et plus clairs\n');

async function testDirectSystem() {
  // Test 1: Utilisateur inexistant
  console.log('1️⃣ Test avec utilisateur inexistant...');
  await testFollow('adminTest', 'utilisateur_inexistant_123');
  
  await new Promise(resolve => setTimeout(resolve, 2000));
  
  // Test 2: Utilisateur potentiellement existant
  console.log('\n2️⃣ Test avec utilisateur existant (salafi83)...');
  await testFollow('adminTest', 'salafi83');
  
  console.log('\n🎯 INSTRUCTIONS POUR TESTER:');
  console.log('============================');
  console.log('1. Uploadez le fichier followRoute.js corrigé sur O2Switch');
  console.log('2. Redémarrez le serveur ou attendez le redémarrage automatique');
  console.log('3. Testez dans votre app Flutter avec:');
  console.log('   - Un nom d\'utilisateur exact qui existe');
  console.log('   - Un nom d\'utilisateur qui n\'existe pas');
  console.log('4. Vous devriez voir des messages clairs');
}

async function testFollow(from, to) {
  return new Promise((resolve) => {
    const data = JSON.stringify({
      'from': from,
      'to_username': to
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

    console.log(`📡 Test: ${from} → ${to}`);

    const req = https.request(options, (res) => {
      let body = '';
      res.on('data', chunk => body += chunk);
      res.on('end', () => {
        console.log(`📥 Status: ${res.statusCode}`);
        
        try {
          const json = JSON.parse(body);
          console.log(`📋 Message: "${json.message}"`);
          
          if (json.success) {
            console.log('✅ SUCCÈS - Follow réussi !');
          } else {
            if (json.message.includes('introuvable')) {
              console.log('⚠️  Utilisateur introuvable (comportement attendu)');
            } else {
              console.log(`ℹ️  Autre: ${json.message}`);
            }
          }
        } catch (e) {
          console.log(`📄 Raw: ${body}`);
        }
        resolve();
      });
    });

    req.on('error', (e) => {
      console.log(`❌ Erreur: ${e.message}`);
      resolve();
    });

    req.write(data);
    req.end();
  });
}

testDirectSystem();