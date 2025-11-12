import 'dart:convert';
import 'package:http/http.dart' as http;

class LikeService {
  static const String baseUrl = 'https://3ilmnafi3.digilocx.fr/api';

  static Future<Map<String, dynamic>> likeVideo(String videoId, String userId) async {
    if (videoId.trim().isEmpty || userId.trim().isEmpty) {
      throw Exception('ID vidéo ou utilisateur manquant');
    }

    try {
      print('Tentative de like - videoId: $videoId, userId: $userId');
      
      final response = await http.post(
        Uri.parse('$baseUrl/like/video'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'videoId': videoId.trim(),
          'userId': userId.trim(),
        }),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return responseData as Map<String, dynamic>;
      } else {
        throw Exception(responseData['message'] ?? 'Erreur serveur ${response.statusCode}');
      }
    } catch (e) {
      print('Erreur dans likeVideo: $e');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> unlikeVideo(String videoId, String userId) async {
    if (videoId.trim().isEmpty || userId.trim().isEmpty) {
      throw Exception('ID vidéo ou utilisateur manquant');
    }

    try {
      print('Tentative de unlike - videoId: $videoId, userId: $userId');
      
      final response = await http.delete(
        Uri.parse('$baseUrl/like/video'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'videoId': videoId.trim(),
          'userId': userId.trim(),
        }),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return responseData as Map<String, dynamic>;
      } else {
        throw Exception(responseData['message'] ?? 'Erreur serveur ${response.statusCode}');
      }
    } catch (e) {
      print('Erreur dans unlikeVideo: $e');
      rethrow;
    }
  }
}