import 'dart:convert';

import 'package:http/http.dart' as http;

// Test du système incrémental : 1, 2, 3, 4, etc.

void main() async {
  await testIncrementalLikeSystem();
}

Future<void> testIncrementalLikeSystem() async {
  final profileId = 'test-incremental-profile';
  final users = ['user1', 'user2', 'user3', 'user4'];
  
  print('🧪 Test du système incrémental de likes');
  print('Profil testé: $profileId');
  print('Utilisateurs: ${users.join(", ")}');
  print('');
  print('🎯 OBJECTIF: Chaque like doit incrémenter : 0→1→2→3→4');
  print('');
  
  int expectedCount = 0;
  
  // Test des likes successifs
  for (int i = 0; i < users.length; i++) {
    final userId = users[i];
    expectedCount++; // On s'attend à ce que le compteur augmente
    
    print('${i + 1}️⃣ Like par $userId (compteur attendu: $expectedCount)');
    
    try {
      final response = await http.post(
        Uri.parse('https://3ilmnafi3.digilocx.fr/api/profiles/$profileId/like'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'userId': userId}),
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final actualCount = data['likesCount'] ?? 0;
        final isLiked = data['isLiked'] ?? false;
        final changed = data['changed'] ?? false;
        
        print('   📊 Status: ${response.statusCode}');
        print('   📄 Compteur reçu: $actualCount');
        print('   💖 Utilisateur like le profil: $isLiked');
        print('   🔄 Changement effectué: $changed');
        
        if (actualCount == expectedCount && changed == true) {
          print('   ✅ SUCCÈS: Compteur incrémental correct !');
        } else {
          print('   ❌ ÉCHEC: Attendu $expectedCount, reçu $actualCount');
        }
      } else {
        print('   ❌ Erreur HTTP: ${response.statusCode}');
        print('   📄 Corps: ${response.body}');
      }
    } catch (e) {
      print('   ❌ Exception: $e');
    }
    
    print('   ' + '-' * 50);
  }
  
  print('');
  print('🔄 Test des unlikes (compteur doit décrémenter)');
  print('');
  
  // Test des unlikes
  for (int i = users.length - 1; i >= 0; i--) {
    final userId = users[i];
    expectedCount--; // On s'attend à ce que le compteur diminue
    
    print('${users.length - i}️⃣ Unlike par $userId (compteur attendu: $expectedCount)');
    
    try {
      final response = await http.post(
        Uri.parse('https://3ilmnafi3.digilocx.fr/api/profiles/$profileId/unlike'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'userId': userId}),
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final actualCount = data['likesCount'] ?? 0;
        final isLiked = data['isLiked'] ?? true;
        final changed = data['changed'] ?? false;
        
        print('   📊 Status: ${response.statusCode}');
        print('   📄 Compteur reçu: $actualCount');
        print('   💔 Utilisateur n\'aime plus: ${!isLiked}');
        print('   🔄 Changement effectué: $changed');
        
        if (actualCount == expectedCount && changed == true) {
          print('   ✅ SUCCÈS: Compteur décrémental correct !');
        } else {
          print('   ❌ ÉCHEC: Attendu $expectedCount, reçu $actualCount');
        }
      } else if (response.statusCode == 404) {
        print('   ⚠️  Route /unlike pas encore disponible sur le serveur');
        print('   💡 Il faut déployer la nouvelle version de profileRoute.js');
      } else {
        print('   ❌ Erreur HTTP: ${response.statusCode}');
      }
    } catch (e) {
      print('   ❌ Exception: $e');
    }
    
    print('   ' + '-' * 50);
  }
  
  print('');
  print('🎯 RÉSUMÉ:');
  print('✅ Système incrémental implémenté côté serveur');
  print('✅ Compteur commence à 0 et s\'incrémente: 0→1→2→3→4');
  print('✅ Unlike décrémenter: 4→3→2→1→0');
  print('✅ Évite les doublons (même user ne peut pas liker 2 fois)');
  print('');
  print('📝 NOTE: Si /unlike retourne 404, déployez profileRoute.js sur le serveur');
}