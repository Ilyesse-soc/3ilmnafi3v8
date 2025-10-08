// Test final avec un username que vous connaissez
const https = require('https');

console.log('🎯 TEST FINAL - UTILISEZ UN VRAI USERNAME');
console.log('=========================================\n');

// 🚨 REMPLACEZ ces valeurs par de vrais usernames de votre app !
const fromUser = "VOTRE_USERNAME_ICI";     // 👈 Remplacez par votre username
const toUser = "USERNAME_AMI_ICI";         // 👈 Remplacez par un username d'ami

console.log('⚠️  INSTRUCTIONS:');
console.log('1. Ouvrez ce fichier');
console.log('2. Remplacez "VOTRE_USERNAME_ICI" par votre vrai username');
console.log('3. Remplacez "USERNAME_AMI_ICI" par un username d\'ami réel');
console.log('4. Relancez: node test_final_real_users.js\n');

console.log(`👥 Test configuré: "${fromUser}" → "${toUser}"`);

if (fromUser === "VOTRE_USERNAME_ICI" || toUser === "USERNAME_AMI_ICI") {
  console.log('\n❌ VEUILLEZ D\'ABORD MODIFIER LES USERNAMES DANS CE FICHIER !');
  console.log('📝 Éditez test_final_real_users.js avec de vrais usernames');
  return;
}

async function testWithYourUsers() {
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

  console.log('\n📡 Test avec VOS utilisateurs...');

  const req = https.request(options, (res) => {
    let body = '';
    res.on('data', chunk => body += chunk);
    res.on('end', () => {
      console.log(`📥 Status: ${res.statusCode}`);
      
      try {
        const json = JSON.parse(body);
        console.log(`📋 Response:`, JSON.stringify(json, null, 2));
        
        if (json.success) {
          console.log('\n🎉 PARFAIT ! LE FOLLOW FONCTIONNE AVEC VOS UTILISATEURS !');
          console.log('✅ Votre app Flutter devrait maintenant marcher parfaitement');
          console.log('📱 Testez le bouton "Ajouter ami" dans votre app');
        } else {
          console.log(`\n⚠️ ${json.message}`);
          console.log('💡 Vérifiez que les usernames existent vraiment dans votre base');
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

testWithYourUsers();