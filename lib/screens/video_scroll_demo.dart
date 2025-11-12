import 'package:flutter/material.dart';

import '../models/video.dart';
import 'video_scroll_integration.dart';

/// **VideoScrollDemo** - Démo pour tester le système de scroll vidéo
/// 
/// Cette page sert à tester et démontrer le nouveau système de scroll
/// vidéo avec des exemples concrets.
class VideoScrollDemo extends StatelessWidget {
  const VideoScrollDemo({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Démo Scroll Vidéo'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Titre
            Text(
              'Nouveau système de scroll vidéo',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 8),
            
            Text(
              'Scrollez verticalement entre les vidéos comme TikTok/Instagram Reels',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 32),

            // Fonctionnalités
            _buildFeatureCard(
              icon: Icons.swipe_vertical,
              title: 'Scroll vertical fluide',
              description: 'Passez d\'une vidéo à l\'autre en glissant',
            ),

            const SizedBox(height: 16),

            _buildFeatureCard(
              icon: Icons.linear_scale,
              title: 'Barre de progression interactive',
              description: 'Naviguez dans chaque vidéo avec la barre de progression',
            ),

            const SizedBox(height: 16),

            _buildFeatureCard(
              icon: Icons.play_circle_fill,
              title: 'Contrôles intuitifs',
              description: 'Play/pause, volume, temps - tout à portée de main',
            ),

            const SizedBox(height: 32),

            // Boutons de test
            _buildTestButton(
              context,
              title: 'Tester avec toutes les vidéos',
              subtitle: 'Charge toutes les vidéos validées',
              icon: Icons.video_library,
              onTap: () => _launchAllVideos(context),
            ),

            const SizedBox(height: 16),

            _buildTestButton(
              context,
              title: 'Tester avec un thème',
              subtitle: 'Exemple : vidéos du Tawhid',
              icon: Icons.topic,
              onTap: () => _launchThemeVideos(context),
            ),

            const SizedBox(height: 16),

            _buildTestButton(
              context,
              title: 'Tester avec des vidéos factices',
              subtitle: 'Pour démonstration sans connexion',
              icon: Icons.psychology,
              onTap: () => _launchDemoVideos(context),
            ),

            const Spacer(),

            // Note technique
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue.shade600, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Note technique',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '• Préchargement intelligent des vidéos adjacentes\n'
                    '• Gestion mémoire optimisée\n'
                    '• Lecture automatique de la vidéo visible\n'
                    '• Interface responsive et fluide',
                    style: TextStyle(
                      color: Colors.blue.shade700,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: Colors.orange.shade600,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTestButton(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      borderRadius: BorderRadius.circular(12),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.orange.shade200),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: Colors.orange.shade600,
                size: 28,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                color: Colors.orange.shade400,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Lance le lecteur avec toutes les vidéos
  void _launchAllVideos(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VideoScrollIntegration(
          sourceTitle: 'Toutes les vidéos validées',
        ),
      ),
    );
  }

  /// Lance le lecteur avec les vidéos d'un thème
  void _launchThemeVideos(BuildContext context) {
    // Exemple avec un ID de thème (remplacez par un vrai ID)
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VideoScrollIntegration.fromTheme(
          themeId: 'tawhid_theme_id', // Remplacer par un vrai ID
          sourceTitle: 'Vidéos du Tawhid',
        ),
      ),
    );
  }

  /// Lance le lecteur avec des vidéos de démonstration
  void _launchDemoVideos(BuildContext context) {
    // Créer des vidéos factices pour la démo
    final demoVideos = _createDemoVideos();
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VideoScrollIntegration.fromVideo(
          videoId: demoVideos.first.id,
          playlist: demoVideos,
          sourceTitle: 'Vidéos de démonstration',
        ),
      ),
    );
  }

  /// Crée des vidéos factices pour la démonstration
  List<Video> _createDemoVideos() {
    return [
      Video(
        id: 'demo_1',
        title: 'Introduction au Tawhid',
        description: 'Une introduction complète au concept du Tawhid.',
        imageUrl: 'https://via.placeholder.com/300x400?text=Video+1',
        videoUrl: 'uploads/demo_video_1.mp4',
        url: 'uploads/demo_video_1.mp4',
        themeId: 'tawhid_theme_id',
        createdAt: DateTime(2023, 1, 1),
        authorId: 'demo_uploader_1',
        authorName: 'Cheikh Ahmed',
        uploader: {
          'id': 'demo_uploader_1',
          'username': 'Cheikh Ahmed',
          'image': 'https://via.placeholder.com/100x100?text=Avatar+1',
        },
        likesCount: 125,
        isValid: true,
        subcategories: ['Bases de la foi'],
        themes: [{'name': 'Tawhid'}],
        ref: 'demo_ref_1',
      ),
      Video(
        id: 'demo_2',
        title: 'Les piliers de l\'Islam',
        description: 'Présentation des cinq piliers fondamentaux de l\'Islam.',
        imageUrl: 'https://via.placeholder.com/300x400?text=Video+2',
        videoUrl: 'uploads/demo_video_2.mp4',
        url: 'uploads/demo_video_2.mp4',
        themeId: 'fiqh_theme_id',
        createdAt: DateTime(2023, 2, 1),
        authorId: 'demo_uploader_2',
        authorName: 'Cheikh Omar',
        uploader: {
          'id': 'demo_uploader_2',
          'username': 'Cheikh Omar',
          'image': 'https://via.placeholder.com/100x100?text=Avatar+2',
        },
        likesCount: 89,
        isValid: true,
        subcategories: ['Pratique religieuse'],
        themes: [{'name': 'Fiqh'}],
        ref: 'demo_ref_2',
      ),
      Video(
        id: 'demo_3',
        title: 'L\'importance de la prière',
        description: 'Pourquoi la prière est essentielle dans la vie du musulman.',
        imageUrl: 'https://via.placeholder.com/300x400?text=Video+3',
        videoUrl: 'uploads/demo_video_3.mp4',
        url: 'uploads/demo_video_3.mp4',
        themeId: 'fiqh_theme_id',
        createdAt: DateTime(2023, 3, 1),
        authorId: 'demo_uploader_3',
        authorName: 'Cheikh Youssef',
        uploader: {
          'id': 'demo_uploader_3',
          'username': 'Cheikh Youssef',
          'image': 'https://via.placeholder.com/100x100?text=Avatar+3',
        },
        likesCount: 203,
        isValid: true,
        subcategories: ['Salat'],
        themes: [{'name': 'Fiqh'}],
        ref: 'demo_ref_3',
      ),
    ];
  }
}

/// Fonction utilitaire pour intégrer facilement dans d'autres pages
class VideoScrollLauncher {
  /// Lance le lecteur depuis une vidéo spécifique
  static void launchFromVideo(
    BuildContext context, {
    required Video video,
    List<Video>? playlist,
    String? sourceTitle,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VideoScrollIntegration.fromVideo(
          videoId: video.id,
          playlist: playlist ?? [video],
          sourceTitle: sourceTitle ?? video.title,
        ),
      ),
    );
  }

  /// Lance le lecteur depuis une liste de vidéos
  static void launchFromVideoList(
    BuildContext context, {
    required List<Video> videos,
    int startIndex = 0,
    String? sourceTitle,
  }) {
    if (videos.isEmpty) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VideoScrollIntegration.fromVideo(
          videoId: videos[startIndex].id,
          playlist: videos,
          sourceTitle: sourceTitle,
        ),
      ),
    );
  }

  /// Lance le lecteur depuis un thème
  static void launchFromTheme(
    BuildContext context, {
    required String themeId,
    String? startVideoId,
    String? sourceTitle,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VideoScrollIntegration.fromTheme(
          themeId: themeId,
          startVideoId: startVideoId,
          sourceTitle: sourceTitle,
        ),
      ),
    );
  }

  /// Lance le lecteur depuis une sous-catégorie
  static void launchFromSubcategory(
    BuildContext context, {
    required String themeId,
    required String subcategory,
    String? startVideoId,
    String? sourceTitle,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VideoScrollIntegration.fromSubcategory(
          themeId: themeId,
          subcategory: subcategory,
          startVideoId: startVideoId,
          sourceTitle: sourceTitle,
        ),
      ),
    );
  }
}