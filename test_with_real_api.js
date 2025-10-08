// Test de la version qui utilise directement l'API users
const https = require('https');

console.log('🚀 TEST AVEC API USERS DIRECTE');
console.log('==============================\n');

console.log('✅ NOUVELLE MÉTHODE:');
console.log('• followRoute.js interroge maintenant directement /api/users');
console.log('• Plus besoin de dataManager.js pour les utilisateurs');
console.log('• Utilise les VRAIS utilisateurs de votre base !');
console.log('');

async function testWithRealAPI() {
  console.log('🧪 Test: 3imnafi3 → salafi83 (avec vraie API)');
  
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
          console.log('\n🎉 PARFAIT ! ÇA MARCHE AVEC LA VRAIE API !');
          console.log('✅ Les deux utilisateurs ont été trouvés');
          console.log('✅ Follow réussi');
          console.log('📱 Votre app Flutter va maintenant fonctionner !');
        } else if (json.message.includes('Votre compte n\'est pas trouvé')) {
          console.log('\n⚠️  Utilisateur FROM pas trouvé');
          console.log('🔍 Vérifiez que "3imnafi3" existe exactement dans votre base');
        } else if (json.message.includes('introuvable')) {
          console.log('\n✅ Utilisateur FROM trouvé !');
          console.log('⚠️  Mais utilisateur TO "salafi83" pas trouvé');
          console.log('🔍 Vérifiez que "salafi83" existe exactement dans votre base');
        } else {
          console.log(`\nℹ️  Message: ${json.message}`);
        }
        
      } catch (e) {
        console.log(`📄 Raw: ${body}`);
        console.log('\n⚠️  Le serveur utilise encore l\'ancienne version');
        console.log('👉 Uploadez followRoute.js corrigé sur O2Switch');
      }
      
      console.log('\n🎯 AVANTAGE DE CETTE MÉTHODE:');
      console.log('=============================');
      console.log('✅ Utilise directement votre vraie base de données');
      console.log('✅ Pas besoin de maintenir une liste séparée');
      console.log('✅ Toujours synchronisé avec vos vrais utilisateurs');
      console.log('✅ Plus de problème de "compte pas trouvé" !');
      
      console.log('\n📁 FICHIER À UPLOADER:');
      console.log('======================');
      console.log('• routes/followRoute.js (version corrigée avec API directe)');
      console.log('• Plus besoin de modifier dataManager.js !');
    });
  });

  req.on('error', (e) => console.log(`❌ Erreur: ${e.message}`));
  req.write(data);
  req.end();
}

testWithRealAPI();