// Diagnostic de l'erreur "service temporairement indisponible"
const https = require('https');

console.log('🔍 DIAGNOSTIC: Service temporairement indisponible');
console.log('=================================================\n');

console.log('🔧 Ce problème peut être causé par:');
console.log('1. TigerProtect (sécurité O2Switch) qui bloque les requêtes');
console.log('2. Trop de requêtes simultanées');
console.log('3. Problème temporaire du serveur\n');

async function testServerStatus() {
  console.log('1️⃣ Test de base du serveur...');
  
  const options = {
    hostname: '3ilmnafi3.digilocx.fr',
    port: 443,
    path: '/api/users',
    method: 'GET',
    headers: {
      'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
      'Accept': 'application/json'
    },
    timeout: 30000
  };

  return new Promise((resolve) => {
    const req = https.request(options, (res) => {
      let data = '';
      res.on('data', chunk => data += chunk);
      res.on('end', () => {
        console.log(`📥 Status: ${res.statusCode}`);
        
        if (res.statusCode === 503) {
          console.log('❌ 503 Service Unavailable - Service temporairement indisponible');
          console.log('🛡️ TigerProtect a probablement bloqué les requêtes');
        } else if (res.statusCode === 429) {
          console.log('❌ 429 Too Many Requests - Trop de requêtes');
          console.log('🛡️ Rate limiting activé');
        } else if (res.statusCode === 200) {
          console.log('✅ Serveur accessible');
        } else {
          console.log(`⚠️ Code inattendu: ${res.statusCode}`);
        }
        
        console.log(`📄 Response preview: ${data.substring(0, 100)}...`);
        resolve(res.statusCode);
      });
    });

    req.on('error', (e) => {
      console.log(`❌ Erreur réseau: ${e.message}`);
      resolve(0);
    });

    req.on('timeout', () => {
      console.log('❌ Timeout - Serveur ne répond pas');
      req.destroy();
      resolve(0);
    });

    req.end();
  });
}

async function testFollowAPI() {
  console.log('\n2️⃣ Test spécifique API Follow...');
  
  await new Promise(resolve => setTimeout(resolve, 3000)); // Attendre 3s
  
  const data = JSON.stringify({
    'from': 'test',
    'to_username': 'test2'
  });

  const options = {
    hostname: '3ilmnafi3.digilocx.fr',
    port: 443,
    path: '/api/follow',
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'User-Agent': '3ilm-nafi3-app/1.0',
      'Accept': 'application/json',
      'Content-Length': Buffer.byteLength(data)
    },
    timeout: 30000
  };

  return new Promise((resolve) => {
    const req = https.request(options, (res) => {
      let body = '';
      res.on('data', chunk => body += chunk);
      res.on('end', () => {
        console.log(`📥 Follow API Status: ${res.statusCode}`);
        
        if (res.statusCode === 503) {
          console.log('❌ Follow API aussi bloquée par TigerProtect');
        } else if (res.statusCode === 404) {
          console.log('✅ Follow API accessible (utilisateurs inexistants mais API répond)');
        } else {
          console.log(`📋 Response: ${body.substring(0, 200)}`);
        }
        resolve(res.statusCode);
      });
    });

    req.on('error', (e) => {
      console.log(`❌ Erreur Follow API: ${e.message}`);
      resolve(0);
    });

    req.on('timeout', () => {
      console.log('❌ Timeout Follow API');
      req.destroy();
      resolve(0);
    });

    req.write(data);
    req.end();
  });
}

async function runDiagnostic() {
  const serverStatus = await testServerStatus();
  const followStatus = await testFollowAPI();
  
  console.log('\n🎯 DIAGNOSTIC RÉSULTAT:');
  console.log('=======================');
  
  if (serverStatus === 503 || followStatus === 503) {
    console.log('🛡️ PROBLÈME: TigerProtect bloque les requêtes');
    console.log('');
    console.log('🔧 SOLUTIONS:');
    console.log('1. Attendre 10-15 minutes avant de réessayer');
    console.log('2. Réduire la fréquence des requêtes');
    console.log('3. Ajouter des délais entre les requêtes');
    console.log('4. Utiliser un User-Agent différent');
    console.log('');
    console.log('📱 DANS VOTRE APP FLUTTER:');
    console.log('- Ajouter un délai de 2-3 secondes entre les tentatives');
    console.log('- Afficher un message "Réessayez dans quelques minutes"');
    console.log('- Implémenter un retry automatique après 30s');
  } else if (serverStatus === 200) {
    console.log('✅ Serveur fonctionne normalement');
    console.log('💡 Le problème peut être temporaire ou spécifique à certaines requêtes');
  } else {
    console.log('⚠️ Problème serveur inattendu');
    console.log('💡 Contactez votre hébergeur O2Switch si le problème persiste');
  }
}

runDiagnostic();