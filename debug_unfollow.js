// 🧪 Test pour déboguer l'unfollow

const https = require('https');

console.log('🔍 DEBUG UNFOLLOW - Vérification des follows existants\n');

// Test 1: Créer un follow
async function createFollow() {
  return new Promise((resolve) => {
    const postData = JSON.stringify({
      from: '3ilmnafi3',
      to_username: 'salafi83'
    });
    
    const options = {
      hostname: '3ilmnafi3.digilocx.fr',
      port: 443,
      path: '/api/follow',
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Content-Length': Buffer.byteLength(postData)
      }
    };
    
    const req = https.request(options, (res) => {
      let data = '';
      res.on('data', chunk => data += chunk);
      res.on('end', () => {
        console.log('🔗 [FOLLOW]', res.statusCode, data);
        resolve();
      });
    });
    
    req.on('error', (e) => {
      console.error('❌ Erreur follow:', e);
      resolve();
    });
    
    req.write(postData);
    req.end();
  });
}

// Test 2: Tenter un unfollow
async function testUnfollow() {
  return new Promise((resolve) => {
    const postData = JSON.stringify({
      from: '3ilmnafi3',
      to_username: 'salafi83'
    });
    
    const options = {
      hostname: '3ilmnafi3.digilocx.fr',
      port: 443,
      path: '/api/unfollow',
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Content-Length': Buffer.byteLength(postData)
      }
    };
    
    const req = https.request(options, (res) => {
      let data = '';
      res.on('data', chunk => data += chunk);
      res.on('end', () => {
        console.log('💔 [UNFOLLOW]', res.statusCode, data);
        resolve();
      });
    });
    
    req.on('error', (e) => {
      console.error('❌ Erreur unfollow:', e);
      resolve();
    });
    
    req.write(postData);
    req.end();
  });
}

async function runTest() {
  console.log('1️⃣ Création du follow...');
  await createFollow();
  
  console.log('\n2️⃣ Test de l\'unfollow...');
  await testUnfollow();
  
  console.log('\n✅ Test terminé');
}

runTest();