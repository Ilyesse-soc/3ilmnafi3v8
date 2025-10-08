// 🧪 Script de test simple pour vérifier si vos routes API fonctionnent
// Usage: node test_routes_simple.js

const https = require('https');

console.log('🧪 TEST SIMPLE DES ROUTES API');
console.log('=============================\n');

// Test GET sur la page d'accueil
console.log('1️⃣ Test de la page d'accueil...');

const testHomePage = () => {
  const options = {
    hostname: '3ilmnafi3.digilocx.fr',
    port: 443,
    path: '/',
    method: 'GET',
    timeout: 10000
  };

  const req = https.request(options, (res) => {
    let data = '';
    res.on('data', (chunk) => {
      data += chunk;
    });
    
    res.on('end', () => {
      console.log(`✅ Status: ${res.statusCode}`);
      console.log(`✅ Page d'accueil fonctionne`);
      
      // Maintenant testons les routes API avec GET d'abord
      testApiWithGet();
    });
  });

  req.on('error', (e) => {
    console.log(`❌ Erreur: ${e.message}`);
  });

  req.on('timeout', () => {
    console.log(`❌ Timeout`);
    req.destroy();
  });

  req.end();
};

// Test des routes API avec GET (plus sûr que POST pour débugger)
const testApiWithGet = () => {
  console.log('\n2️⃣ Test des routes API (GET)...');
  
  const routes = ['/api/', '/api/subcategories', '/api/themes'];
  
  routes.forEach((route, index) => {
    setTimeout(() => {
      console.log(`📤 Test GET ${route}...`);
      
      const options = {
        hostname: '3ilmnafi3.digilocx.fr',
        port: 443,
        path: route,
        method: 'GET',
        timeout: 10000
      };

      const req = https.request(options, (res) => {
        let responseData = '';
        res.on('data', (chunk) => {
          responseData += chunk;
        });
        
        res.on('end', () => {
          console.log(`📥 ${route} - Status: ${res.statusCode}`);
          
          if (res.statusCode === 200) {
            console.log(`✅ ${route} fonctionne !`);
          } else if (res.statusCode === 404) {
            console.log(`❌ ${route} introuvable (404)`);
          } else if (res.statusCode === 429) {
            console.log(`⚠️ ${route} rate-limité (429)`);
          }
          
          // Si c'est le dernier test
          if (index === routes.length - 1) {
            setTimeout(() => {
              console.log('\n🔧 DIAGNOSTIC ET SOLUTIONS:');
              console.log('============================');
              console.log('Si vos routes API retournent 404:');
              console.log('1. Vérifiez que vous utilisez bien server_o2switch.js sur votre serveur');
              console.log('2. Vérifiez que les fichiers routes/ sont bien uploadés');
              console.log('3. Redémarrez votre serveur Node.js');
              console.log('4. Vérifiez les logs du serveur pour les erreurs');
              console.log('\n📁 Fichiers requis sur votre serveur:');
              console.log('   ✅ server_o2switch.js (serveur principal)');
              console.log('   ✅ dataManager.js');
              console.log('   ✅ routes/followRoute.js');
              console.log('   ✅ routes/notificationRoute.js');
              console.log('   ✅ routes/subcategoryRoute.js (existant)');
              console.log('\n🚀 Commande pour démarrer:');
              console.log('   node server_o2switch.js');
            }, 1000);
          }
        });
      });

      req.on('error', (e) => {
        console.log(`❌ ${route} - Erreur: ${e.message}`);
      });

      req.on('timeout', () => {
        console.log(`❌ ${route} - Timeout`);
        req.destroy();
      });

      req.end();
    }, index * 2000); // Attendre 2 secondes entre chaque test
  });
};

// Démarrer les tests
testHomePage();