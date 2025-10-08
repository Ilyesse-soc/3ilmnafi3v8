// Test de vérification après upload
const https = require('https');

console.log('✅ TEST DE VÉRIFICATION APRÈS UPLOAD');
console.log('===================================\n');

console.log('📋 Ce test vérifie que la correction est appliquée sur le serveur');
console.log('🎯 Attendu: salafi83 devrait être trouvé maintenant\n');

async function verifyUpload() {
  console.log('🧪 Test simple: adminTest → salafi83');
  
  const data = JSON.stringify({
    'from': 'adminTest',  // Format simple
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
        
        if (json.message && json.message.includes('introuvable')) {
          console.log('\n❌ CORRECTION PAS ENCORE APPLIQUÉE');
          console.log('👉 Le serveur utilise encore l\'ancien code');
          console.log('👉 Vérifiez que le fichier followRoute.js a bien été uploadé');
          console.log('👉 Attendez quelques minutes que le serveur redémarre');
        } else if (json.success || !json.message.includes('introuvable')) {
          console.log('\n✅ CORRECTION APPLIQUÉE !');
          console.log('🎉 Les utilisateurs sont maintenant trouvés !');
          console.log('📱 Votre app Flutter devrait maintenant fonctionner !');
        }
        
      } catch (e) {
        console.log(`📄 Raw: ${body}`);
      }
    });
  });

  req.on('error', (e) => console.log(`❌ Erreur: ${e.message}`));
  req.write(data);
  req.end();
}

verifyUpload();

console.log('💡 LANCEZ CE TEST APRÈS AVOIR UPLOADÉ LE FICHIER CORRIGÉ !');