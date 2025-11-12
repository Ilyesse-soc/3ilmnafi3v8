import 'dart:convert';

import 'package:http/http.dart' as http;

// Script de test séquentiel pour like/unlike

void main() async {
  await testLikeUnlikeSequence();
}

Future<void> testLikeUnlikeSequence() async {
  final profileId = 'test-profile-123';
  final userId = 'user-456';
  
  print('🧪 Test séquentiel Like/Unlike');
  print('Profile ID: $profileId');
  print('User ID: $userId');
  print('');
  
  // Test 1: Like
  print('1️⃣ Test LIKE...');
  try {
    final likeResponse = await http.post(
      Uri.parse('https://3ilmnafi3.digilocx.fr/api/profiles/$profileId/like'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'userId': userId}),
    );
    
    print('   📊 Status: ${likeResponse.statusCode}');
    print('   📄 Corps: ${likeResponse.body}');
    
    if (likeResponse.statusCode == 200) {
      print('   ✅ LIKE réussi!');
      
      // Test 2: Unlike immédiatement après
      print('');
      print('2️⃣ Test UNLIKE...');
      
      final unlikeResponse = await http.post(
        Uri.parse('https://3ilmnafi3.digilocx.fr/api/profiles/$profileId/unlike'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'userId': userId}),
      );
      
      print('   📊 Status: ${unlikeResponse.statusCode}');
      print('   📄 Corps: ${unlikeResponse.body}');
      
      if (unlikeResponse.statusCode == 200) {
        print('   ✅ UNLIKE réussi!');
      } else if (unlikeResponse.statusCode == 404) {
        print('   ❌ Route UNLIKE introuvable - le serveur n\'a peut-être pas les routes à jour');
      } else {
        print('   ⚠️  UNLIKE a répondu mais avec erreur');
      }
    } else {
      print('   ❌ LIKE a échoué, pas de test d\'UNLIKE');
    }
  } catch (e) {
    print('   ❌ Exception: $e');
  }
  
  print('');
  print('3️⃣ Test des routes administratives...');
  
  // Test routes d'info
  try {
    final infoResponse = await http.get(
      Uri.parse('https://3ilmnafi3.digilocx.fr/api/profiles/$profileId/likes?userId=$userId'),
    );
    
    print('   📊 Status info: ${infoResponse.statusCode}');
    print('   📄 Corps info: ${infoResponse.body}');
  } catch (e) {
    print('   ❌ Exception info: $e');
  }
  
  print('');
  print('🎯 CONCLUSION:');
  print('Si LIKE fonctionne mais pas UNLIKE, cela signifie que le serveur');
  print('n\'utilise probablement pas la version à jour du fichier profileRoute.js');
  print('ou qu\'une autre instance du serveur est en cours d\'exécution.');
}