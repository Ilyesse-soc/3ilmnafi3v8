import 'dart:convert';

import 'package:http/http.dart' as http;

class CoursesApi {
  static const String baseUrl = 'https://api.3ilmnafi3.fr/courses'; // À adapter

  static Future<List<Map<String, String>>> fetchCourses() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((e) => {
        'title': e['title'] as String,
        'image': e['image'] as String,
      }).toList();
    } else {
      throw Exception('Erreur de chargement des cours');
    }
  }
}
