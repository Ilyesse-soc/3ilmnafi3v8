/*import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../models/video.dart';
import 'video_scroll_player.dart';


class VideoScrollIntegration extends StatefulWidget {
  /// ID de la vidéo à démarrer (optionnel)
  final String? startVideoId;
  
  /// Liste de vidéos prédéfinie (optionnel)
  final List<Video>? preloadedVideos;
  
  /// ID du thème pour filtrer les vidéos (optionnel)
  final String? themeId;
  
  /// Nom de la sous-catégorie pour filtrer (optionnel)
  final String? subcategory;
  
  /// Titre pour identifier la source (affiché pendant le chargement)
  final String? sourceTitle;

  const VideoScrollIntegration({
    Key? key,
    this.startVideoId,
    this.preloadedVideos,
    this.themeId,
    this.subcategory,
    this.sourceTitle,
  }) : super(key: key);

  /// Factory constructor pour démarrer depuis une vidéo spécifique
  factory VideoScrollIntegration.fromVideo({
    required String videoId,
    List<Video>? playlist,
    String? sourceTitle,
  }) {
    return VideoScrollIntegration(
      startVideoId: videoId,
      preloadedVideos: playlist,
      sourceTitle: sourceTitle,
    );
  }

  /// Factory constructor pour démarrer depuis un thème
  factory VideoScrollIntegration.fromTheme({
    required String themeId,
    String? startVideoId,
    String? sourceTitle,
  }) {
    return VideoScrollIntegration(
      themeId: themeId,
      startVideoId: startVideoId,
      sourceTitle: sourceTitle,
    );
  }

  /// Factory constructor pour démarrer depuis une sous-catégorie
  factory VideoScrollIntegration.fromSubcategory({
    required String themeId,
    required String subcategory,
    String? startVideoId,
    String? sourceTitle,
  }) {
    return VideoScrollIntegration(
      themeId: themeId,
      subcategory: subcategory,
      startVideoId: startVideoId,
      sourceTitle: sourceTitle,
    );
  }

  @override
  State<VideoScrollIntegration> createState() => _VideoScrollIntegrationState();
}

class _VideoScrollIntegrationState extends State<VideoScrollIntegration> {
  List<Video>? _videos;
  bool _isLoading = true;
  String? _errorMessage;
  int _startIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadVideos();
  }

  /// Charge les vidéos selon la source
  Future<void> _loadVideos() async {
    try {
      List<Video> videos;

      if (widget.preloadedVideos != null) {
        // Utiliser les vidéos pré-chargées
        videos = widget.preloadedVideos!;
      } else if (widget.themeId != null) {
        // Charger les vidéos du thème
        videos = await _loadThemeVideos();
      } else {
        // Charger toutes les vidéos validées par défaut
        videos = await _loadAllVideos();
      }

      // Filtrer par sous-catégorie si spécifiée
      if (widget.subcategory != null) {
        videos = videos.where((video) => 
          video.subcategories.contains(widget.subcategory)
        ).toList();
      }

      // Trouver l'index de départ
      if (widget.startVideoId != null) {
        final index = videos.indexWhere((video) => video.id == widget.startVideoId);
        if (index != -1) {
          _startIndex = index;
        }
      }

      if (mounted) {
        setState(() {
          _videos = videos;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Erreur lors du chargement des vidéos: $e';
          _isLoading = false;
        });
      }
    }
  }

  /// Charge les vidéos d'un thème spécifique
  Future<List<Video>> _loadThemeVideos() async {
    try {
      final response = await http.get(
        Uri.parse('https://3ilmnafi3.digilocx.fr/api/videos/isvalid/theme/${widget.themeId}')
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List videosJson = data['videos'] ?? [];
        return videosJson.map((json) => Video.fromJson(json)).toList();
      }
      
      throw Exception('Erreur lors du chargement: ${response.statusCode}');
    } catch (e) {
      throw Exception('Erreur réseau: $e');
    }
  }

  /// Charge toutes les vidéos validées
  Future<List<Video>> _loadAllVideos() async {
    try {
      final response = await http.get(
        Uri.parse('https://3ilmnafi3.digilocx.fr/api/videos/isvalid')
      );
      
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        return data.map((json) => Video.fromJson(json)).toList();
      }
      
      throw Exception('Erreur lors du chargement: ${response.statusCode}');
    } catch (e) {
      throw Exception('Erreur réseau: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildLoadingScreen();
    }

    if (_errorMessage != null) {
      return _buildErrorScreen();
    }

    if (_videos == null || _videos!.isEmpty) {
      return _buildEmptyScreen();
    }

    // Lancer le lecteur vidéo avec scroll
    return VideoScrollPlayer(
      videos: _videos!.map((video) => video.toJson()).toList(),
      initialIndex: _startIndex,
    );
  }

  /// Écran de chargement
  Widget _buildLoadingScreen() {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(
              color: Colors.orange,
              strokeWidth: 3,
            ),
            const SizedBox(height: 24),
            Text(
              'Chargement des vidéos...',
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 16,
              ),
            ),
            if (widget.sourceTitle != null) ...[
              const SizedBox(height: 8),
              Text(
                widget.sourceTitle!,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Écran d'erreur
  Widget _buildErrorScreen() {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                color: Colors.red.shade300,
                size: 64,
              ),
              const SizedBox(height: 24),
              Text(
                'Erreur de chargement',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey.shade700,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Retour'),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _isLoading = true;
                        _errorMessage = null;
                      });
                      _loadVideos();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Écran vide (aucune vidéo)
  Widget _buildEmptyScreen() {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.video_library_outlined,
                color: Colors.white.withOpacity(0.6),
                size: 64,
              ),
              const SizedBox(height: 24),
              Text(
                'Aucune vidéo disponible',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                widget.subcategory != null 
                  ? 'Aucune vidéo trouvée dans cette sous-catégorie.'
                  : 'Aucune vidéo trouvée pour cette sélection.',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                child: const Text('Retour'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}*/




import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import '../models/video.dart';
import '../services/user_service.dart';
import '../widgets/like_button_widget.dart';

class VideoScrollIntegration extends StatefulWidget {
  final String? startVideoId;
  final List<Video>? preloadedVideos;
  final String? themeId;
  final String? subcategory;
  final String? sourceTitle;

  const VideoScrollIntegration({
    Key? key,
    this.startVideoId,
    this.preloadedVideos,
    this.themeId,
    this.subcategory,
    this.sourceTitle,
  }) : super(key: key);

  factory VideoScrollIntegration.fromVideo({
    required String videoId,
    List<Video>? playlist,
    String? sourceTitle,
  }) {
    return VideoScrollIntegration(
      startVideoId: videoId,
      preloadedVideos: playlist,
      sourceTitle: sourceTitle,
    );
  }

  factory VideoScrollIntegration.fromTheme({
    required String themeId,
    String? startVideoId,
    String? sourceTitle,
  }) {
    return VideoScrollIntegration(
      themeId: themeId,
      startVideoId: startVideoId,
      sourceTitle: sourceTitle,
    );
  }

  factory VideoScrollIntegration.fromSubcategory({
    required String themeId,
    required String subcategory,
    String? startVideoId,
    String? sourceTitle,
  }) {
    return VideoScrollIntegration(
      themeId: themeId,
      subcategory: subcategory,
      startVideoId: startVideoId,
      sourceTitle: sourceTitle,
    );
  }

  @override
  State<VideoScrollIntegration> createState() => _VideoScrollIntegrationState();
}

class _VideoScrollIntegrationState extends State<VideoScrollIntegration> {
  List<Video>? _videos;
  bool _isLoading = true;
  String? _errorMessage;
  int _startIndex = 0;
  late PageController _pageController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Initialiser l'utilisateur pour le système de like
    UserService.initializeDemoUser();
    
    _pageController = PageController();
    _loadVideos();
    
    // Mode plein écran
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
  }

  @override
  void dispose() {
    _pageController.dispose();
    // Restaurer l'interface système
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: SystemUiOverlay.values);
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  Future<void> _loadVideos() async {
    try {
      List<Video> videos;

      if (widget.preloadedVideos != null) {
        videos = widget.preloadedVideos!;
      } else if (widget.themeId != null) {
        videos = await _loadThemeVideos();
      } else {
        videos = await _loadAllVideos();
      }

      if (widget.subcategory != null) {
        videos = videos.where((video) => 
          video.subcategories.contains(widget.subcategory)
        ).toList();
      }

      if (widget.startVideoId != null) {
        final index = videos.indexWhere((video) => video.id == widget.startVideoId);
        if (index != -1) {
          _startIndex = index;
          _currentIndex = index;
        }
      }

      if (mounted) {
        setState(() {
          _videos = videos;
          _isLoading = false;
        });

        // Naviguer à l'index de départ
        if (_startIndex > 0) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _pageController.animateToPage(
              _startIndex,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Erreur lors du chargement des vidéos: $e';
          _isLoading = false;
        });
      }
    }
  }

  Future<List<Video>> _loadThemeVideos() async {
    try {
      final response = await http.get(
        Uri.parse('https://3ilmnafi3.digilocx.fr/api/videos/isvalid/theme/${widget.themeId}')
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List videosJson = data['videos'] ?? [];
        return videosJson.map((json) => Video.fromJson(json)).toList();
      }
      
      throw Exception('Erreur lors du chargement: ${response.statusCode}');
    } catch (e) {
      throw Exception('Erreur réseau: $e');
    }
  }

  Future<List<Video>> _loadAllVideos() async {
    try {
      final response = await http.get(
        Uri.parse('https://3ilmnafi3.digilocx.fr/api/videos/isvalid')
      );
      
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        return data.map((json) => Video.fromJson(json)).toList();
      }
      
      throw Exception('Erreur lors du chargement: ${response.statusCode}');
    } catch (e) {
      throw Exception('Erreur réseau: $e');
    }
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildLoadingScreen();
    }

    if (_errorMessage != null) {
      return _buildErrorScreen();
    }

    if (_videos == null || _videos!.isEmpty) {
      return _buildEmptyScreen();
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Lecteur vidéo avec scroll vertical
          PageView.builder(
            controller: _pageController,
            scrollDirection: Axis.vertical,
            onPageChanged: _onPageChanged,
            itemCount: _videos!.length,
            itemBuilder: (context, index) {
              return _buildVideoPlayer(_videos![index]);
            },
          ),

          // Interface overlay
          _buildOverlay(),

          // Bouton de retour
          Positioned(
            top: MediaQuery.of(context).padding.top + 16,
            left: 16,
            child: SafeArea(
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),

          // Titre de la source
          if (widget.sourceTitle != null)
            Positioned(
              top: MediaQuery.of(context).padding.top + 16,
              left: 60,
              right: 16,
              child: SafeArea(
                child: Text(
                  widget.sourceTitle!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildVideoPlayer(Video video) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Image de la vidéo (remplace par ton lecteur vidéo)
          if (video.imageUrl != null && video.imageUrl!.isNotEmpty)
            Image.network(
              video.imageUrl!,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey.shade800,
                  child: const Center(
                    child: Icon(Icons.error, color: Colors.white, size: 48),
                  ),
                );
              },
            )
          else
            Container(
              color: Colors.grey.shade800,
              child: const Center(
                child: Icon(Icons.video_library, color: Colors.white, size: 48),
              ),
            ),

          // Overlay play button
          Center(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.play_arrow,
                color: Colors.white,
                size: 48,
              ),
            ),
          ),

          // Informations de la vidéo en bas
          Positioned(
            bottom: 80,
            left: 16,
            right: 80,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Nom du créateur
                if (video.uploader.isNotEmpty && video.uploader['username'] != null)
                  Text(
                    '@${video.uploader['username']}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                
                const SizedBox(height: 8),
                
                // Titre de la vidéo
                Text(
                  video.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),

                // Sous-catégories
                if (video.subcategories.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: video.subcategories.take(3).map((sub) => 
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          sub,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ).toList(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverlay() {
    if (_videos == null || _videos!.isEmpty) return const SizedBox();

    final currentVideo = _videos![_currentIndex];

    return Positioned(
      right: 16,
      bottom: 80,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // Avatar du créateur
          if (currentVideo.uploader.isNotEmpty)
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: ClipOval(
                child: currentVideo.uploader['image'] != null
                    ? Image.network(
                        currentVideo.uploader['image'],
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey,
                            child: const Icon(Icons.person, color: Colors.white),
                          );
                        },
                      )
                    : Container(
                        color: Colors.grey,
                        child: const Icon(Icons.person, color: Colors.white),
                      ),
              ),
            ),

          const SizedBox(height: 24),

          // Bouton Like avec le système complet
          LikeButton(
            videoId: currentVideo.id,
            userId: UserService.safeUserId,
            initialLikes: currentVideo.likesCount,
            initialIsLiked: currentVideo.likesUsers?.contains(UserService.safeUserId) ?? false,
            onLikeChanged: () {
              print('Like changed for video ${currentVideo.id}');
            },
          ),

          const SizedBox(height: 24),

          // Bouton Commentaires
          Column(
            children: [
              IconButton(
                icon: const Icon(Icons.comment, color: Colors.white, size: 28),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Commentaires à venir')),
                  );
                },
              ),
              const Text(
                '24',
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Bouton Partager
          Column(
            children: [
              IconButton(
                icon: const Icon(Icons.share, color: Colors.white, size: 28),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Partage en cours...')),
                  );
                },
              ),
              const Text(
                'Partager',
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingScreen() {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(
              color: Colors.orange,
              strokeWidth: 3,
            ),
            const SizedBox(height: 24),
            Text(
              'Chargement des vidéos...',
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 16,
              ),
            ),
            if (widget.sourceTitle != null) ...[
              const SizedBox(height: 8),
              Text(
                widget.sourceTitle!,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildErrorScreen() {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                color: Colors.red.shade300,
                size: 64,
              ),
              const SizedBox(height: 24),
              const Text(
                'Erreur de chargement',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey.shade700,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Retour'),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _isLoading = true;
                        _errorMessage = null;
                      });
                      _loadVideos();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyScreen() {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.video_library_outlined,
                color: Colors.white.withOpacity(0.6),
                size: 64,
              ),
              const SizedBox(height: 24),
              const Text(
                'Aucune vidéo disponible',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                widget.subcategory != null 
                  ? 'Aucune vidéo trouvée dans cette sous-catégorie.'
                  : 'Aucune vidéo trouvée pour cette sélection.',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                child: const Text('Retour'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}