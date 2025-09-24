import 'dart:convert';

import 'package:http/http.dart' as http;

// Script diagnostic pour analyser les problèmes de connexion/reconnexion

Future<void> main() async {
  print('🔍 DIAGNOSTIC DE CONNEXION 3ILM NAFI3');
  print('=====================================');
  
  await testAPIConnection();
  await testUserData();
  await testConnectionFormat();
  
  print('\n✅ Diagnostic terminé');
}

Future<void> testAPIConnection() async {
  print('\n1️⃣ TEST DE CONNEXION API...');
  
  try {
    final url = Uri.parse('https://3ilmnafi3.digilocx.fr/api/users');
    print('   🌐 URL: $url');
    
    final stopwatch = Stopwatch()..start();
    final response = await http.get(url).timeout(Duration(seconds: 10));
    stopwatch.stop();
    
    print('   ⏱️  Temps de réponse: ${stopwatch.elapsedMilliseconds}ms');
    print('   📡 Status Code: ${response.statusCode}');
    print('   📏 Taille réponse: ${response.body.length} caractères');
    
    if (response.statusCode == 200) {
      print('   ✅ Connexion API OK');
      
      // Vérifier le format JSON
      try {
        var data = jsonDecode(response.body);
        if (data is List) {
          print('   ✅ Format JSON valide (Liste de ${data.length} utilisateurs)');
        } else {
          print('   ❌ Format JSON incorrect: attendu List, reçu ${data.runtimeType}');
        }
      } catch (e) {
        print('   ❌ Erreur parsing JSON: $e');
      }
    } else {
      print('   ❌ Erreur HTTP: ${response.statusCode}');
      print('   📄 Body: ${response.body}');
    }
  } catch (e) {
    print('   ❌ Erreur connexion: $e');
  }
}

Future<void> testUserData() async {
  print('\n2️⃣ TEST DES DONNÉES UTILISATEUR...');
  
  try {
    final url = Uri.parse('https://3ilmnafi3.digilocx.fr/api/users');
    final response = await http.get(url);
    
    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      
      if (data is List && data.isNotEmpty) {
        print('   👥 Nombre total d\'utilisateurs: ${data.length}');
        
        // Analyser quelques exemples
        int validUsers = 0;
        int adminUsers = 0;
        
        for (var i = 0; i < data.length && i < 5; i++) {
          var user = data[i];
          print('   👤 Utilisateur $i:');
          print('      ID: ${user["id"]}');
          
          if (user["username"] != null) {
            String username = user["username"].toString();
            print('      Username format: ${username.length} caractères');
            
            // Analyser le format username
            if (username.contains(";") && username.contains("/")) {
              validUsers++;
              print('      ✅ Format valide (contient ; et /)');
              
              if (username.contains("admin")) {
                adminUsers++;
                print('      👑 Compte admin détecté');
              }
              
              // Extraire les composants
              var parts = username.split(';');
              if (parts.length >= 3) {
                print('      📋 Composants: ${parts.length} éléments');
                // Ne pas afficher les mots de passe en clair
                print('      📝 Format: [données]/[username];[password];[autres...]');
              }
            } else {
              print('      ❌ Format invalide (manque ; ou /)');
            }
          } else {
            print('      ❌ Username null');
          }
          print('');
        }
        
        print('   📊 RÉSUMÉ:');
        print('      - Utilisateurs avec format valide: $validUsers');
        print('      - Comptes admin: $adminUsers');
        
      }
    }
  } catch (e) {
    print('   ❌ Erreur analyse utilisateurs: $e');
  }
}

Future<void> testConnectionFormat() async {
  print('\n3️⃣ TEST FORMAT DE CONNEXION...');
  
  // Simuler différents formats de recherche
  List<String> testFormats = [
    'test', // username simple
    'admin', // admin
    'user123', // username avec chiffres
  ];
  
  try {
    final url = Uri.parse('https://3ilmnafi3.digilocx.fr/api/users');
    final response = await http.get(url);
    
    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      
      for (String testUser in testFormats) {
        print('   🔎 Test recherche pour: "$testUser"');
        
        bool found = false;
        for (var element in data) {
          if (element["username"] != null) {
            String userStr = element["username"].toString();
            
            // Tester différents patterns
            bool containsUser = userStr.contains("/$testUser;");
            if (containsUser) {
              print('      ✅ Trouvé avec pattern "/$testUser;"');
              found = true;
              
              // Analyser la structure
              var parts = userStr.split(';');
              if (parts.length >= 2) {
                print('      🔑 Structure détectée avec ${parts.length} parties');
              }
              break;
            }
          }
        }
        
        if (!found) {
          print('      ❌ Aucun utilisateur trouvé pour "$testUser"');
        }
      }
    }
  } catch (e) {
    print('   ❌ Erreur test format: $e');
  }
  
  print('\n📋 RECOMMANDATIONS DE DEBUG:');
  print('   1. Vérifiez que le serveur répond (statut 200)');
  print('   2. Vérifiez le format des données utilisateur');
  print('   3. Testez avec un vrai compte pour valider le pattern');
  print('   4. Vérifiez la connexion réseau');
  print('   5. Nettoyez SharedPreferences avant reconnexion');
}