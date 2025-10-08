// Vérifier si l'utilisateur "salafi83" existe
const https = require('https');

console.log('🔍 RECHERCHE DE L\'UTILISATEUR: salafi83');
console.log('=====================================\n');

async function checkUser() {
  console.log('📡 Récupération de tous les utilisateurs...');
  
  const options = {
    hostname: '3ilmnafi3.digilocx.fr',
    port: 443,
    path: '/api/users',
    method: 'GET',
    headers: {
      'Content-Type': 'application/json'
    }
  };

  const req = https.request(options, (res) => {
    let data = '';
    res.on('data', chunk => data += chunk);
    res.on('end', () => {
      console.log(`📥 Status: ${res.statusCode}\n`);
      
      if (res.statusCode === 200) {
        try {
          const users = JSON.parse(data);
          console.log(`📊 Total utilisateurs: ${users.length}\n`);
          
          // Chercher "salafi83"
          console.log('🔎 RECHERCHE DE "salafi83":');
          console.log('============================');
          
          let found = false;
          let partialMatches = [];
          
          for (let i = 0; i < users.length; i++) {
            const user = users[i];
            const username = user.username || '';
            
            // Recherche exacte
            if (username.toLowerCase() === 'salafi83') {
              found = true;
              console.log(`✅ TROUVÉ ! Utilisateur exact:`);
              console.log(`   ID: ${user.id}`);
              console.log(`   Username: "${username}"`);
              console.log(`   Email: ${user.email || 'N/A'}`);
              break;
            }
            
            // Recherche partielle (contient "salafi")
            if (username.toLowerCase().includes('salafi')) {
              partialMatches.push({
                id: user.id,
                username: username,
                email: user.email || 'N/A'
              });
            }
          }
          
          if (!found) {
            console.log('❌ Utilisateur "salafi83" NON TROUVÉ');
            
            if (partialMatches.length > 0) {
              console.log(`\n📋 Utilisateurs similaires trouvés (${partialMatches.length}):`);
              partialMatches.forEach((match, index) => {
                console.log(`   ${index + 1}. ID: ${match.id}`);
                console.log(`      Username: "${match.username}"`);
                console.log(`      Email: ${match.email}`);
              });
            } else {
              console.log('\n📋 Aucun utilisateur contenant "salafi" trouvé');
            }
          }
          
          console.log('\n🎯 RÉSULTAT:');
          console.log('=============');
          if (found) {
            console.log('✅ L\'utilisateur "salafi83" EXISTE');
            console.log('✅ Vous pouvez l\'utiliser pour tester le follow');
          } else {
            console.log('❌ L\'utilisateur "salafi83" N\'EXISTE PAS');
            console.log('💡 Utilisez un des utilisateurs existants pour tester');
            
            // Montrer quelques exemples d'utilisateurs
            console.log('\n📝 Exemples d\'utilisateurs disponibles:');
            const examples = users.slice(0, 5);
            examples.forEach((user, i) => {
              const username = user.username || 'N/A';
              console.log(`   ${i + 1}. "${username}"`);
            });
          }
          
        } catch (e) {
          console.log(`❌ Erreur parsing JSON: ${e.message}`);
          console.log(`📄 Raw data: ${data.substring(0, 200)}...`);
        }
      } else {
        console.log(`❌ Erreur HTTP: ${res.statusCode}`);
        console.log(`📄 Response: ${data}`);
      }
    });
  });

  req.on('error', (e) => {
    console.log(`❌ Erreur réseau: ${e.message}`);
  });

  req.end();
}

checkUser();