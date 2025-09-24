import 'dart:convert';
import 'dart:io';

// Test simple de connexion API
void main() async {
  print('Test de connexion API...');
  
  try {
    var client = HttpClient();
    var request = await client.getUrl(Uri.parse('https://3ilmnafi3.digilocx.fr/api/users'));
    var response = await request.close();
    
    print('Status: ${response.statusCode}');
    
    if (response.statusCode == 200) {
      var responseBody = await response.transform(utf8.decoder).join();
      print('Réponse reçue: ${responseBody.length} caractères');
      
      try {
        var data = jsonDecode(responseBody);
        if (data is List) {
          print('Format JSON OK - ${data.length} utilisateurs');
          
          // Afficher premier utilisateur pour debug
          if (data.isNotEmpty) {
            var firstUser = data[0];
            print('Premier utilisateur:');
            print('  ID: ${firstUser["id"]}');
            print('  Username: ${firstUser["username"]}');
          }
        }
      } catch (e) {
        print('Erreur JSON: $e');
      }
    } else {
      print('Erreur HTTP: ${response.statusCode}');
    }
    
    client.close();
  } catch (e) {
    print('Erreur: $e');
  }
  
  print('Test terminé');
}