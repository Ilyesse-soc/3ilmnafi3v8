import 'package:flutter/material.dart';

import '../services/deep_link_service.dart';

class ShareButtonRow extends StatelessWidget {
  final String videoId;
  final String videoTitle;
  final String videoUrl;
  final String uploaderName;

  ShareButtonRow({
    required this.videoId,
    required this.videoTitle, 
    required this.videoUrl,
    required this.uploaderName,
  });

  void _share(BuildContext context, String platform) async {
    // Utilise le nouveau service de deep linking
    await DeepLinkService.shareVideo(
      videoId: videoId,
      videoTitle: videoTitle,
      videoUrl: videoUrl,
      uploaderName: uploaderName,
      platform: platform,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: Duration(milliseconds: 300),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildButton(context, 'WhatsApp', Icons.chat, Colors.green, 'whatsapp'),
          _buildButton(context, 'Instagram', Icons.camera_alt, Colors.purple, 'instagram'),
          _buildButton(context, 'Facebook', Icons.facebook, Colors.blue, 'facebook'),
          _buildButton(context, 'Twitter', Icons.share, Colors.lightBlue, 'twitter'),
          _buildButton(context, 'Telegram', Icons.send, Colors.blueAccent, 'telegram'),
        ],
      ),
    );
  }

  Widget _buildButton(BuildContext context, String label, IconData icon, Color color, String platform) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6.0),
      child: GestureDetector(
        onTap: () => _share(context, platform),
        child: Column(
          children: [
            AnimatedContainer(
              duration: Duration(milliseconds: 200),
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.8),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.3),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            SizedBox(height: 4),
            Text(
              label, 
              style: TextStyle(
                fontSize: 10, 
                fontWeight: FontWeight.w500,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
