// Test avec des utilisateurs qui existent certainement
const https = require('https');

console.log('🧪 TEST AVEC UTILISATEURS EXISTANTS CONFIRMÉS');
console.log('============================================\n');

// Utilisateurs qu'on a vus dans la base
const testCases = [
  {from: '/adminTest', to: 'salafi83'},
  {from: '3ilmnafi3', to: 'salafi83'},
  {from: '/adminTest', to: '3ilmnafi3'},
  {from: 'Mohammed', to: 'salafi83'}
];

async function testExistingUsers() {
  for (let i = 0; i < testCases.length; i++) {
    const testCase = testCases[i];
    console.log(`${i+1}️⃣ Test: "${testCase.from}" → "${testCase.to}"`);
    
    const data = JSON.stringify({
      'from': testCase.from,
      'to_username': testCase.to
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

    await new Promise((resolve) => {
      const req = https.request(options, (res) => {
        let body = '';
        res.on('data', chunk => body += chunk);
        res.on('end', () => {
          console.log(`   📥 Status: ${res.statusCode}`);
          
          try {
            const json = JSON.parse(body);
            const message = json.message || '';
            
            if (json.success) {
              console.log(`   🎉 SUCCÈS !`);
            } else if (message.includes('introuvable')) {
              console.log(`   ❌ Utilisateur introuvable: ${message}`);
            } else {
              console.log(`   📝 Autre: ${message}`);
            }
          } catch (e) {
            console.log(`   📄 Raw: ${body}`);
          }
          
          setTimeout(resolve, 1500); // Pause entre les tests
        });
      });

      req.on('error', (e) => {
        console.log(`   ❌ Erreur: ${e.message}`);
        setTimeout(resolve, 1500);
      });

      req.write(data);
      req.end();
    });
  }
  
  console.log('\n🎯 DIAGNOSTIC:');
  console.log('===============');
  console.log('Si TOUS les tests montrent "introuvable":');
  console.log('👉 Le serveur utilise encore l\'ancien code');
  console.log('👉 Vous devez uploader le followRoute.js corrigé');
  console.log('');
  console.log('Si QUELQUES tests marchent:');
  console.log('👉 La correction fonctionne !');
  console.log('👉 Le problème vient des usernames "from" qui n\'existent pas');
}

testExistingUsers();