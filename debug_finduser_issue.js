// Debug spécifique: analyse du format des utilisateurs pour find
const https = require('https');

console.log('🔍 DEBUG: ANALYSE DU FORMAT UTILISATEURS POUR findUserByUsername');
console.log('==============================================================\n');

async function debugUserFormat() {
  console.log('📡 Récupération des utilisateurs...');
  
  const options = {
    hostname: '3ilmnafi3.digilocx.fr',
    port: 443,
    path: '/api/users',
    method: 'GET'
  };

  const req = https.request(options, (res) => {
    let data = '';
    res.on('data', chunk => data += chunk);
    res.on('end', () => {
      try {
        const users = JSON.parse(data);
        console.log(`📊 Total: ${users.length} utilisateurs\n`);
        
        console.log('🔍 ANALYSE DES FORMATS USERNAME:');
        console.log('=================================');
        
        // Chercher quelques exemples de formats
        const samples = users.slice(0, 10);
        samples.forEach((user, i) => {
          const username = user.username || '';
          console.log(`${i+1}. ID: ${user.id}`);
          console.log(`   Username brut: "${username}"`);
          console.log(`   Longueur: ${username.length} caractères`);
          
          // Test de la fonction extractUsername (simulée)
          let extracted = username;
          if (username.includes('/') && username.includes(';')) {
            const parts = username.split('/')[1]?.split(';');
            extracted = parts ? parts[0] : username;
          }
          console.log(`   Username extrait: "${extracted}"`);
          console.log('   ---');
        });
        
        console.log('\n🔍 RECHERCHE SPÉCIFIQUE POUR "salafi83":');
        console.log('=========================================');
        
        let foundExact = null;
        let foundSimilar = [];
        
        users.forEach(user => {
          const username = user.username || '';
          
          // Test exact
          if (username === 'salafi83') {
            foundExact = user;
          }
          
          // Test avec extraction
          let extracted = username;
          if (username.includes('/') && username.includes(';')) {
            const parts = username.split('/')[1]?.split(';');
            extracted = parts ? parts[0] : username;
          } else if (username.includes(';')) {
            extracted = username.split(';')[0];
          }
          
          if (extracted.toLowerCase().includes('salafi83')) {
            foundSimilar.push({
              id: user.id,
              username: username,
              extracted: extracted,
              email: user.email
            });
          }
        });
        
        if (foundExact) {
          console.log('✅ TROUVÉ EXACT:', foundExact);
        } else {
          console.log('❌ Pas de match exact pour "salafi83"');
        }
        
        if (foundSimilar.length > 0) {
          console.log(`\n📋 ${foundSimilar.length} utilisateur(s) similaire(s):`);
          foundSimilar.forEach((user, i) => {
            console.log(`${i+1}. "${user.username}" → extrait: "${user.extracted}"`);
          });
        }
        
        console.log('\n🎯 PROBLÈME IDENTIFIÉ:');
        console.log('======================');
        console.log('Le problème vient probablement du format des usernames:');
        console.log('• Username complet: "salafi83;M19962006m;3"');
        console.log('• Recherche: "salafi83"');
        console.log('• La fonction extractUsername doit être ajustée');
        
        console.log('\n🔧 SOLUTION:');
        console.log('La fonction findUserByUsername doit mieux gérer:');
        console.log('1. Format "username;password;level"');
        console.log('2. Format "/username;password;level"');
        console.log('3. Recherche exacte vs partielle');
        
      } catch (e) {
        console.log(`❌ Erreur parsing: ${e.message}`);
      }
    });
  });

  req.on('error', (e) => console.log(`❌ Erreur: ${e.message}`));
  req.end();
}

debugUserFormat();