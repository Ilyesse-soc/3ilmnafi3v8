import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'video_scroll_player.dart';
import '../models/video.dart'; // Make sure this path is correct and points to where your Video class is defined

class SavedVideosPage extends StatefulWidget {
  @override
  State<SavedVideosPage> createState() => _SavedVideosPageState();
}

class _SavedVideosPageState extends State<SavedVideosPage> {
  List<Map<String, dynamic>> _savedVideos = [];
  bool _isLoading = true;
  String _userId = '';

  @override
  void initState() {
    super.initState();
    _loadSavedVideos();
  }

  Future<void> _loadSavedVideos() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _userId = prefs.getString('userId') ?? prefs.getString('loggedID') ?? 'default';
    List<String> ids = prefs.getStringList('saved_videos_$_userId') ?? [];
    setState(() {
      _savedVideos = ids.map((id) => {
        'id': id,
        'title': 'Vidéo $id',
        'description': 'Description de la vidéo $id',
      }).toList();
      _isLoading = false;
    });
  }

  Future<void> _removeSavedVideo(String videoId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> ids = prefs.getStringList('saved_videos_$_userId') ?? [];
    ids.remove(videoId);
    await prefs.setStringList('saved_videos_$_userId', ids);
    setState(() {
      _savedVideos.removeWhere((v) => v['id'] == videoId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Vidéos enregistrées'),
        backgroundColor: Color(0xFF1C8B6C),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _savedVideos.isEmpty
              ? Center(child: Text('Aucune vidéo enregistrée'))
              : ListView.builder(
                  itemCount: _savedVideos.length,
                  itemBuilder: (context, i) {
                    final video = _savedVideos[i];
                    return ListTile(
                      leading: Icon(Icons.play_circle_outline, color: Color(0xFF1C8B6C)),
                      title: Text(video['title']),
                      subtitle: Text(video['description']),
                      trailing: IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _removeSavedVideo(video['id']),
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => VideoScrollPlayer(
                              videos: _savedVideos.map((videoMap) => Video(
                                id: videoMap['id'],
                                title: videoMap['title'],
                                description: videoMap['description'],
                                url: '', // Placeholder, update as needed
                                imageUrl: '', // Placeholder, update as needed
                                likesCount: 0, // Default value
                                videoUrl: '', // Placeholder, update as needed
                                uploader: const {}, // Placeholder, update as needed
                                isValid: true, // Default value
                                themes: const [], // Default empty list
                                subcategories: const [], // Default empty list
                                themeId: '', // Placeholder, update as needed
                                createdAt: DateTime.now(), // Default to now
                                authorId: '', // Placeholder, update as needed
                                authorName: '', // Placeholder, update as needed
                              )).toList(),
                              initialIndex: i,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
    );
  }
}