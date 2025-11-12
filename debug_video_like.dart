import 'dart:convert';

import 'package:http/http.dart' as http;

// Script de test pour débugger le système de like de profil

void main() async {
  await testVideoAPI();
  await testProfileLikeAPI();
}

Future<void> testVideoAPI() async {
  print('🧪 Test 1: Récupération des données des vidéos');
  
  try {
    // Test avec un thème spécifique
    final response = await http.get(
      Uri.parse('https://3ilmnafi3.digilocx.fr/api/videos/isvalid/theme/science')
    );
    
    print('📊 Status Code: ${response.statusCode}');
    print('📄 Headers: ${response.headers}');
    
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      print('✅ Données reçues avec succès');
      
      if (data is Map && data['videos'] is List) {
        final videos = data['videos'] as List;
        print('📹 Nombre de vidéos: ${videos.length}');
        
        if (videos.isNotEmpty) {
          final firstVideo = videos.first;
          print('🎯 Première vidéo:');
          print('   - ID: ${firstVideo['_id'] ?? firstVideo['id']}');
          print('   - Titre: ${firstVideo['title']}');
          print('   - Uploader: ${firstVideo['uploader']}');
          print('   - AuthorId: ${firstVideo['authorId']}');
          print('   - AuthorName: ${firstVideo['authorName']}');
        }
      } else if (data is List) {
        print('📹 Nombre de vidéos: ${data.length}');
        if (data.isNotEmpty) {
          final firstVideo = data.first;
          print('🎯 Première vidéo:');
          print('   - ID: ${firstVideo['_id'] ?? firstVideo['id']}');
          print('   - Titre: ${firstVideo['title']}');
          print('   - Uploader: ${firstVideo['uploader']}');
          print('   - AuthorId: ${firstVideo['authorId']}');
          print('   - AuthorName: ${firstVideo['authorName']}');
        }
      }
    } else {
      print('❌ Erreur: ${response.statusCode}');
      print('❌ Corps: ${response.body}');
    }
  } catch (e) {
    print('❌ Exception: $e');
  }
  
  print('\n' + '='*50 + '\n');
}

Future<void> testProfileLikeAPI() async {
  print('🧪 Test 2: Test des routes de like de profil');
  
  // Test des routes disponibles
  final routes = [
    '/api/profiles/test-profile-id/like',
    '/api/profiles/test-profile-id/unlike', 
    '/api/profiles/test-profile-id/likes',
  ];
  
  for (String route in routes) {
    print('🔍 Test de la route: $route');
    
    try {
      final uri = Uri.parse('https://3ilmnafi3.digilocx.fr$route');
      
      http.Response response;
      if (route.contains('/likes')) {
        // GET pour récupérer les infos de likes
        response = await http.get(uri);
      } else {
        // POST pour like/unlike
        response = await http.post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: json.encode({'userId': 'test-user-123'}),
        );
      }
      
      print('   📊 Status: ${response.statusCode}');
      print('   📄 Corps: ${response.body}');
      
      if (response.statusCode == 404) {
        print('   ❌ Route non trouvée!');
      } else if (response.statusCode >= 200 && response.statusCode < 300) {
        print('   ✅ Route accessible!');
      }
    } catch (e) {
      print('   ❌ Exception: $e');
    }
    
    print('   ' + '-'*30);
  }
  
  print('\n' + '='*50 + '\n');
}