import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/student.dart';

class AuthService {
  static const String apiUrl = 'http://localhost:3000/api';

  String? token;
  Student? currentStudent;

  Future<bool> login(String email, String password) async {
    final res = await http.post(Uri.parse('$apiUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      token = data['token'];
      currentStudent = Student.fromJson(data['student']);
      return true;
    }
    return false;
  }

  Future<bool> register(String email, String password, String name) async {
    final res = await http.post(Uri.parse('$apiUrl/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password, 'name': name}),
    );
    return res.statusCode == 200;
  }
}
