import 'package:flutter/material.dart';

import '../screens/video_scroll_demo.dart';

/// **NavigationHelper** - Fonctions utilitaires pour intégrer le scroll vidéo
/// 
/// Ces fonctions permettent d'ajouter facilement le nouveau système de scroll
/// dans n'importe quelle page de l'application.
class NavigationHelper {
  
  /// Ajoute un FloatingActionButton pour le mode scroll dans une page
  static Widget buildScrollFAB(BuildContext context, {
    required VoidCallback onPressed,
    String tooltip = 'Mode Scroll Vidéo',
  }) {
    return FloatingActionButton(
      onPressed: onPressed,
      backgroundColor: Colors.orange,
      foregroundColor: Colors.white,
      tooltip: tooltip,
      child: Icon(Icons.swipe_vertical),
    );
  }

  /// Ajoute un bouton dans un AppBar pour le mode scroll
  static Widget buildScrollAppBarButton(BuildContext context, {
    required VoidCallback onPressed,
    String tooltip = 'Mode Scroll',
  }) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(Icons.swipe_vertical),
      tooltip: tooltip,
    );
  }

  /// Ajoute une option dans un menu pour le mode scroll
  static PopupMenuEntry<String> buildScrollMenuItem() {
    return PopupMenuItem<String>(
      value: 'scroll_mode',
      child: Row(
        children: [
          Icon(Icons.swipe_vertical, color: Colors.orange),
          SizedBox(width: 12),
          Text('Mode Scroll'),
        ],
      ),
    );
  }

  /// Navigue vers la page de démonstration
  static void openScrollDemo(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VideoScrollDemo(),
      ),
    );
  }

  /// Affiche une SnackBar d'information sur le nouveau système
  static void showScrollInfo(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.info_outline, color: Colors.white),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Nouveau ! Scroll vertical entre vidéos comme TikTok',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.orange,
        action: SnackBarAction(
          label: 'Essayer',
          textColor: Colors.white,
          onPressed: () => openScrollDemo(context),
        ),
        duration: Duration(seconds: 4),
      ),
    );
  }

  /// Crée un bouton stylé pour promouvoir le mode scroll
  static Widget buildPromotionButton(BuildContext context, {
    required VoidCallback onPressed,
    String title = 'Nouveau ! Mode Scroll Vidéo',
    String subtitle = 'Comme TikTok - Scroll entre les vidéos',
  }) {
    return Container(
      margin: EdgeInsets.all(16),
      child: Material(
        borderRadius: BorderRadius.circular(16),
        elevation: 4,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onPressed,
          child: Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                colors: [
                  Colors.orange.shade300,
                  Colors.orange.shade500,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.swipe_vertical,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.white,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Créer un badge "NOUVEAU" pour les fonctionnalités
  static Widget buildNewBadge() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.red,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        'NOUVEAU',
        style: TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}