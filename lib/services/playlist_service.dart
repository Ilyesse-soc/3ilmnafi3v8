import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/playlist.dart';
import 'auth_service.dart';

class PlaylistService {
  static const String apiUrl = 'http://localhost:3000/api/playlists';
  final AuthService authService;
  PlaylistService(this.authService);

  Future<List<Playlist>> getUserPlaylists(String userId) async {
    final res = await http.get(Uri.parse('$apiUrl?ownerId=$userId'),
      headers: {'Authorization': 'Bearer ${authService.token ?? ''}'},
    );
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body) as List;
      return data.map((e) => Playlist.fromJson(e)).toList();
    }
    return [];
  }

  Future<Playlist?> createPlaylist(String name) async {
    final res = await http.post(Uri.parse(apiUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${authService.token ?? ''}'
      },
      body: jsonEncode({'name': name}),
    );
    if (res.statusCode == 200 || res.statusCode == 201) {
      return Playlist.fromJson(jsonDecode(res.body));
    }
    return null;
  }

  Future<bool> addVideoToPlaylist(String playlistId, String videoId) async {
    final res = await http.put(Uri.parse('$apiUrl/$playlistId/add'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${authService.token ?? ''}'
      },
      body: jsonEncode({'videoId': videoId}),
    );
    return res.statusCode == 200;
  }

  Future<bool> removeVideoFromPlaylist(String playlistId, String videoId) async {
    final res = await http.put(Uri.parse('$apiUrl/$playlistId/remove'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${authService.token ?? ''}'
      },
      body: jsonEncode({'videoId': videoId}),
    );
    return res.statusCode == 200;
  }
}
