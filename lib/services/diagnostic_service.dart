import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class DiagnosticService {
  static const String baseUrl = 'https://3ilmnafi3.digilocx.fr/api';

  // Test de connexion utilisateur
  static Future<Map<String, dynamic>> testUserConnection() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userID = prefs.getString("loggedID");
      
      print("🔍 [DIAGNOSTIC] UserID: ${userID ?? 'NULL'}");
      
      if (userID == null || userID.isEmpty) {
        return {
          'success': false,
          'message': 'Utilisateur non connecté',
          'details': 'loggedID est null ou vide dans SharedPreferences'
        };
      }

      return {
        'success': true,
        'message': 'Utilisateur connecté',
        'userID': userID
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur diagnostic connexion',
        'error': e.toString()
      };
    }
  }

  // Test de l'API follow
  static Future<Map<String, dynamic>> testFollowAPI(String targetUsername) async {
    try {
      final userTest = await testUserConnection();
      if (!userTest['success']) {
        return userTest;
      }

      final userID = userTest['userID'];
      print("🔍 [DIAGNOSTIC] Test follow API: $userID -> $targetUsername");

      final url = Uri.parse('$baseUrl/follow');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'from': userID, 'to_username': targetUsername}),
      );

      print("🔍 [DIAGNOSTIC] Follow Response: ${response.statusCode}");
      print("🔍 [DIAGNOSTIC] Follow Body: ${response.body}");

      return {
        'success': response.statusCode == 200 || response.statusCode == 201,
        'statusCode': response.statusCode,
        'response': response.body,
        'message': response.statusCode == 200 || response.statusCode == 201 
            ? 'Follow API fonctionne' 
            : 'Follow API a un problème'
      };
    } catch (e) {
      print("❌ [DIAGNOSTIC] Erreur test follow: $e");
      return {
        'success': false,
        'message': 'Erreur test follow API',
        'error': e.toString()
      };
    }
  }

  // Test de l'API unfollow
  static Future<Map<String, dynamic>> testUnfollowAPI(String targetUsername) async {
    try {
      final userTest = await testUserConnection();
      if (!userTest['success']) {
        return userTest;
      }

      final userID = userTest['userID'];
      print("🔍 [DIAGNOSTIC] Test unfollow API: $userID -> $targetUsername");

      final url = Uri.parse('$baseUrl/unfollow');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'from': userID, 'to_username': targetUsername}),
      );

      print("🔍 [DIAGNOSTIC] Unfollow Response: ${response.statusCode}");
      print("🔍 [DIAGNOSTIC] Unfollow Body: ${response.body}");

      return {
        'success': response.statusCode == 200 || response.statusCode == 204,
        'statusCode': response.statusCode,
        'response': response.body,
        'message': response.statusCode == 200 || response.statusCode == 204 
            ? 'Unfollow API fonctionne' 
            : 'Unfollow API a un problème'
      };
    } catch (e) {
      print("❌ [DIAGNOSTIC] Erreur test unfollow: $e");
      return {
        'success': false,
        'message': 'Erreur test unfollow API',
        'error': e.toString()
      };
    }
  }

  // Test de l'API like
  static Future<Map<String, dynamic>> testLikeAPI(String videoId, int newLikeCount) async {
    try {
      print("🔍 [DIAGNOSTIC] Test like API: $videoId -> $newLikeCount likes");

      final url = Uri.parse('$baseUrl/videos/$videoId');
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'likesCount': newLikeCount}),
      );

      print("🔍 [DIAGNOSTIC] Like Response: ${response.statusCode}");
      print("🔍 [DIAGNOSTIC] Like Body: ${response.body}");

      return {
        'success': response.statusCode == 200,
        'statusCode': response.statusCode,
        'response': response.body,
        'message': response.statusCode == 200 
            ? 'Like API fonctionne' 
            : 'Like API a un problème'
      };
    } catch (e) {
      print("❌ [DIAGNOSTIC] Erreur test like: $e");
      return {
        'success': false,
        'message': 'Erreur test like API',
        'error': e.toString()
      };
    }
  }

  // Test des stats utilisateur
  static Future<Map<String, dynamic>> testUserStats() async {
    try {
      final userTest = await testUserConnection();
      if (!userTest['success']) {
        return userTest;
      }

      final userID = userTest['userID'];
      print("🔍 [DIAGNOSTIC] Test stats utilisateur: $userID");

      final url = Uri.parse('$baseUrl/users/$userID');
      final response = await http.get(url);

      print("🔍 [DIAGNOSTIC] Stats Response: ${response.statusCode}");
      print("🔍 [DIAGNOSTIC] Stats Body: ${response.body}");

      if (response.statusCode == 200) {
        final userData = jsonDecode(response.body);
        return {
          'success': true,
          'message': 'Stats utilisateur récupérées',
          'data': userData
        };
      } else {
        return {
          'success': false,
          'statusCode': response.statusCode,
          'message': 'Erreur récupération stats utilisateur',
          'response': response.body
        };
      }
    } catch (e) {
      print("❌ [DIAGNOSTIC] Erreur test stats: $e");
      return {
        'success': false,
        'message': 'Erreur test stats utilisateur',
        'error': e.toString()
      };
    }
  }

  // Diagnostic complet
  static Future<Map<String, dynamic>> runFullDiagnostic({
    String? testUsername,
    String? testVideoId,
  }) async {
    print("🔍 [DIAGNOSTIC] === DIAGNOSTIC COMPLET ===");

    final results = <String, dynamic>{};

    // Test 1: Connexion utilisateur
    results['user_connection'] = await testUserConnection();

    // Test 2: Stats utilisateur
    results['user_stats'] = await testUserStats();

    if (testUsername != null) {
      // Test 3: Follow API
      results['follow_api'] = await testFollowAPI(testUsername);
      
      // Test 4: Unfollow API
      results['unfollow_api'] = await testUnfollowAPI(testUsername);
    }

    if (testVideoId != null) {
      // Test 5: Like API
      results['like_api'] = await testLikeAPI(testVideoId, 1);
    }

    print("🔍 [DIAGNOSTIC] === RÉSULTATS ===");
    results.forEach((key, value) {
      final status = value['success'] ? '✅' : '❌';
      print("$status $key: ${value['message']}");
    });

    return {
      'success': true,
      'message': 'Diagnostic terminé',
      'results': results
    };
  }
}