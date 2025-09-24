// debug_login_reconnection.dart
// Script pour diagnostiquer les problèmes de reconnexion

import 'dart:convert';

import 'package:http/http.dart' as http;

void main() async {
  print('🔍 Diagnostic des problèmes de reconnexion\n');
  
  // Test 1: Vérifier l'API utilisateurs
  await testUsersAPI();
  
  // Test 2: Simuler une connexion
  await simulateLogin('testuser', 'testpass');
  
  print('\n✅ Diagnostic terminé');
}

Future<void> testUsersAPI() async {
  print('🌐 Test 1: Vérification de l\'API utilisateurs');
  print('=' * 50);
  
  try {
    final url = Uri.parse('https://3ilmnafi3.digilocx.fr/api/users');
    print('📡 Connexion à: $url');
    
    final response = await http.get(url).timeout(Duration(seconds: 10));
    
    print('📊 Status code: ${response.statusCode}');
    print('📊 Content-Type: ${response.headers['content-type']}');
    print('📊 Content-Length: ${response.headers['content-length']}');
    
    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      
      if (data is List) {
        print('✅ API répond correctement');
        print('👥 Nombre d\'utilisateurs: ${data.length}');
        
        // Analyser la structure des utilisateurs
        if (data.isNotEmpty) {
          final firstUser = data[0];
          print('📋 Structure du premier utilisateur:');
          firstUser.forEach((key, value) {
            final preview = value.toString().length > 50 
                ? '${value.toString().substring(0, 50)}...' 
                : value.toString();
            print('   $key: $preview');
          });
          
          // Vérifier le format username
          final username = firstUser['username'];
          if (username != null) {
            print('🔍 Format username: $username');
            if (username.toString().contains(';')) {
              print('✅ Format username semble correct (contient des points-virgules)');
            } else {
              print('⚠️  Format username inhabituel (pas de points-virgules)');
            }
          }
        }
      } else {
        print('❌ Erreur: La réponse n\'est pas une liste');
        print('📄 Réponse reçue: ${response.body.substring(0, 200)}...');
      }
    } else {
      print('❌ Erreur HTTP: ${response.statusCode}');
      print('📄 Réponse: ${response.body}');
    }
    
  } catch (e) {
    print('❌ Erreur de connexion: $e');
  }
}

Future<void> simulateLogin(String testUsername, String testPassword) async {
  print('\n🔐 Test 2: Simulation de connexion');
  print('=' * 40);
  print('👤 Test avec: $testUsername / $testPassword');
  
  try {
    final url = Uri.parse('https://3ilmnafi3.digilocx.fr/api/users');
    final response = await http.get(url);
    
    if (response.statusCode != 200) {
      print('❌ Impossible de récupérer les utilisateurs');
      return;
    }
    
    var data = jsonDecode(response.body);
    
    if (data is! List) {
      print('❌ Données utilisateur invalides');
      return;
    }
    
    var loggedUser;
    final username = testUsername.trim();
    final password = testPassword.trim();
    
    print('🔍 Recherche utilisateur avec pattern: "/$username;" et ";$password;"');
    
    int checkedUsers = 0;
    for (var element in data) {
      checkedUsers++;
      if (element["username"] != null) {
        final userStr = element["username"].toString();
        
        if (userStr.contains("/$username;") && userStr.contains(";$password;")) {
          loggedUser = element;
          print('✅ Utilisateur trouvé à l\'index $checkedUsers');
          print('📋 ID: ${element["id"]}');
          print('📋 Username complet: $userStr');
          break;
        }
      }
      
      // Afficher les premiers utilisateurs pour debug
      if (checkedUsers <= 5) {
        print('🔍 Utilisateur $checkedUsers: ${element["username"]}');
      }
    }
    
    if (loggedUser != null) {
      print('✅ Connexion réussie !');
      if (loggedUser["username"].toString().contains("admin")) {
        print('👑 Utilisateur admin détecté');
      } else {
        print('👤 Utilisateur standard');
      }
    } else {
      print('❌ Aucun utilisateur trouvé avec ces identifiants');
      print('💡 Vérifiez le format des identifiants dans la base de données');
    }
    
  } catch (e) {
    print('❌ Erreur lors de la simulation: $e');
  }
}

/* 
PROBLÈMES POTENTIELS DE RECONNEXION :

1. 🔍 API/Réseau:
   - Serveur indisponible
   - Timeout de connexion
   - Format de réponse changé

2. 🔑 Authentification:
   - Format username modifié dans la DB
   - Casse (majuscules/minuscules) sensible
   - Espaces dans les identifiants

3. 🧹 Nettoyage session:
   - SharedPreferences non vidées
   - Cache application
   - État widget persistant

4. 📱 Navigation:
   - Routes non enregistrées
   - État navigation corrompu
   - Memory leak

SOLUTIONS À TESTER :
✅ Diagnostic API complet
✅ Test connexion avec vrais identifiants
⏳ Vérification cache/SharedPreferences  
⏳ Test avec différents navigateurs/appareils
⏳ Debug réseau avec logs détaillés
*/