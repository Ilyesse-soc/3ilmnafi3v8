// 🔧 Script de diagnostic pour identifier le problème "Cannot POST"
// Usage: node debug_api_issue.js

const http = require('http');
const https = require('https');

console.log('🔍 DIAGNOSTIC API - Recherche du problème "Cannot POST"\n');

// Configuration du serveur à tester
const SERVER_HOST = '3ilmnafi3.digilocx.fr';
const SERVER_PORT = 443; // Ou 80 selon votre config

// Test 1: Vérifier si le serveur répond
console.log('1️⃣ Test de connectivité serveur...');

const testConnectivity = () => {
  const options = {
    hostname: SERVER_HOST,
    port: SERVER_PORT,
    path: '/',
    method: 'GET',
    timeout: 5000
  };

  const req = (SERVER_PORT === 443 ? https : http).request(options, (res) => {
    console.log(`✅ Serveur accessible - Status: ${res.statusCode}`);
    console.log(`📡 Headers:`, res.headers);
    
    // Test 2: Vérifier les routes API
    testApiRoutes();
  });

  req.on('error', (e) => {
    console.log(`❌ Serveur inaccessible: ${e.message}`);
    console.log('💡 Solutions possibles:');
    console.log('   - Vérifier que le serveur est démarré');
    console.log('   - Vérifier le domaine et le port');
    console.log('   - Vérifier les règles firewall');
  });

  req.on('timeout', () => {
    console.log(`❌ Timeout de connexion`);
    req.destroy();
  });

  req.end();
};

// Test 2: Vérifier les routes API spécifiques
const testApiRoutes = () => {
  console.log('\n2️⃣ Test des routes API...');
  
  // Test route /api/follow avec POST
  const testData = JSON.stringify({
    from: "test-user-123",
    to_username: "target-user"
  });

  const options = {
    hostname: SERVER_HOST,
    port: SERVER_PORT,
    path: '/api/follow',
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Content-Length': Buffer.byteLength(testData)
    },
    timeout: 10000
  };

  console.log(`📤 Test POST ${SERVER_HOST}:${SERVER_PORT}/api/follow`);
  
  const req = (SERVER_PORT === 443 ? https : http).request(options, (res) => {
    console.log(`📥 Status: ${res.statusCode}`);
    console.log(`📥 Headers:`, res.headers);
    
    let responseData = '';
    res.on('data', (chunk) => {
      responseData += chunk;
    });
    
    res.on('end', () => {
      console.log(`📥 Response: ${responseData}`);
      
      if (res.statusCode === 404) {
        console.log('❌ Route /api/follow INTROUVABLE !');
        console.log('💡 Solutions:');
        console.log('   - Vérifier que followRoute.js est bien importé dans server_o2switch.js');
        console.log('   - Vérifier que vous utilisez server_o2switch.js et pas un autre serveur');
        console.log('   - Redémarrer le serveur avec: node server_o2switch.js');
      } else if (res.statusCode >= 200 && res.statusCode < 300) {
        console.log('✅ Route /api/follow fonctionne !');
      } else if (res.statusCode >= 500) {
        console.log('❌ Erreur serveur interne');
        console.log('💡 Vérifier les logs du serveur');
      }
      
      // Test 3: Vérifier les autres routes
      testOtherRoutes();
    });
  });

  req.on('error', (e) => {
    console.log(`❌ Erreur lors de la requête: ${e.message}`);
    if (e.message.includes('ENOTFOUND')) {
      console.log('💡 Le domaine n\'existe pas ou n\'est pas accessible');
    } else if (e.message.includes('ECONNREFUSED')) {
      console.log('💡 Le serveur refuse la connexion - vérifiez qu\'il est démarré');
    }
  });

  req.on('timeout', () => {
    console.log(`❌ Timeout sur /api/follow`);
    req.destroy();
  });

  req.write(testData);
  req.end();
};

// Test 3: Vérifier les autres routes importantes
const testOtherRoutes = () => {
  console.log('\n3️⃣ Test des autres routes...');
  
  const routesToTest = ['/api/unfollow', '/api/notify/follow'];
  
  routesToTest.forEach((route, index) => {
    setTimeout(() => {
      const options = {
        hostname: SERVER_HOST,
        port: SERVER_PORT,
        path: route,
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'Content-Length': Buffer.byteLength('{}')
        },
        timeout: 5000
      };

      console.log(`📤 Test POST ${route}...`);
      
      const req = (SERVER_PORT === 443 ? https : http).request(options, (res) => {
        console.log(`📥 ${route} - Status: ${res.statusCode}`);
        
        if (index === routesToTest.length - 1) {
          // Dernier test, afficher les conclusions
          setTimeout(() => {
            console.log('\n🎯 CONCLUSIONS ET SOLUTIONS:');
            console.log('=====================================');
            console.log('Si vous voyez "Cannot POST" dans votre app Flutter:');
            console.log('1. Vérifiez que votre serveur utilise bien server_o2switch.js');
            console.log('2. Redémarrez le serveur: node server_o2switch.js');
            console.log('3. Vérifiez que les fichiers suivants existent:');
            console.log('   - routes/followRoute.js');
            console.log('   - dataManager.js');
            console.log('   - routes/notificationRoute.js');
            console.log('4. Vérifiez que votre app Flutter utilise la bonne URL');
            console.log('\n🧪 Pour tester manuellement:');
            console.log(`curl -X POST https://${SERVER_HOST}/api/follow \\`);
            console.log('     -H "Content-Type: application/json" \\');
            console.log('     -d \'{"from":"test","to_username":"target"}\'');
          }, 1000);
        }
      });

      req.on('error', (e) => {
        console.log(`❌ ${route} - Erreur: ${e.message}`);
      });

      req.on('timeout', () => {
        console.log(`❌ ${route} - Timeout`);
        req.destroy();
      });

      req.write('{}');
      req.end();
    }, index * 1000);
  });
};

// Démarrer les tests
testConnectivity();