import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../models/video.dart';
import 'video_scroll_player.dart';

/// **VideoScrollIntegration** - Intégration du lecteur scroll dans l'app
/// 
/// Cette page sert de pont entre l'application existante et le nouveau
/// lecteur vidéo avec scroll vertical. Elle peut être appelée depuis :
/// - Une vidéo spécifique dans une liste
/// - Une sous-catégorie de vidéos  
/// - Le flux principal de vidéos
/// - La page de recherche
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
      videos: _videos!,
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
}

