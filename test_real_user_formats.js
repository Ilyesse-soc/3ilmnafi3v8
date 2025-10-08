// Test avec les vrais formats d'utilisateurs de votre base
const https = require('https');

console.log('🔧 DIAGNOSTIC - Test avec vrais formats utilisateurs');
console.log('===================================================\n');

console.log('🔍 D\'après votre base, les formats sont:');
console.log('• Mohammed (format: "Mohammed;Mohammed;3")');
console.log('• adminTest (format: "/adminTest;adminTest;0;admin")');
console.log('• 3imnafi3 (format: "3imnafi3;M19962006m!;3")');
console.log('• salafi83 (format: "salafi83;M19962006m;3")');
console.log('');

const testCases = [
  {from: 'Mohammed', to: 'salafi83', desc: 'Mohammed → salafi83'},
  {from: 'adminTest', to: 'salafi83', desc: 'adminTest → salafi83'}, 
  {from: '3imnafi3', to: 'salafi83', desc: '3imnafi3 → salafi83'},
  {from: 'salafi83', to: 'Mohammed', desc: 'salafi83 → Mohammed'}
];

async function testRealFormats() {
  for (let i = 0; i < testCases.length; i++) {
    const test = testCases[i];
    console.log(`${i+1}️⃣ Test: ${test.desc}`);
    
    const data = JSON.stringify({
      'from': test.from,
      'to_username': test.to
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
            console.log(`   📋 Message: "${json.message}"`);
            
            if (json.success) {
              console.log('   🎉 SUCCÈS !');
            } else if (json.message.includes('Votre compte n\'est pas trouvé')) {
              console.log('   ⚠️  Utilisateur FROM introuvable');
            } else if (json.message.includes('introuvable')) {
              console.log('   ⚠️  Utilisateur TO introuvable');
            } else {
              console.log(`   ℹ️  Autre: ${json.message}`);
            }
          } catch (e) {
            console.log(`   📄 Raw: ${body}`);
          }
          
          setTimeout(resolve, 1500);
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
  
  console.log('\n🎯 ANALYSE:');
  console.log('===========');
  console.log('Si tous montrent "Votre compte n\'est pas trouvé":');
  console.log('👉 Le problème est que nous testons avec des noms simples');
  console.log('👉 mais la base stocke le format complet avec ";"');
  console.log('');
  console.log('Si certains marchent:');
  console.log('👉 La fonction extractUsername fonctionne !');
  console.log('👉 Il faut utiliser les bons noms dans votre app');
  
  console.log('\n💡 SOLUTION POUR VOTRE APP FLUTTER:');
  console.log('===================================');
  console.log('Dans votre app, utilisez les noms exacts:');
  console.log('• Pour tester: utilisez "Mohammed" ou "3imnafi3"');
  console.log('• Pas "adminTest" car il a le format "/adminTest;..."');
  console.log('• Utilisez SharedPreferences pour récupérer le vrai username');
}

testRealFormats();