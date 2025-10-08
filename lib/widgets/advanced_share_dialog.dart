import 'package:flutter/material.dart';

import '../services/deep_link_service.dart';

class AdvancedShareDialog extends StatelessWidget {
  final String videoId;
  final String videoTitle;
  final String videoUrl;
  final String uploaderName;

  const AdvancedShareDialog({
    Key? key,
    required this.videoId,
    required this.videoTitle,
    required this.videoUrl,
    required this.uploaderName,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: Colors.transparent,
      child: Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF667eea),
              Color(0xFF764ba2),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 20,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.share, color: Colors.white, size: 24),
                ),
                SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Partager cette vidéo',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Choisissez une plateforme',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close, color: Colors.white70),
                ),
              ],
            ),
            
            SizedBox(height: 25),
            
            // Video Info
            Container(
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.play_arrow, color: Colors.white, size: 30),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          videoTitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Par $uploaderName',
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
            ),
            
            SizedBox(height: 25),
            
            // Share Options
            Column(
              children: [
                // Première ligne
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildShareOption(
                      context,
                      'WhatsApp', 
                      Icons.chat, 
                      Color(0xFF25D366),
                      'whatsapp',
                    ),
                    _buildShareOption(
                      context,
                      'Instagram', 
                      Icons.camera_alt, 
                      Color(0xFFE4405F),
                      'instagram',
                    ),
                    _buildShareOption(
                      context,
                      'Facebook', 
                      Icons.facebook, 
                      Color(0xFF1877F2),
                      'facebook',
                    ),
                  ],
                ),
                SizedBox(height: 20),
                // Deuxième ligne  
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildShareOption(
                      context,
                      'Twitter', 
                      Icons.alternate_email, 
                      Color(0xFF1DA1F2),
                      'twitter',
                    ),
                    _buildShareOption(
                      context,
                      'Telegram', 
                      Icons.send, 
                      Color(0xFF0088CC),
                      'telegram',
                    ),
                    _buildShareOption(
                      context,
                      'Autre', 
                      Icons.more_horiz, 
                      Colors.grey[600]!,
                      'general',
                    ),
                  ],
                ),
              ],
            ),
            
            SizedBox(height: 20),
            
            // Info intelligente
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.smart_toy, color: Colors.orange, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Partage intelligent : lien avec aperçu qui redirige vers l\'app',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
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

  Widget _buildShareOption(
    BuildContext context,
    String label, 
    IconData icon, 
    Color color, 
    String platform,
  ) {
    return GestureDetector(
      onTap: () async {
        // Fermer le dialog avec une animation
        Navigator.of(context).pop();
        
        // Petite pause pour l'animation
        await Future.delayed(Duration(milliseconds: 200));
        
        // Partager avec le service intelligent
        await DeepLinkService.shareVideo(
          videoId: videoId,
          videoTitle: videoTitle,
          videoUrl: videoUrl,
          uploaderName: uploaderName,
          platform: platform,
        );
        
        // Feedback visuel
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('📱 Lien partagé vers $label'),
              backgroundColor: color,
              duration: Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          );
        }
      },
      child: Container(
        width: 70,
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.4),
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 26),
            ),
            SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Fonction helper pour afficher le dialog
void showAdvancedShareDialog(
  BuildContext context, {
  required String videoId,
  required String videoTitle,
  required String videoUrl,
  required String uploaderName,
}) {
  showDialog(
    context: context,
    barrierDismissible: true,
    builder: (context) => AdvancedShareDialog(
      videoId: videoId,
      videoTitle: videoTitle,
      videoUrl: videoUrl,
      uploaderName: uploaderName,
    ),
  );
}