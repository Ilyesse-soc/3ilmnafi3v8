import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:_3ilm_nafi3/constants.dart';
import 'package:_3ilm_nafi3/models/uploader.dart';
import 'package:_3ilm_nafi3/screens/metadata.dart';
import 'package:_3ilm_nafi3/screens/user_profile_page.dart';
import 'package:_3ilm_nafi3/widgets/robust_profile_image.dart';
// ...existing imports...
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';

import '../widgets/advanced_share_dialog.dart';

class VideoPage extends StatefulWidget {
  final String videoId;
  final String videoUrl;
  final String title;
  final Uploader uploader;
  final String? refr;
  final int likeCount;
  final List<dynamic>? playlist;
  final int initialIndex;

  VideoPage({
    Key? key,
    required this.videoId,
    required this.videoUrl,
    required this.title,
    required this.uploader,
  required this.likeCount,
    required this.refr,
    this.playlist,
    this.initialIndex = 0,
  }) : super(key: key);

  @override
  _VideoPageState createState() => _VideoPageState();
}

class _VideoPageState extends State<VideoPage> {
  late VideoPlayerController _videoPlayerController;
  bool isPlaying = false;
  bool isFavorite = false;
  String? _seekOverlayText;
  bool _showSeekOverlay = false;
  Timer? _overlayTimer;
  late int _likeCount;

  @override
  void initState() {
    super.initState();
    _initVideo();
    _loadLikeStatus();
    markVideoAsSeen(); // ✅ Marque la vidéo comme vue dès l'ouverture
  _likeCount = widget.likeCount;
    _currentIndex = widget.initialIndex;
  }

  int _currentIndex = 0;

  @override
  void dispose() {
    _overlayTimer?.cancel();
    _videoPlayerController.dispose();
    super.dispose();
  }

  void _showOverlay(String text) {
    _overlayTimer?.cancel();
    setState(() {
      _seekOverlayText = text;
      _showSeekOverlay = true;
    });
    _overlayTimer = Timer(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      setState(() => _showSeekOverlay = false);
    });
  }

  void _handleHorizontalSwipe(DragEndDetails details) async {
    final v = details.primaryVelocity ?? 0.0;
    // right swipe -> positive velocity -> forward
    // left swipe -> negative velocity -> rewind
    const int deltaSeconds = 10;
    try {
  final position = await _videoPlayerController.position;
  final duration = _videoPlayerController.value.duration;
  if (position == null) return;
      // If there's a playlist and swipe is very strong, change video
      const int changeThreshold = 1500; // px/s
      if (widget.playlist != null && v.abs() > changeThreshold) {
        if (v < 0) {
          // fast left swipe -> next video
          await _playAtIndex(_currentIndex + 1);
        } else {
          // fast right swipe -> previous video
          await _playAtIndex(_currentIndex - 1);
        }
        return;
      }

      if (v > 300) {
        // forward small swipe -> seek forward
        final newPos = position + Duration(seconds: deltaSeconds);
        final target = newPos > duration ? duration : newPos;
        await _videoPlayerController.seekTo(target);
        _showOverlay('+${deltaSeconds}s');
      } else if (v < -300) {
        // rewind small swipe -> seek backward
        final newPos = position - Duration(seconds: deltaSeconds);
        final target = newPos.inMilliseconds < 0 ? Duration.zero : newPos;
        await _videoPlayerController.seekTo(target);
        _showOverlay('-${deltaSeconds}s');
      }
    } catch (e) {
      // ignore
    }
  }

  Future<void> _playAtIndex(int index) async {
    if (widget.playlist == null) return;
    if (index < 0 || index >= (widget.playlist?.length ?? 0)) return;
    final video = widget.playlist![index];
    // update widget fields via controller re-init
    await _videoPlayerController.pause();
    await _videoPlayerController.dispose();
    setState(() {
      _currentIndex = index;
    });
    _videoPlayerController = VideoPlayerController.network(
      'https://3ilmnafi3.digilocx.fr/uploads/${(video.videoUrl ?? '').split('/').last}',
    );
    await _videoPlayerController.initialize();
    _videoPlayerController.setLooping(true);
    _videoPlayerController.setVolume(1.0);
    await _videoPlayerController.play();
  }

  Future<void> _initVideo() async {
    String url = widget.videoUrl;
    if (widget.playlist != null && widget.playlist!.isNotEmpty) {
      final video = widget.playlist![_currentIndex];
      url = video.videoUrl ?? widget.videoUrl;
    }

    _videoPlayerController = VideoPlayerController.network(
      "https://3ilmnafi3.digilocx.fr/uploads/${url.split("/").last}",
    );
    await _videoPlayerController.initialize();
    _videoPlayerController.setLooping(true);
    _videoPlayerController.setVolume(1.0);
    await _videoPlayerController.play();
    setState(() => isPlaying = true);
  }

  /// ✅ Fonction pour marquer la vidéo comme vue
  Future<void> markVideoAsSeen() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> seenVideos = prefs.getStringList('seen_videos') ?? [];

    if (!seenVideos.contains(widget.videoId)) {
      seenVideos.add(widget.videoId);
      await prefs.setStringList('seen_videos', seenVideos);
      print("✅ Vidéo marquée comme vue : ${widget.videoId}");
    }
  }

  void togglePlayPause() {
    setState(() {
      if (isPlaying) {
        _videoPlayerController.pause();
      } else {
        _videoPlayerController.play();
      }
      isPlaying = !isPlaying;
    });
  }

  Future<void> _loadLikeStatus() async {
    final prefs = await SharedPreferences.getInstance();
    bool isLogged = prefs.getString("loggedID")?.isNotEmpty ?? false;
    final likedVideos = prefs.getStringList('liked_videos') ?? [];
    setState(() {
      isFavorite = isLogged && likedVideos.contains(widget.videoId);
    });
  }

  Future<void> _toggleFavorite() async {
    final prefs = await SharedPreferences.getInstance();
    bool isLogged = prefs.getString("loggedID")?.isNotEmpty ?? false;

    if (isLogged) {
      final likedVideos = prefs.getStringList('liked_videos') ?? [];

      setState(() {
        if (isFavorite) {
          likedVideos.remove(widget.videoId);
          _likeCount--;
        } else {
          likedVideos.add(widget.videoId);
          _likeCount++;
        }
        isFavorite = !isFavorite;
        prefs.setStringList('liked_videos', likedVideos);
      });

      final url = Uri.parse('https://3ilmnafi3.digilocx.fr/api/videos/${widget.videoId}');
      try {
        print("🔍 [LIKE] Envoi requête: ${widget.videoId} -> $_likeCount likes");
        
        final response = await http.put(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'likesCount': _likeCount}),
        );

        print("🔍 [LIKE] Réponse: ${response.statusCode} - ${response.body}");

        if (response.statusCode != 200) {
          print('❌ Failed to update likes: ${response.statusCode} - ${response.body}');
          
          // Rollback en cas d'erreur
          setState(() {
            if (isFavorite) {
              likedVideos.add(widget.videoId);
              _likeCount++;
            } else {
              likedVideos.remove(widget.videoId);
              _likeCount--;
            }
            isFavorite = !isFavorite;
            prefs.setStringList('liked_videos', likedVideos);
          });
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Erreur lors du like. Réessayez.')),
            );
          }
        } else {
          print("✅ Like mis à jour avec succès");
        }
      } catch (e) {
        print('❌ Error updating like count: $e');
        
        // Rollback en cas d'erreur de connexion
        setState(() {
          if (isFavorite) {
            likedVideos.add(widget.videoId);
            _likeCount++;
          } else {
            likedVideos.remove(widget.videoId);
            _likeCount--;
          }
          isFavorite = !isFavorite;
          prefs.setStringList('liked_videos', likedVideos);
        });
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur de connexion. Réessayez.')),
          );
        }
      }
    } else {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Veuillez vous connecter pour pouvoir liker."),
          backgroundColor: green,
          action: SnackBarAction(
            label: "Se connecter",
            textColor: Colors.white,
            onPressed: () {
              Navigator.of(context).pushReplacementNamed("/login");
            },
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: _videoPlayerController.value.isInitialized
                ? GestureDetector(
                    onHorizontalDragEnd: _handleHorizontalSwipe,
                    child: FittedBox(
                      fit: BoxFit.contain,
                      alignment: Alignment.center,
                      child: SizedBox(
                        width: _videoPlayerController.value.size.width,
                        height: _videoPlayerController.value.size.height,
                        child: Stack(
                          children: [
                            VideoPlayer(_videoPlayerController),
                            if (_showSeekOverlay && _seekOverlayText != null)
                              Center(
                                child: Container(
                                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(8)),
                                  child: Text(_seekOverlayText!, style: TextStyle(color: Colors.white, fontSize: 18)),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  )
                : Center(
                    child: CircularProgressIndicator(color: Colors.green),
                  ),
          ),
          Positioned(
            top: 35,
            left: 50,
            right: 0,
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => VideoMetadataPage(
                      title: widget.title,
                      uploaderUsername: widget.uploader.username,
                      ref: widget.refr,
                    ),
                  ),
                );
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                color: Colors.black.withOpacity(0.3),
                child: Text(
                  widget.title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.normal,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
          Positioned(
            width: 50,
            top: 25,
            child: IconButton(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: Icon(Icons.arrow_back, color: Colors.orange, size: 40),
            ),
          ),
          Positioned(
            bottom: 10,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _videoPlayerController.pause();
                      isPlaying = false;
                    });

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => UserProfilePage(user: widget.uploader),
                      ),
                    );
                  },
                  child: RobustProfileImage(
                    profilePic: widget.uploader.profilePic,
                    radius: 25,
                    backgroundColor: Colors.black,
                    iconColor: Colors.white,
                    iconSize: 30,
                  ),
                ),
                IconButton(
                  onPressed: togglePlayPause,
                  icon: Icon(
                    isPlaying ? Icons.pause : Icons.play_arrow,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                IconButton(
                  onPressed: _toggleFavorite,
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.share),
                  color: Colors.white,
                  onPressed: () {
                    // Nettoyer le nom d'utilisateur pour ne pas exposer le mot de passe
                    final cleanUsername = widget.uploader.username.split(';')[0].replaceAll(RegExp(r'/'), '');
                    
                    // Affiche le dialog de partage avancé
                    showAdvancedShareDialog(
                      context,
                      videoId: widget.videoId,
                      videoTitle: widget.title,
                      videoUrl: widget.videoUrl,
                      uploaderName: cleanUsername,
                    );
                  },
                ),
                // 📥 BOUTON DE TÉLÉCHARGEMENT
                // Ce bouton déclenche le téléchargement de la vidéo sur le téléphone
                IconButton(
                  icon: Icon(Icons.download_rounded), // Icône de téléchargement
                  color: Colors.white,
                  onPressed: () async {
                    // Appel de la fonction de téléchargement commentée ci-dessous
                    _downloadVideo(context);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 📥 SYSTÈME DE TÉLÉCHARGEMENT DE VIDÉOS
  /// Cette fonction permet de télécharger une vidéo sur le téléphone de l'utilisateur
  Future<void> _downloadVideo(BuildContext context) async {
    try {
      // 🔐 ÉTAPE 1: Vérification des permissions (Android uniquement)
      // Sur Android, on demande la permission d'accès au stockage externe
      if (Platform.isAndroid) {
        final status = await Permission.storage.request();
        if (!status.isGranted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Permission de stockage refusée')));
          return;
        }
      }

      // 🎯 ÉTAPE 2: Détermination de l'URL de la vidéo à télécharger
      // Si on a une playlist, on prend la vidéo courante, sinon l'URL unique
      final url = widget.playlist != null && widget.playlist!.isNotEmpty
          ? widget.playlist![_currentIndex].videoUrl ?? widget.videoUrl
          : widget.videoUrl;

      // 🌐 ÉTAPE 3: Préparation de la requête HTTP
      // Construction de l'URL complète du serveur avec le nom du fichier
      final uri = Uri.parse('https://3ilmnafi3.digilocx.fr/uploads/${url.split('/').last}');
      final client = http.Client();
      final req = await client.get(uri);

      // ✅ ÉTAPE 4: Vérification de la réponse du serveur
      if (req.statusCode != 200) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Échec du téléchargement (${req.statusCode})')));
        return;
      }

      // 💾 ÉTAPE 5: Récupération des données binaires de la vidéo
      final bytes = req.bodyBytes;

      // 📁 ÉTAPE 6: Détermination du répertoire de destination selon la plateforme
      Directory? dir;
      if (Platform.isAndroid) {
        // Sur Android, on essaie d'abord le répertoire externe de l'app
        dir = await getExternalStorageDirectory();
        // Puis on tente le dossier Downloads public si accessible
        final downloads = Directory('/storage/emulated/0/Download');
        if (downloads.existsSync()) dir = downloads;
      } else if (Platform.isIOS) {
        // Sur iOS, on utilise le répertoire Documents de l'app
        dir = await getApplicationDocumentsDirectory();
      } else {
        // Autres plateformes (desktop, etc.)
        dir = await getApplicationDocumentsDirectory();
      }

      // 🚨 ÉTAPE 7: Vérification de l'accès au répertoire
      if (dir == null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Impossible d\'obtenir le répertoire de destination')));
        return;
      }

      // 💿 ÉTAPE 8: Écriture du fichier sur le disque
      final fileName = url.split('/').last; // Extraction du nom du fichier
      final file = File('${dir.path}/$fileName'); // Chemin complet du fichier
      await file.writeAsBytes(bytes); // Écriture des données binaires

      // 🎉 ÉTAPE 9: Confirmation du téléchargement réussi
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Téléchargé: ${file.path}')));
      
    } catch (e) {
      // ❌ ÉTAPE 10: Gestion des erreurs
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur téléchargement: $e')));
    }
  }
}
