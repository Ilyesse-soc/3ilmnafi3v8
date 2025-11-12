import 'dart:convert';

import 'package:http/http.dart' as http;

// Test du mode toggle pour like/unlike

void main() async {
  await testToggleLike();
}

Future<void> testToggleLike() async {
  final profileId = 'test-toggle-123';
  final userId = 'user-toggle-456';
  
  print('🧪 Test du mode Toggle Like/Unlike');
  print('Profile ID: $profileId');
  print('User ID: $userId');
  print('');
  
  // Test 1: Like normal
  print('1️⃣ Test LIKE normal...');
  try {
    final likeResponse = await http.post(
      Uri.parse('https://3ilmnafi3.digilocx.fr/api/profiles/$profileId/like'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'userId': userId}),
    );
    
    print('   📊 Status: ${likeResponse.statusCode}');
    print('   📄 Corps: ${likeResponse.body}');
  } catch (e) {
    print('   ❌ Exception: $e');
  }
  
  print('');
  
  // Test 2: Unlike via action
  print('2️⃣ Test UNLIKE via action...');
  try {
    final unlikeResponse = await http.post(
      Uri.parse('https://3ilmnafi3.digilocx.fr/api/profiles/$profileId/like'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'userId': userId,
        'action': 'unlike'
      }),
    );
    
    print('   📊 Status: ${unlikeResponse.statusCode}');
    print('   📄 Corps: ${unlikeResponse.body}');
  } catch (e) {
    print('   ❌ Exception: $e');
  }
  
  print('');
  print('✅ Test terminé. Si les deux requêtes retournent 200 avec isLiked différent,');
  print('   alors le mode toggle fonctionne correctement.');
}