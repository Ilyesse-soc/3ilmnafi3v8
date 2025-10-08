const https = require('https');

console.log('🧪 TEST FOLLOW/UNFOLLOW CLEAN API\n');

// Configuration
const config = {
  hostname: '3ilmnafi3.digilocx.fr',
  port: 443,
  headers: {
    'Content-Type': 'application/json',
    'User-Agent': 'test-script'
  }
};

function makeRequest(options, postData = null) {
  return new Promise((resolve) => {
    const req = https.request(options, (res) => {
      let data = '';
      res.on('data', chunk => data += chunk);
      res.on('end', () => {
        resolve({
          status: res.statusCode,
          data: data
        });
      });
    });

    req.on('error', (e) => {
      resolve({
        status: 'ERROR',
        data: e.message
      });
    });

    if (postData) {
      req.write(JSON.stringify(postData));
    }
    req.end();
  });
}

async function testAPI() {
  console.log('1️⃣ Test de l\'API de base...');
  
  // Test route de test
  const testResult = await makeRequest({
    ...config,
    path: '/api/test',
    method: 'GET'
  });
  
  console.log('Status:', testResult.status);
  console.log('Response:', testResult.data);
  console.log('\n');
  
  if (testResult.status !== 200) {
    console.log('❌ API de base non accessible');
    return;
  }
  
  console.log('2️⃣ Test Follow salafi83...');
  
  const followResult = await makeRequest({
    ...config,
    path: '/api/follow',
    method: 'POST'
  }, {
    from: 'nawal',
    to_username: 'salafi83'
  });
  
  console.log('Status:', followResult.status);
  console.log('Response:', followResult.data);
  console.log('\n');
  
  // Attendre un peu
  await new Promise(resolve => setTimeout(resolve, 2000));
  
  console.log('3️⃣ Test Unfollow salafi83...');
  
  const unfollowResult = await makeRequest({
    ...config,
    path: '/api/unfollow', 
    method: 'POST'
  }, {
    from: 'nawal',
    to_username: 'salafi83'
  });
  
  console.log('Status:', unfollowResult.status);
  console.log('Response:', unfollowResult.data);
  console.log('\n');
  
  console.log('🎯 Test terminé !');
}

testAPI();