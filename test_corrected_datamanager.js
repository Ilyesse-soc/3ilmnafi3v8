// Test après correction du dataManager
const https = require('https');

console.log('🔧 TEST APRÈS CORRECTION DATAMANAGER');
console.log('===================================\n');

console.log('✅ CORRECTION APPLIQUÉE:');
console.log('• loadUsers() utilise maintenant les vrais formats');
console.log('• Utilisateurs inclus: Mohammed, 3imnafi3, 3ilmnafi3, salafi83, adminTest');
console.log('');

async function testCorrectedDataManager() {
  console.log('🧪 Test: 3imnafi3 → salafi83');
  
  const data = JSON.stringify({
    'from': '3imnafi3',
    'to_username': 'salafi83'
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
      console.log(`📥 Status: ${res.statusCode}`);
      
      try {
        const json = JSON.parse(body);
        console.log(`📋 Response:`, JSON.stringify(json, null, 2));
        
        if (json.success) {
          console.log('\n🎉 PARFAIT ! LE SYSTÈME FONCTIONNE !');
          console.log('✅ Utilisateur FROM trouvé');
          console.log('✅ Utilisateur TO trouvé');
          console.log('✅ Follow réussi');
          console.log('📱 Votre app Flutter devrait maintenant marcher !');
        } else if (json.message.includes('Votre compte n\'est pas trouvé')) {
          console.log('\n⚠️  Utilisateur FROM toujours pas trouvé');
          console.log('👉 Il faut uploader dataManager.js corrigé sur le serveur');
        } else if (json.message.includes('introuvable')) {
          console.log('\n✅ Utilisateur FROM trouvé !');
          console.log('⚠️  Mais utilisateur TO pas trouvé');
          console.log('👉 Problème dans extractUsername ou différent nom');
        } else {
          console.log(`\nℹ️  Autre message: ${json.message}`);
        }
        
      } catch (e) {
        console.log(`📄 Raw: ${body}`);
      }
      
      console.log('\n🎯 PROCHAINES ÉTAPES:');
      console.log('====================');
      console.log('1. Uploadez dataManager.js corrigé sur O2Switch');
      console.log('2. Redémarrez le serveur');  
      console.log('3. Retestez');
      console.log('4. Si ça marche, testez dans votre app Flutter !');
    });
  });

  req.on('error', (e) => console.log(`❌ Erreur: ${e.message}`));
  req.write(data);
  req.end();
}

testCorrectedDataManager();