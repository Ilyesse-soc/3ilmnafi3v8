import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/live.dart';
import 'auth_service.dart';

class LiveService {
  static const String apiUrl = 'http://localhost:3000/api/lives';

  final AuthService authService;
  LiveService(this.authService);

  Future<List<Live>> getLives() async {
    final res = await http.get(Uri.parse(apiUrl));
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body) as List;
      return data.map((e) => Live.fromJson(e)).toList();
    }
    return [];
  }

  Future<List<Live>> getRecordedLives() async {
    final res = await http.get(Uri.parse('$apiUrl/recorded'));
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body) as List;
      return data.map((e) => Live.fromJson(e)).toList();
    }
    return [];
  }

  Future<bool> createLive(String title, String description) async {
    final res = await http.post(Uri.parse(apiUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${authService.token}'
      },
      body: jsonEncode({'title': title, 'description': description}),
    );
    return res.statusCode == 200;
  }
}
