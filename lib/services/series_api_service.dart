import 'dart:convert';

import 'package:http/http.dart' as http;

class SeriesApiService {
  static const String apiUrl = 'https://api.3ilmnafi3.com/series'; // À adapter selon le backend

  Future<List<Map<String, String>>> fetchSeries() async {
    final response = await http.get(Uri.parse(apiUrl));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((item) => {
        'title': (item['title'] ?? '').toString(),
        'image': (item['image'] ?? '').toString(),
      }).toList();
    } else {
      throw Exception('Erreur lors du chargement des séries');
    }
  }
}
