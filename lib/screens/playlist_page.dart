import 'package:flutter/material.dart';

import '../models/playlist.dart';
import '../services/auth_service.dart';
import '../services/playlist_service.dart';

class PlaylistPage extends StatefulWidget {
  final AuthService authService;
  const PlaylistPage({required this.authService, Key? key}) : super(key: key);

  @override
  State<PlaylistPage> createState() => _PlaylistPageState();
}

class _PlaylistPageState extends State<PlaylistPage> {
  late PlaylistService playlistService;
  List<Playlist> playlists = [];
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    playlistService = PlaylistService(widget.authService);
    _loadPlaylists();
  }

  Future<void> _loadPlaylists() async {
    setState(() { loading = true; error = null; });
    try {
      final userId = widget.authService.currentStudent?.id ?? '';
      playlists = await playlistService.getUserPlaylists(userId);
    } catch (e) {
      error = e.toString();
    }
    setState(() { loading = false; });
  }

  Future<void> _createPlaylist() async {
    final controller = TextEditingController();
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Créer une playlist'),
        content: TextField(controller: controller, decoration: InputDecoration(labelText: 'Nom')), 
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Annuler')),
          ElevatedButton(onPressed: () async {
            final name = controller.text.trim();
            if (name.isNotEmpty) {
              await playlistService.createPlaylist(name);
              Navigator.pop(context);
              _loadPlaylists();
            }
          }, child: Text('Créer')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Mes Playlists'), actions: [
        IconButton(icon: Icon(Icons.add), onPressed: _createPlaylist)
      ]),
      body: loading ? Center(child: CircularProgressIndicator())
        : error != null ? Center(child: Text('Erreur: $error'))
        : ListView.builder(
            itemCount: playlists.length,
            itemBuilder: (_, i) {
              final p = playlists[i];
              return ListTile(
                title: Text(p.name),
                subtitle: Text('${p.videoIds.length} vidéos'),
                trailing: Icon(Icons.playlist_play),
                onTap: () {
                  // Naviguer vers la page de gestion de la playlist (à créer)
                },
              );
            },
          ),
    );
  }
}
