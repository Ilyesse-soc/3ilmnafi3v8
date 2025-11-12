import 'dart:convert';

import 'package:http/http.dart' as http;

class ProfileLikeService {
  static const String baseUrl = 'https://3ilmnafi3.digilocx.fr/api';

  /// Like un profil de créateur (API RESTful)
  static Future<Map<String, dynamic>> likeProfile(String profileId, String currentUserId) async {
    try {
      // Vérifier si profileId est valide
      if (profileId.isEmpty || profileId.trim().isEmpty) {
        print('❌ ProfileId vide ou invalide: "$profileId"');
        return {
          'success': false,
          'error': 'ID de profil invalide',
        };
      }

      print('🚀 Tentative de like profil: "$profileId" par utilisateur: "$currentUserId"');

      final url = Uri.parse('$baseUrl/profiles/$profileId/like');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'X-User-ID': currentUserId, // Auth via header
        },
        body: json.encode({
          'userId': currentUserId, // Fallback pour compatibility
        }),
      );

      print('📊 Réponse API like profil: ${response.statusCode}');
      print('📄 Corps de la réponse: ${response.body}');

      if (response.statusCode == 201) { // ✅ 201 Created pour like
        final data = json.decode(response.body);
        print('✅ Profil $profileId liké avec succès');
        return {
          'success': data['ok'] ?? true,
          'likesCount': data['likesCount'] ?? 0,
          'isLiked': data['liked'] ?? true,
        };
      } else {
        print('❌ Erreur lors du like du profil: ${response.statusCode}');
        return {
          'success': false,
          'error': 'Erreur ${response.statusCode}',
        };
      }
    } catch (e) {
      print('❌ Exception lors du like du profil: $e');
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  /// Unlike un profil de créateur (API RESTful)
  static Future<Map<String, dynamic>> unlikeProfile(String profileId, String currentUserId) async {
    try {
      // Vérifier si profileId est valide
      if (profileId.isEmpty || profileId.trim().isEmpty) {
        print('❌ ProfileId vide ou invalide: "$profileId"');
        return {
          'success': false,
          'error': 'ID de profil invalide',
        };
      }

      print('🚀 Tentative d\'unlike profil: "$profileId" par utilisateur: "$currentUserId"');

      final url = Uri.parse('$baseUrl/profiles/$profileId/like');
      final response = await http.delete( // ✅ DELETE pour unlike
        url,
        headers: {
          'Content-Type': 'application/json',
          'X-User-ID': currentUserId, // Auth via header
        },
      );

      print('📊 Réponse API unlike profil: ${response.statusCode}');
      print('📄 Corps de la réponse: ${response.body}');

      if (response.statusCode == 200) { // ✅ 200 OK pour unlike
        final data = json.decode(response.body);
        print('✅ Profil $profileId unliké avec succès');
        return {
          'success': data['ok'] ?? true,
          'likesCount': data['likesCount'] ?? 0,
          'isLiked': data['liked'] ?? false,
        };
      } else {
        print('❌ Erreur lors de l\'unlike du profil: ${response.statusCode}');
        return {
          'success': false,
          'error': 'Erreur ${response.statusCode}',
        };
      }
    } catch (e) {
      print('❌ Exception lors de l\'unlike du profil: $e');
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  /// Récupère les informations de like d'un profil
  static Future<Map<String, dynamic>> getProfileLikeInfo(String profileId, String currentUserId) async {
    try {
      final url = Uri.parse('$baseUrl/profiles/$profileId/likes?userId=$currentUserId');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'success': true,
          'likesCount': data['likesCount'] ?? 0,
          'isLiked': data['isLikedByUser'] ?? false,
        };
      } else {
        return {
          'success': false,
          'error': 'Erreur ${response.statusCode}',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }
}