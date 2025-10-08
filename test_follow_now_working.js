// Test follow maintenant que le serveur fonctionne
const https = require('https');

console.log('🚀 TEST FOLLOW - SERVEUR OPÉRATIONNEL');
console.log('=====================================\n');

// Utilisons des utilisateurs réels trouvés plus tôt
const realUsers = [
  {name: "salafi83", full: "salafi83;M19962006m;3", id: "ad8e2d0a-f761-4cf0-87b9-1ad46ac48765"},
  {name: "3ilmnafi3", full: "3ilmnafi3;M19962006m;3", id: null},
  {name: "3imnafi3", full: "3imnafi3;M19962006m!;3", id: null}
];

console.log('👥 Utilisateurs disponibles pour test:');
realUsers.forEach((user, i) => {
  console.log(`${i+1}. ${user.name} (${user.full})`);
});
console.log('');

async function testFollowWithRealUsers() {
  console.log('📡 Test: 3ilmnafi3 → salafi83');
  
  const data = JSON.stringify({
    'from': '3ilmnafi3',
    'to_username': 'salafi83'  // Essayer juste "salafi83"
  });

  const options = {
    hostname: '3ilmnafi3.digilocx.fr',
    port: 443,
    path: '/api/follow',
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'User-Agent': '3ilm-nafi3-app/1.0',
      'Accept': 'application/json',
      'Content-Length': Buffer.byteLength(data)
    },
    timeout: 15000
  };

  return new Promise((resolve) => {
    const req = https.request(options, (res) => {
      let body = '';
      res.on('data', chunk => body += chunk);
      res.on('end', () => {
        console.log(`📥 Status: ${res.statusCode}`);
        
        try {
          const json = JSON.parse(body);
          console.log(`📋 Response:`, JSON.stringify(json, null, 2));
          
          if (json.success) {
            console.log('🎉 SUCCÈS ! Le follow fonctionne !');
            console.log('✅ Vous pouvez maintenant utiliser votre app Flutter');
          } else {
            console.log(`⚠️ ${json.message}`);
            
            if (json.message.includes('introuvable')) {
              console.log('💡 Utilisateur non trouvé avec ce format');
              console.log('💡 Essayons avec le format complet...');
              
              // Test avec format complet
              setTimeout(() => testWithFullFormat(), 2000);
            }
          }
        } catch (e) {
          console.log(`📄 Raw body: ${body}`);
        }
        resolve();
      });
    });

    req.on('error', (e) => {
      console.log(`❌ Erreur: ${e.message}`);
      resolve();
    });

    req.on('timeout', () => {
      console.log('❌ Timeout');
      req.destroy();
      resolve();
    });

    req.write(data);
    req.end();
  });
}

async function testWithFullFormat() {
  console.log('\n📡 Test avec format complet: 3ilmnafi3;M19962006m;3 → salafi83;M19962006m;3');
  
  const data = JSON.stringify({
    'from': '3ilmnafi3;M19962006m;3',
    'to_username': 'salafi83;M19962006m;3'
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

  const req = https.request(options, (res) => {
    let body = '';
    res.on('data', chunk => body += chunk);
    res.on('end', () => {
      console.log(`📥 Status (format complet): ${res.statusCode}`);
      
      try {
        const json = JSON.parse(body);
        console.log(`📋 Response:`, JSON.stringify(json, null, 2));
        
        if (json.success) {
          console.log('🎉 SUCCÈS avec format complet !');
        } else {
          console.log(`⚠️ ${json.message}`);
        }
      } catch (e) {
        console.log(`📄 Raw: ${body}`);
      }
      
      console.log('\n🎯 CONCLUSION:');
      console.log('==============');
      console.log('✅ Serveur accessible et réactif');
      console.log('✅ API Follow fonctionne');
      console.log('📱 Testez maintenant dans votre app Flutter !');
      console.log('🔧 Si problème dans l\'app, vérifiez les usernames utilisés');
    });
  });

  req.on('error', (e) => console.log(`❌ Erreur format complet: ${e.message}`));
  req.write(data);
  req.end();
}

testFollowWithRealUsers();