// Test simple des bonnes URLs
const https = require('https');

console.log('Test des bonnes URLs follow/unfollow...\n');

function quickTest(path) {
  const options = {
    hostname: '3ilmnafi3.digilocx.fr',
    port: 443,
    path: path,
    method: 'GET',
    timeout: 10000
  };

  console.log(`Test: ${path}`);
  
  const req = https.request(options, (res) => {
    console.log(`  Status: ${res.statusCode}`);
    if (res.statusCode === 404) {
      console.log(`  ❌ Route introuvable`);
    } else if (res.statusCode === 405) {
      console.log(`  ✅ Route existe (method not allowed normal pour GET)`);
    } else {
      console.log(`  ✅ Route accessible`);
    }
  });

  req.on('error', (e) => {
    console.log(`  ❌ Erreur: ${e.message}`);
  });

  req.on('timeout', () => {
    console.log(`  ❌ Timeout`);
    req.destroy();
  });

  req.end();
}

// Tester les bonnes URLs
quickTest('/api/follow');
setTimeout(() => quickTest('/api/unfollow'), 1000);
setTimeout(() => quickTest('/api/notify/follow'), 2000);

setTimeout(() => {
  console.log('\n💡 URLs CORRECTES à utiliser:');
  console.log('POST /api/follow');
  console.log('POST /api/unfollow'); 
  console.log('POST /api/notify/follow');
  console.log('\n❌ URLs INCORRECTES:');
  console.log('/api/followRoute');
  console.log('/api/followRoutee');
}, 3000);