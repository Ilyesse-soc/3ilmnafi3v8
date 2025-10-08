// Test de la fonction corrigée
const https = require('https');

console.log('🔧 TEST DE LA CORRECTION - FONCTION findUserByUsername');
console.log('====================================================\n');

console.log('✅ CORRECTION APPLIQUÉE:');
console.log('• extractUsername fonctionne maintenant pour TOUS les formats');
console.log('• Format "/username;pass;level" → username');
console.log('• Format "username;pass;level" → username (NOUVEAU !)');
console.log('• Username simple → username');
console.log('');

async function testCorrectedFunction() {
  console.log('🧪 Test avec salafi83 (qui devrait maintenant marcher)...');
  
  const data = JSON.stringify({
    'from': '3ilmnafi3',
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
        
        if (res.statusCode === 404 && json.message.includes('introuvable')) {
          console.log('❌ TOUJOURS PAS TROUVÉ');
          console.log('💡 Il faut peut-être redémarrer le serveur pour appliquer les changements');
          console.log('💡 Ou utiliser un username "from" qui existe aussi');
        } else if (json.success) {
          console.log('🎉 SUCCÈS ! La correction fonctionne !');
        } else if (json.message && !json.message.includes('introuvable')) {
          console.log('✅ UTILISATEUR TROUVÉ ! (autre erreur mais pas "introuvable")');
          console.log(`📝 Message: ${json.message}`);
        }
        
      } catch (e) {
        console.log(`📄 Raw: ${body}`);
      }
      
      setTimeout(() => {
        console.log('\n🎯 PROCHAINES ÉTAPES:');
        console.log('====================');
        console.log('1. Si le serveur est local: Redémarrez-le pour appliquer les changements');
        console.log('2. Si c\'est O2Switch: Uploadez le fichier modifié sur le serveur');
        console.log('3. Testez avec des usernames "from" ET "to" qui existent tous les deux');
        console.log('');
        console.log('🔧 POUR TESTER LOCALEMENT:');
        console.log('• Utilisez node pour lancer votre serveur local');
        console.log('• Testez d\'abord l\'API localement avant de l\'uploader');
      }, 1000);
    });
  });

  req.on('error', (e) => console.log(`❌ Erreur: ${e.message}`));
  req.write(data);
  req.end();
}

testCorrectedFunction();