// Test pour vérifier la sécurité des vidéos par utilisateur

const axios = require('axios');
const FormData = require('form-data');
const fs = require('fs');

const BASE_URL = 'http://localhost:3000/api/student-videos';

async function testUserVideoSecurity() {
  console.log('🧪 Test de sécurité des vidéos utilisateur');
  
  // Simuler deux utilisateurs différents
  const user1 = 'talib@3ilm';
  const user2 = 'autre@utilisateur.com';
  
  try {
    // 1. Simuler l'upload d'une vidéo par l'utilisateur 1
    console.log('\n1. Upload vidéo par utilisateur 1...');
    const form1 = new FormData();
    form1.append('title', 'Vidéo de User1');
    form1.append('bio', 'Bio de la vidéo user1');
    form1.append('name', 'User1');
    form1.append('userId', user1);
    // Note: Dans un vrai test, on ajouterait un fichier vidéo
    
    // 2. Tester la récupération des vidéos filtrées par utilisateur
    console.log('\n2. Test récupération vidéos filtrées...');
    
    // Récupérer les vidéos de l'utilisateur 1
    const response1 = await axios.get(`${BASE_URL}?userId=${user1}`);
    console.log(`✅ Vidéos de ${user1}: ${response1.data.length} vidéo(s)`);
    
    // Récupérer les vidéos de l'utilisateur 2 (devrait être vide)
    const response2 = await axios.get(`${BASE_URL}?userId=${user2}`);
    console.log(`✅ Vidéos de ${user2}: ${response2.data.length} vidéo(s)`);
    
    // 3. Tenter de supprimer une vidéo d'un autre utilisateur
    if (response1.data.length > 0) {
      const videoId = response1.data[0].id;
      console.log('\n3. Test suppression sécurisée...');
      
      try {
        // Tenter de supprimer avec le mauvais utilisateur
        await axios.delete(`${BASE_URL}/${videoId}?userId=${user2}`);
        console.log('❌ ERREUR: La suppression aurait dû échouer!');
      } catch (error) {
        if (error.response?.status === 403) {
          console.log('✅ Sécurité OK: Suppression refusée pour utilisateur non propriétaire');
        } else {
          console.log(`⚠️  Erreur inattendue: ${error.message}`);
        }
      }
      
      // Supprimer avec le bon utilisateur
      try {
        await axios.delete(`${BASE_URL}/${videoId}?userId=${user1}`);
        console.log('✅ Suppression réussie pour le propriétaire');
      } catch (error) {
        console.log(`❌ Erreur suppression: ${error.message}`);
      }
    }
    
    console.log('\n🎉 Tests de sécurité terminés!');
    
  } catch (error) {
    console.error('❌ Erreur lors des tests:', error.message);
  }
}

// Lancer les tests seulement si le serveur est démarré
testUserVideoSecurity();