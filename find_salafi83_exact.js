// Recherche précise de salafi83 dans TOUTE la liste
const https = require('https');

console.log('🔍 RECHERCHE EXHAUSTIVE DE SALAFI83');
console.log('===================================\n');

async function findSalafi83Exactly() {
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
        console.log(`📊 Total utilisateurs: ${users.length}\n`);
        
        console.log('🔍 RECHERCHE POUR "salafi83":');
        console.log('=============================');
        
        let found = [];
        let foundIndex = -1;
        
        users.forEach((user, index) => {
          const username = user.username || '';
          
          // Recherche avec "salafi83"
          if (username.toLowerCase().includes('salafi83')) {
            found.push({
              index: index,
              id: user.id,
              username: username,
              email: user.email || 'N/A'
            });
            if (foundIndex === -1) foundIndex = index;
          }
        });
        
        if (found.length > 0) {
          console.log(`✅ TROUVÉ ${found.length} utilisateur(s) avec "salafi83":\n`);
          
          found.forEach((user, i) => {
            console.log(`${i + 1}. Position ${user.index} dans la liste:`);
            console.log(`   ID: ${user.id}`);
            console.log(`   Username complet: "${user.username}"`);
            console.log(`   Email: ${user.email}`);
            
            // Analyser le format
            let extracted = user.username;
            if (user.username.includes(';')) {
              extracted = user.username.split(';')[0];
            }
            console.log(`   Username extrait: "${extracted}"`);
            console.log(`   Match exact "salafi83"? ${extracted.toLowerCase() === 'salafi83' ? '✅ OUI' : '❌ NON'}`);
            console.log('   ---');
          });
          
          console.log('\n🧪 SIMULATION DE LA FONCTION extractUsername:');
          console.log('==============================================');
          
          const testUser = found[0]; // Premier utilisateur trouvé
          const fullUsername = testUser.username;
          
          console.log(`Username complet: "${fullUsername}"`);
          
          // Simulation de extractUsername CORRIGÉE
          let result = fullUsername;
          
          // Cas 1: Format "/username;password;level"
          if (fullUsername.startsWith('/') && fullUsername.includes(';')) {
            const parts = fullUsername.split('/')[1]?.split(';');
            result = parts ? parts[0] : fullUsername;
            console.log(`Cas 1 (/...): "${result}"`);
          }
          // Cas 2: Format "username;password;level"  
          else if (fullUsername.includes(';')) {
            const parts = fullUsername.split(';');
            result = parts[0];
            console.log(`Cas 2 (sans /): "${result}"`);
          }
          // Cas 3: Username simple
          else {
            console.log(`Cas 3 (simple): "${result}"`);
          }
          
          console.log(`✅ Résultat final: "${result}"`);
          console.log(`Match avec recherche "salafi83"? ${result.toLowerCase() === 'salafi83' ? '✅ OUI' : '❌ NON'}`);
          
        } else {
          console.log('❌ AUCUN utilisateur trouvé avec "salafi83"');
          console.log('\n📋 Premiers 10 utilisateurs pour référence:');
          users.slice(0, 10).forEach((user, i) => {
            console.log(`${i + 1}. "${user.username}"`);
          });
        }
        
        console.log('\n🎯 DIAGNOSTIC:');
        console.log('==============');
        if (found.length > 0) {
          console.log('✅ Utilisateur existe dans la base');
          console.log('✅ La correction devrait fonctionner');
          console.log('👉 Problème: Le serveur utilise encore l\'ancien code');
          console.log('👉 Solution: Uploader followRoute.js corrigé sur O2Switch');
        } else {
          console.log('❌ Utilisateur pas trouvé dans la base actuelle');
          console.log('👉 Vérifiez l\'orthographe: "salafi83"');
        }
        
      } catch (e) {
        console.log(`❌ Erreur parsing: ${e.message}`);
      }
    });
  });

  req.on('error', (e) => console.log(`❌ Erreur: ${e.message}`));
  req.end();
}

findSalafi83Exactly();