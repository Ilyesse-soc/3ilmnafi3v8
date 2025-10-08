import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:share_plus/share_plus.dart';

class DeepLinkService {
  // URLs des stores
  static const String appStoreUrl = 'https://apps.apple.com/app/3ilm-nafi3/id123456789'; // À remplacer par votre vraie URL
  static const String playStoreUrl = 'https://play.google.com/store/apps/details?id=com.example._3ilm_nafi3'; // À remplacer par votre vraie URL
  
  // URL de votre domaine pour les liens de partage
  static const String baseShareUrl = 'https://3ilmnafi3.digilocx.fr';
  
  /// Génère un lien de partage intelligent qui redirige vers l'app ou les stores
  static String generateSmartLink(String videoId, String videoTitle, String videoUrl, String uploaderName) {
    // Encode les paramètres pour l'URL
    final encodedTitle = Uri.encodeComponent(videoTitle);
    final encodedUploader = Uri.encodeComponent(uploaderName);
    final encodedVideoUrl = Uri.encodeComponent(videoUrl);
    
    // Génère un lien vers votre page de redirection avec les métadonnées
    return '$baseShareUrl/share?v=$videoId&title=$encodedTitle&uploader=$encodedUploader&video=$encodedVideoUrl';
  }
  
  /// Génère le message de partage personnalisé selon la plateforme
  static String generateShareMessage(String platform, String videoTitle, String uploaderName, String smartLink) {
    switch (platform.toLowerCase()) {
      case 'whatsapp':
        return '''🎬 *$videoTitle*
        
📱 Regarde cette vidéo islamique sur 3ilm Nafi3 !
👤 Par $uploaderName

🔗 $smartLink

📲 Télécharge l'app pour plus de contenu !''';

      case 'instagram':
        return '''🎬 $videoTitle
        
📱 Nouvelle vidéo sur 3ilm Nafi3 par $uploaderName
        
$smartLink
        
#Islam #3ilmNafi3 #VideoIslamique''';

      case 'facebook':
        return '''🎬 $videoTitle

📱 Découvre cette vidéo inspirante sur l'app 3ilm Nafi3 !
👤 Partagée par $uploaderName

$smartLink

Télécharge l'application pour accéder à toute notre bibliothèque de contenu islamique ! 🕌''';

      case 'twitter':
        return '''🎬 $videoTitle
        
📱 Regarde sur @3ilmNafi3 par $uploaderName
        
$smartLink
        
#Islam #3ilmNafi3''';

      case 'telegram':
        return '''🎬 **$videoTitle**
        
📱 Nouvelle vidéo sur 3ilm Nafi3
👤 Par: $uploaderName

🔗 $smartLink

📲 Télécharge l'app pour plus de contenu islamique !''';

      default:
        return '''🎬 $videoTitle
        
📱 Regarde cette vidéo sur l'app 3ilm Nafi3 !
👤 Par $uploaderName

$smartLink

Télécharge l'app pour découvrir plus de contenu islamique !''';
    }
  }
  
  /// Partage une vidéo avec un lien intelligent selon la plateforme
  static Future<void> shareVideo({
    required String videoId,
    required String videoTitle, 
    required String videoUrl,
    required String uploaderName,
    String platform = 'general',
  }) async {
    try {
      // Génère le lien intelligent
      final smartLink = generateSmartLink(videoId, videoTitle, videoUrl, uploaderName);
      
      // Génère le message personnalisé
      final message = generateShareMessage(platform, videoTitle, uploaderName, smartLink);
      
      // Partage le contenu
      await Share.share(
        message,
        subject: '🎬 $videoTitle - 3ilm Nafi3',
      );
      
      // Optionnel : Enregistrer les statistiques de partage
      await _logShareEvent(videoId, platform);
      
    } catch (e) {
      print('Erreur lors du partage: $e');
      // Fallback vers le partage basique
      await Share.share('🎬 $videoTitle\n📱 Regarde sur 3ilm Nafi3 : $videoUrl');
    }
  }
  
  /// Enregistre les statistiques de partage (optionnel)
  static Future<void> _logShareEvent(String videoId, String platform) async {
    try {
      await http.post(
        Uri.parse('https://3ilmnafi3.digilocx.fr/api/share-stats'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'video_id': videoId,
          'platform': platform,
          'timestamp': DateTime.now().toIso8601String(),
        }),
      );
    } catch (e) {
      // Ignore silently - stats are not critical
      print('Erreur stats de partage: $e');
    }
  }
  
  /// Génère le contenu HTML pour la page de redirection avec aperçu
  static String generatePreviewPageHtml({
    required String videoId,
    required String videoTitle,
    required String videoUrl, 
    required String uploaderName,
    String? thumbnailUrl,
  }) {
    final thumbnail = thumbnailUrl ?? '$baseShareUrl/uploads/thumbnails/$videoId.jpg';
    
    return '''
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>$videoTitle - 3ilm Nafi3</title>
    
    <!-- Open Graph pour Facebook/WhatsApp -->
    <meta property="og:title" content="$videoTitle">
    <meta property="og:description" content="Regardez cette vidéo islamique partagée par $uploaderName sur 3ilm Nafi3">
    <meta property="og:image" content="$thumbnail">
    <meta property="og:video" content="$videoUrl">
    <meta property="og:url" content="$baseShareUrl/share?v=$videoId">
    <meta property="og:type" content="video.other">
    <meta property="og:site_name" content="3ilm Nafi3">
    
    <!-- Twitter Card -->
    <meta name="twitter:card" content="player">
    <meta name="twitter:title" content="$videoTitle">
    <meta name="twitter:description" content="Regardez sur 3ilm Nafi3 par $uploaderName">
    <meta name="twitter:image" content="$thumbnail">
    <meta name="twitter:player" content="$videoUrl">
    <meta name="twitter:player:width" content="640">
    <meta name="twitter:player:height" content="360">
    
    <style>
        body { 
            font-family: Arial, sans-serif; 
            margin: 0; 
            padding: 20px; 
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            text-align: center;
            min-height: 100vh;
            display: flex;
            flex-direction: column;
            justify-content: center;
            align-items: center;
        }
        .container { 
            max-width: 600px; 
            background: rgba(255,255,255,0.1);
            border-radius: 20px;
            padding: 30px;
            backdrop-filter: blur(10px);
        }
        .video-thumbnail {
            width: 100%;
            max-width: 400px;
            height: 225px;
            object-fit: cover;
            border-radius: 15px;
            margin-bottom: 20px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.3);
        }
        h1 { 
            font-size: 1.8em; 
            margin-bottom: 10px;
            text-shadow: 2px 2px 4px rgba(0,0,0,0.5);
        }
        .uploader { 
            color: #ffeb3b; 
            font-weight: bold;
            margin-bottom: 20px;
        }
        .download-buttons {
            display: flex;
            gap: 15px;
            justify-content: center;
            flex-wrap: wrap;
            margin: 30px 0;
        }
        .btn {
            padding: 15px 25px;
            border-radius: 30px;
            text-decoration: none;
            font-weight: bold;
            transition: transform 0.3s ease;
            box-shadow: 0 5px 15px rgba(0,0,0,0.2);
        }
        .btn:hover {
            transform: translateY(-3px);
        }
        .btn-ios {
            background: linear-gradient(45deg, #007AFF, #34AADC);
            color: white;
        }
        .btn-android {
            background: linear-gradient(45deg, #01875f, #4CAF50);
            color: white;
        }
        .description {
            margin-top: 20px;
            opacity: 0.8;
            font-size: 0.9em;
        }
        .logo {
            width: 80px;
            height: 80px;
            margin: 0 auto 20px;
            background: rgba(255,255,255,0.2);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 2em;
        }
    </style>
    
    <script>
        // Détection du device et redirection automatique
        function detectAndRedirect() {
            const userAgent = navigator.userAgent || navigator.vendor || window.opera;
            
            // Détection iOS
            if (/iPad|iPhone|iPod/.test(userAgent) && !window.MSStream) {
                // Essayer d'ouvrir l'app d'abord
                setTimeout(() => {
                    window.location.href = "$appStoreUrl";
                }, 2000);
                // Tentative d'ouverture de l'app avec deep link
                window.location.href = "3ilmnafi3://video/$videoId";
            }
            // Détection Android
            else if (/android/i.test(userAgent)) {
                // Essayer d'ouvrir l'app d'abord
                setTimeout(() => {
                    window.location.href = "$playStoreUrl";
                }, 2000);
                // Tentative d'ouverture de l'app avec deep link
                window.location.href = "3ilmnafi3://video/$videoId";
            }
            // Desktop ou autres - afficher les options
        }
        
        // Auto-redirect après 5 secondes si mobile
        setTimeout(() => {
            if (window.innerWidth <= 768) {
                detectAndRedirect();
            }
        }, 5000);
    </script>
</head>
<body>
    <div class="container">
        <div class="logo">🕌</div>
        
        <img src="$thumbnail" alt="$videoTitle" class="video-thumbnail" onerror="this.src='data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iNDAwIiBoZWlnaHQ9IjIyNSIgdmlld0JveD0iMCAwIDQwMCAyMjUiIGZpbGw9Im5vbmUiIHhtbG5zPSJodHRwOi8vd3d3LnczLm9yZy8yMDAwL3N2ZyI+CjxyZWN0IHdpZHRoPSI0MDAiIGhlaWdodD0iMjI1IiBmaWxsPSIjNjY3ZWVhIi8+Cjx0ZXh0IHg9IjIwMCIgeT0iMTEyIiBmaWxsPSJ3aGl0ZSIgZm9udC1zaXplPSIyNCIgdGV4dC1hbmNob3I9Im1pZGRsZSIgZG9taW5hbnQtYmFzZWxpbmU9Im1pZGRsZSI+VmlkZW8gSXNsYW1pcXVlPC90ZXh0Pgo8L3N2Zz4K'">
        
        <h1>$videoTitle</h1>
        <div class="uploader">📤 Par: $uploaderName</div>
        
        <div class="download-buttons">
            <a href="$appStoreUrl" class="btn btn-ios">
                📱 Télécharger sur iOS
            </a>
            <a href="$playStoreUrl" class="btn btn-android">
                📱 Télécharger sur Android  
            </a>
        </div>
        
        <div class="description">
            📺 Découvrez cette vidéo et bien d'autres sur l'application 3ilm Nafi3 !<br>
            🕌 Votre source de contenu islamique éducatif
        </div>
        
        <p style="margin-top: 30px; opacity: 0.6; font-size: 0.8em;">
            Si l'application ne s'ouvre pas automatiquement, utilisez les boutons ci-dessus
        </p>
    </div>
</body>
</html>
    ''';
  }
}