// 🧪 Script de test pour vérifier que l'API follow/unfollow fonctionne
// Usage: node test_api_follow.js

const https = require('https');

// Configuration de test
const SERVER_URL = '3ilmnafi3.digilocx.fr'; // Remplacez par votre domaine
const TEST_USER_FROM = 'test-user-123';
const TEST_USER_TO = 'target-user-456';

console.log('🧪 TEST API FOLLOW/UNFOLLOW');
console.log('============================');

// Test 1: Follow
function testFollow() {
  return new Promise((resolve, reject) => {
    const data = JSON.stringify({
      from: TEST_USER_FROM,
      to_username: TEST_USER_TO
    });

    const options = {
      hostname: SERVER_URL,
      port: 443,
      path: '/api/follow',
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Content-Length': Buffer.byteLength(data)
      }
    };

    console.log('1️⃣ Test POST /api/follow...');
    
    const req = https.request(options, (res) => {
      let responseData = '';
      
      res.on('data', (chunk) => {
        responseData += chunk;
      });
      
      res.on('end', () => {
        console.log(`   Status: ${res.statusCode}`);
        console.log(`   Response: ${responseData}`);
        
        if (res.statusCode === 200 || res.statusCode === 201) {
          console.log('   ✅ Follow fonctionne !');
          resolve();
        } else {
          console.log('   ❌ Follow échoué');
          reject(new Error(`Status ${res.statusCode}`));
        }
      });
    });

    req.on('error', (e) => {
      console.log(`   ❌ Erreur: ${e.message}`);
      reject(e);
    });

    req.write(data);
    req.end();
  });
}

// Test 2: Unfollow
function testUnfollow() {
  return new Promise((resolve, reject) => {
    const data = JSON.stringify({
      from: TEST_USER_FROM,
      to_username: TEST_USER_TO
    });

    const options = {
      hostname: SERVER_URL,
      port: 443,
      path: '/api/unfollow',
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Content-Length': Buffer.byteLength(data)
      }
    };

    console.log('\n2️⃣ Test POST /api/unfollow...');
    
    const req = https.request(options, (res) => {
      let responseData = '';
      
      res.on('data', (chunk) => {
        responseData += chunk;
      });
      
      res.on('end', () => {
        console.log(`   Status: ${res.statusCode}`);
        console.log(`   Response: ${responseData}`);
        
        if (res.statusCode === 200 || res.statusCode === 204) {
          console.log('   ✅ Unfollow fonctionne !');
          resolve();
        } else {
          console.log('   ❌ Unfollow échoué');
          reject(new Error(`Status ${res.statusCode}`));
        }
      });
    });

    req.on('error', (e) => {
      console.log(`   ❌ Erreur: ${e.message}`);
      reject(e);
    });

    req.write(data);
    req.end();
  });
}

// Exécuter les tests
async function runTests() {
  try {
    await testFollow();
    await testUnfollow();
    console.log('\n🎉 Tous les tests passent ! Votre API fonctionne.');
  } catch (error) {
    console.log('\n❌ Un test a échoué. Vérifiez votre serveur.');
    console.log('💡 Assurez-vous que:');
    console.log('   - Le serveur est bien redémarré avec server_o2switch.js');
    console.log('   - Les fichiers followRoute.js et dataManager.js sont présents');
    console.log('   - Le domaine dans ce script est correct');
  }
}

runTests();