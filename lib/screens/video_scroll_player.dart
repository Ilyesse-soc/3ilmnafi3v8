import 'dart:async';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';

import '../models/video.dart';
import '../services/profile_like_service.dart';

class VideoScrollPlayer extends StatefulWidget {
  final List<Video> videos; // Changé pour utiliser le modèle Video
  final int initialIndex;

  VideoScrollPlayer({required this.videos, this.initialIndex = 0});

  @override
  _VideoScrollPlayerState createState() => _VideoScrollPlayerState();
}

class _VideoScrollPlayerState extends State<VideoScrollPlayer> with TickerProviderStateMixin {
  PageController? _pageController;
  int _currentIndex = 0;
  Set<String> _viewedVideos = {};
  Map<String, bool> _savedVideos = {};
  bool _showControls = false;
  final Map<int, VideoPlayerController> _controllers = {};
  Timer? _progressTimer;
  String currentUserId = 'user123'; // À récupérer depuis l'authentification
  
  // Animations pour les likes
  late Map<String, AnimationController> _likeAnimations = {};
  late Map<String, Animation<double>> _scaleAnimations = {};

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
    _loadViewedVideos();
    _loadSavedVideos();
    _initializeCurrentVideo();
    _startProgressTimer();
    _initializeLikeAnimations();
  }

  void _initializeLikeAnimations() {
    for (int i = 0; i < widget.videos.length; i++) {
      final video = widget.videos[i];
      final controller = AnimationController(
        duration: Duration(milliseconds: 200),
        vsync: this,
      );
      _likeAnimations[video.id] = controller;
      _scaleAnimations[video.id] = Tween<double>(
        begin: 1.0,
        end: 1.3,
      ).animate(CurvedAnimation(
        parent: controller,
        curve: Curves.elasticOut,
      ));
    }
  }

  @override
  void dispose() {
    _progressTimer?.cancel();
    _pageController?.dispose();
    _controllers.forEach((key, controller) {
      controller.pause();
      controller.dispose();
    });
    _likeAnimations.forEach((key, controller) {
      controller.dispose();
    });
    super.dispose();
  }

  void _initializeCurrentVideo() {
    final video = widget.videos[_currentIndex];
    if (video.url.isEmpty) return;

    final videoUrl = video.url.split("/").last;
    final controller = VideoPlayerController.network(
      "https://3ilmnafi3.digilocx.fr/uploads/$videoUrl",
    );

    _controllers[_currentIndex] = controller;

    controller.initialize().then((_) {
      if (mounted) {
        setState(() {});
        controller.play();
      }
    });
  }

  void _onPageChanged(int index) {
    _controllers[_currentIndex]?.pause();
    
    setState(() {
      _currentIndex = index;
    });

    if (!_controllers.containsKey(index)) {
      final video = widget.videos[index];
      if (video.url.isNotEmpty) {
        final videoUrl = video.url.split("/").last;
        final controller = VideoPlayerController.network(
          "https://3ilmnafi3.digilocx.fr/uploads/$videoUrl",
        );
        _controllers[index] = controller;
        controller.initialize().then((_) {
          if (mounted && _currentIndex == index) {
            setState(() {});
            controller.play();
          }
        });
      }
    } else {
      _controllers[index]?.play();
    }
  }

  Future<void> _loadViewedVideos() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _viewedVideos = prefs.getStringList('viewed_videos')?.toSet() ?? {};
    });
  }

  Future<void> _loadSavedVideos() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String userId = prefs.getString('userId') ?? prefs.getString('loggedID') ?? 'default';
    List<String>? savedList = prefs.getStringList('saved_videos_$userId');
    setState(() {
      _savedVideos = {};
      if (savedList != null) {
        for (String videoId in savedList) {
          _savedVideos[videoId] = true;
        }
      }
    });
  }

  Future<void> _markVideoAsViewed(String videoId) async {
    if (!_viewedVideos.contains(videoId)) {
      _viewedVideos.add(videoId);
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('viewed_videos', _viewedVideos.toList());
    }
  }

  // Nouvelle méthode pour liker/unliker un profil
  Future<void> _toggleProfileLike(int videoIndex) async {
    final video = widget.videos[videoIndex];
    
    // Animation du bouton
    final animationController = _likeAnimations[video.id];
    animationController?.forward().then((_) {
      animationController.reverse();
    });

    try {
      // 🔍 Déterminer l'ID du profil à liker
      String profileId = video.authorId;
      
      // Si authorId est vide, essayer d'utiliser l'uploader ID
      if (profileId.isEmpty || profileId.trim().isEmpty) {
        // Essayer d'extraire l'ID depuis l'uploader
        if (video.uploader.isNotEmpty) {
          profileId = video.uploader['id']?.toString() ?? 
                     video.uploader['_id']?.toString() ?? 
                     (video.uploader['username']?.toString().split(';')[0].replaceAll('/', '') ?? '');
        }
      }

      print('🎯 Video ID: ${video.id}');
      print('🎯 Author ID original: "${video.authorId}"');
      print('🎯 Profile ID utilisé: "$profileId"');
      print('🎯 Uploader data: ${video.uploader}');
      print('🎯 Author name: "${video.authorName}"');

      // Vérifier si on a un ID valide
      if (profileId.isEmpty || profileId.trim().isEmpty) {
        print('❌ Aucun ID de profil valide trouvé');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Impossible d\'identifier le profil du créateur'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
        return;
      }

      Map<String, dynamic> result;
      
      if (video.isAuthorLikedByCurrentUser) {
        result = await ProfileLikeService.unlikeProfile(profileId, currentUserId);
      } else {
        result = await ProfileLikeService.likeProfile(profileId, currentUserId);
      }

      if (result['success']) {
        setState(() {
          // Mise à jour du modèle Video
          widget.videos[videoIndex] = video.copyWith(
            authorLikesCount: result['likesCount'],
            isAuthorLikedByCurrentUser: result['isLiked'],
          );
        });

        // Feedback visuel
        final isSimulated = result['simulated'] == true;
        final simulationIcon = isSimulated ? ' 💫' : '';
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(
                  result['isLiked'] ? Icons.favorite : Icons.favorite_border,
                  color: Colors.white,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    result['isLiked'] 
                      ? '❤️ Vous aimez ${video.authorName}$simulationIcon' 
                      : '💔 Vous n\'aimez plus ${video.authorName}$simulationIcon',
                  ),
                ),
              ],
            ),
            duration: Duration(seconds: 2),
            backgroundColor: result['isLiked'] ? Colors.red : Colors.grey[700],
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.only(bottom: 100, left: 20, right: 20),
          ),
        );
      } else {
        // Afficher l'erreur avec plus d'informations pour le debug
        final errorMessage = result['error']?.toString() ?? 'Erreur inconnue';
        print('❌ Erreur lors du like du profil: $errorMessage');
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Erreur lors du like: $errorMessage'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.only(bottom: 100, left: 20, right: 20),
            duration: Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      // Afficher l'erreur d'exception avec plus de détails
      print('❌ Exception lors du like: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Erreur de connexion: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.only(bottom: 100, left: 20, right: 20),
          duration: Duration(seconds: 4),
        ),
      );
    }
  }

  Future<void> _toggleSave(String videoId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String userId = prefs.getString('userId') ?? prefs.getString('loggedID') ?? 'default';
    List<String> savedList = prefs.getStringList('saved_videos_$userId') ?? [];
    
    setState(() {
      if (_savedVideos[videoId] == true) {
        savedList.remove(videoId);
        _savedVideos[videoId] = false;
      } else {
        savedList.add(videoId);
        _savedVideos[videoId] = true;
      }
    });
    
    await prefs.setStringList('saved_videos_$userId', savedList);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              _savedVideos[videoId] == true ? Icons.bookmark : Icons.bookmark_border,
              color: Colors.white,
            ),
            SizedBox(width: 8),
            Text(_savedVideos[videoId] == true 
              ? 'Vidéo enregistrée !' 
              : 'Vidéo retirée des enregistrements'),
          ],
        ),
        backgroundColor: _savedVideos[videoId] == true ? Color(0xFF1C8B6C) : Colors.grey[700],
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(bottom: 100, left: 20, right: 20),
      ),
    );
  }

  void _shareVideo(String videoTitle, String authorName) {
    Share.share('Découvrez cette vidéo de $authorName: "$videoTitle" sur 3ilm Nafi3 App 📱✨');
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });
    
    if (_showControls) {
      Future.delayed(Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _showControls = false;
          });
        }
      });
    }
  }

  void _startProgressTimer() {
    _progressTimer = Timer.periodic(Duration(milliseconds: 100), (timer) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: PageView.builder(
        controller: _pageController,
        scrollDirection: Axis.vertical,
        onPageChanged: (index) {
          _onPageChanged(index);
          
          // Marquer automatiquement comme vue lors du scroll
          if (index < widget.videos.length) {
            String videoId = widget.videos[index].id;
            _markVideoAsViewed(videoId);
          }
        },
        itemCount: widget.videos.length,
        itemBuilder: (context, index) {
          final video = widget.videos[index];
          final videoId = video.id;
          final isViewed = _viewedVideos.contains(videoId);
          final isSaved = _savedVideos[videoId] ?? false;
          final controller = _controllers[index];

          return Stack(
            children: [
              // Lecteur vidéo
              GestureDetector(
                onTap: _toggleControls,
                child: Container(
                  width: double.infinity,
                  height: double.infinity,
                  color: Colors.grey[900],
                  child: controller != null && controller.value.isInitialized
                    ? VideoPlayer(controller)
                    : Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(color: Colors.white),
                            SizedBox(height: 16),
                            Text(
                              'Chargement...',
                              style: TextStyle(color: Colors.white, fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                ),
              ),

              // Informations du profil créateur en bas à gauche
              Positioned(
                left: 16,
                bottom: 120,
                right: 100,
                child: Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withOpacity(0.8),
                        Colors.transparent,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Profil du créateur
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: Color(0xff345d42),
                            backgroundImage: video.authorAvatar != null 
                              ? NetworkImage(video.authorAvatar!) 
                              : null,
                            child: video.authorAvatar == null 
                              ? Text(
                                  video.authorName.isNotEmpty 
                                    ? video.authorName[0].toUpperCase() 
                                    : '?',
                                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                )
                              : null,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  video.authorName,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  '${video.authorLikesCount} j\'aime${video.authorLikesCount > 1 ? 's' : ''}',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      
                      SizedBox(height: 12),
                      
                      // Titre de la vidéo
                      Text(
                        video.title,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      
                      if (video.description.isNotEmpty) ...[
                        SizedBox(height: 8),
                        Text(
                          video.description,
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // Indicateur "Vu" en haut à droite
              if (isViewed)
                Positioned(
                  top: 50,
                  right: 16,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check, color: Colors.white, size: 16),
                        SizedBox(width: 4),
                        Text('Vu', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),

              // Boutons d'action à droite
              Positioned(
                right: 16,
                bottom: 100,
                child: Column(
                  children: [
                    // Bouton Liker le profil (avec animation)
                    Container(
                      margin: EdgeInsets.only(bottom: 24),
                      child: Column(
                        children: [
                          AnimatedBuilder(
                            animation: _scaleAnimations[video.id] ?? const AlwaysStoppedAnimation(1.0),
                            builder: (context, child) {
                              return Transform.scale(
                                scale: _scaleAnimations[video.id]?.value ?? 1.0,
                                child: GestureDetector(
                                  onTap: () => _toggleProfileLike(index),
                                  child: Container(
                                    padding: EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: video.isAuthorLikedByCurrentUser 
                                        ? Colors.red 
                                        : Colors.white.withOpacity(0.9),
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.3),
                                          blurRadius: 8,
                                          offset: Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Icon(
                                      video.isAuthorLikedByCurrentUser 
                                        ? Icons.favorite 
                                        : Icons.favorite_border,
                                      color: video.isAuthorLikedByCurrentUser 
                                        ? Colors.white 
                                        : Colors.red,
                                      size: 28,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          SizedBox(height: 8),
                          Text(
                            '${video.authorLikesCount}',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            'J\'aime',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Bouton Partager
                    Container(
                      margin: EdgeInsets.only(bottom: 24),
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: () => _shareVideo(video.title, video.authorName),
                            child: Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.9),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 8,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Icon(Icons.share, color: Colors.black54, size: 28),
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Partager',
                            style: TextStyle(color: Colors.white, fontSize: 10),
                          ),
                        ],
                      ),
                    ),

                    // Bouton Enregistrer
                    Container(
                      margin: EdgeInsets.only(bottom: 24),
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: () => _toggleSave(videoId),
                            child: Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.9),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 8,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Icon(
                                isSaved ? Icons.bookmark : Icons.bookmark_border,
                                color: isSaved ? Color(0xFF1C8B6C) : Colors.black54,
                                size: 28,
                              ),
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Enregistrer',
                            style: TextStyle(color: Colors.white, fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Contrôles vidéo (play/pause)
              if (_showControls && controller != null && controller.value.isInitialized)
                Center(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        if (controller.value.isPlaying) {
                          controller.pause();
                        } else {
                          controller.play();
                        }
                      });
                      _toggleControls();
                    },
                    child: Container(
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.7),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
                        color: Colors.white,
                        size: 50,
                      ),
                    ),
                  ),
                ),

              // Barre de progression en bas
              if (_showControls && controller != null && controller.value.isInitialized)
                Positioned(
                  bottom: 60,
                  left: 16,
                  right: 16,
                  child: Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Text(
                          _formatDuration(controller.value.position),
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: VideoProgressIndicator(
                            controller,
                            allowScrubbing: true,
                            colors: VideoProgressColors(
                              playedColor: Colors.red,
                              bufferedColor: Colors.grey,
                              backgroundColor: Colors.white24,
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Text(
                          _formatDuration(controller.value.duration),
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),

              // Bouton retour en haut à gauche
              Positioned(
                top: 40,
                left: 16,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.arrow_back, color: Colors.white, size: 24),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}