import 'dart:convert';
import 'dart:io';

// Debug spécifique pour analyser le format des utilisateurs
void main() async {
  print('🔍 ANALYSE FORMAT UTILISATEURS - DEBUG SPÉCIFIQUE');
  print('================================================');
  
  try {
    var client = HttpClient();
    var request = await client.getUrl(Uri.parse('https://3ilmnafi3.digilocx.fr/api/users'));
    var response = await request.close();
    
    if (response.statusCode == 200) {
      var responseBody = await response.transform(utf8.decoder).join();
      var data = jsonDecode(responseBody);
      
      if (data is List) {
        print('✅ ${data.length} utilisateurs trouvés');
        print('');
        
        // Chercher spécifiquement "isma"
        print('🔎 RECHERCHE SPÉCIFIQUE POUR "isma":');
        print('=====================================');
        
        bool trouve = false;
        for (int i = 0; i < data.length; i++) {
          var user = data[i];
          if (user["username"] != null) {
            String username = user["username"].toString();
            
            // Vérifier si contient "isma"
            if (username.toLowerCase().contains("isma")) {
              print('✅ UTILISATEUR TROUVÉ À L\'INDEX $i:');
              print('   ID: ${user["id"]}');
              print('   Username complet: "$username"');
              print('   Longueur: ${username.length} caractères');
              
              // Analyser la structure
              if (username.contains(';')) {
                var parts = username.split(';');
                print('   Nombre de parties (;): ${parts.length}');
                for (int j = 0; j < parts.length; j++) {
                  print('   Partie $j: "${parts[j]}"');
                }
              }
              
              if (username.contains('/')) {
                var parts = username.split('/');
                print('   Nombre de parties (/): ${parts.length}');
                for (int j = 0; j < parts.length; j++) {
                  print('   Partie $j: "${parts[j]}"');
                }
              }
              
              // Tests de patterns
              print('   📋 TESTS DE PATTERNS:');
              print('      Contient "/isma;": ${username.contains("/isma;")}');
              print('      Contient ";motdepasse;": ${username.contains(";motdepasse;")}');
              print('      Contient "isma" (case-insensitive): ${username.toLowerCase().contains("isma")}');
              
              trouve = true;
              print('');
            }
          }
        }
        
        if (!trouve) {
          print('❌ Aucun utilisateur contenant "isma" trouvé');
          
          // Afficher quelques exemples pour comprendre le format
          print('');
          print('📝 EXEMPLES DE FORMAT (5 premiers utilisateurs):');
          print('===============================================');
          
          for (int i = 0; i < 5 && i < data.length; i++) {
            var user = data[i];
            if (user["username"] != null) {
              String username = user["username"].toString();
              print('User $i: "${username.substring(0, Math.min(username.length, 100))}..."');
            }
          }
        }
        
      } else {
        print('❌ Données reçues ne sont pas une liste');
      }
    } else {
      print('❌ Erreur HTTP: ${response.statusCode}');
    }
    
    client.close();
    
  } catch (e) {
    print('❌ Erreur: $e');
  }
}

// Helper pour Math.min
class Math {
  static int min(int a, int b) => a < b ? a : b;
}