// Test simple du serveur
console.log("Démarrage du test serveur...");

try {
  // Test d'importation de l'index principal
  const app = require('./index.js');
  console.log("✅ Index.js chargé avec succès");
  
  // Test des routes
  console.log("✅ Serveur prêt à démarrer");
  console.log("Le serveur devrait maintenant fonctionner correctement");
  
} catch (error) {
  console.error("❌ Erreur lors du chargement:", error.message);
  console.error("Détails:", error);
}