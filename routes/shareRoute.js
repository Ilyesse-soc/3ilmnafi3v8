const express = require('express');
const router = express.Router();

/**
 * Route de partage intelligent avec aperçu de vidéo
 * Cette page génère un aperçu avec métadonnées Open Graph
 * et redirige vers l'App Store/Play Store selon le device
 */
router.get('/share', (req, res) => {
    const { v: videoId, title, uploader, video } = req.query;
    
    // Validation des paramètres
    if (!videoId || !title) {
        return res.status(400).send(`
            <!DOCTYPE html>
            <html>
            <head><title>Erreur - 3ilm Nafi3</title></head>
            <body>
                <h1>Lien invalide</h1>
                <p>Ce lien de partage n'est pas valide.</p>
                <a href="https://3ilmnafi3.digilocx.fr">Retour à 3ilm Nafi3</a>
            </body>
            </html>
        `);
    }
    
    // Décode les paramètres URL
    const videoTitle = decodeURIComponent(title);
    const uploaderName = uploader ? decodeURIComponent(uploader) : 'Utilisateur';
    const videoUrl = video ? decodeURIComponent(video) : '';
    
    // URLs des stores (à personnaliser avec vos vraies URLs)
    const appStoreUrl = 'https://apps.apple.com/app/3ilm-nafi3/id123456789';
    const playStoreUrl = 'https://play.google.com/store/apps/details?id=com.example._3ilm_nafi3';
    
    // URL de la thumbnail (fallback si pas de thumbnail spécifique)
    const thumbnailUrl = `https://3ilmnafi3.digilocx.fr/uploads/thumbnails/${videoId}.jpg`;
    const fallbackThumbnail = 'https://3ilmnafi3.digilocx.fr/assets/images/logo.jpg';
    
    // Génération du HTML avec métadonnées complètes
    const html = `
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${videoTitle} - 3ilm Nafi3</title>
    
    <!-- Open Graph pour Facebook/WhatsApp/Telegram -->
    <meta property="og:title" content="${videoTitle}">
    <meta property="og:description" content="🎬 Regardez cette vidéo islamique partagée par ${uploaderName} sur l'app 3ilm Nafi3 📱">
    <meta property="og:image" content="${thumbnailUrl}">
    <meta property="og:image:alt" content="Aperçu de la vidéo: ${videoTitle}">
    <meta property="og:video" content="${videoUrl}">
    <meta property="og:url" content="https://3ilmnafi3.digilocx.fr/share?v=${videoId}">
    <meta property="og:type" content="video.other">
    <meta property="og:site_name" content="3ilm Nafi3 - Savoir Utile">
    <meta property="og:locale" content="fr_FR">
    
    <!-- Twitter Card -->
    <meta name="twitter:card" content="summary_large_image">
    <meta name="twitter:title" content="${videoTitle}">
    <meta name="twitter:description" content="🎬 Regardez sur 3ilm Nafi3 par ${uploaderName} 📱">
    <meta name="twitter:image" content="${thumbnailUrl}">
    <meta name="twitter:site" content="@3ilmNafi3">
    
    <!-- WhatsApp spécifique -->
    <meta property="og:image:width" content="1200">
    <meta property="og:image:height" content="630">
    
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        
        body { 
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Arial, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px;
        }
        
        .container { 
            max-width: 500px; 
            width: 100%;
            background: rgba(255,255,255,0.95);
            border-radius: 20px;
            padding: 30px;
            text-align: center;
            color: #333;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
            backdrop-filter: blur(10px);
        }
        
        .logo {
            width: 80px;
            height: 80px;
            margin: 0 auto 20px;
            background: linear-gradient(135deg, #667eea, #764ba2);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 2.5em;
            box-shadow: 0 10px 30px rgba(0,0,0,0.2);
        }
        
        .video-thumbnail {
            width: 100%;
            max-width: 350px;
            height: 200px;
            object-fit: cover;
            border-radius: 15px;
            margin-bottom: 20px;
            box-shadow: 0 10px 25px rgba(0,0,0,0.2);
        }
        
        h1 { 
            font-size: 1.4em; 
            margin-bottom: 8px;
            color: #2c3e50;
            line-height: 1.3;
        }
        
        .uploader { 
            color: #e67e22; 
            font-weight: 600;
            margin-bottom: 25px;
            font-size: 0.95em;
        }
        
        .download-buttons {
            display: flex;
            gap: 12px;
            justify-content: center;
            flex-wrap: wrap;
            margin: 25px 0;
        }
        
        .btn {
            padding: 12px 20px;
            border-radius: 25px;
            text-decoration: none;
            font-weight: 600;
            font-size: 0.9em;
            transition: all 0.3s ease;
            border: none;
            cursor: pointer;
            min-width: 140px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
        }
        
        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 25px rgba(0,0,0,0.2);
        }
        
        .btn-ios {
            background: linear-gradient(135deg, #007AFF, #5856D6);
            color: white;
        }
        
        .btn-android {
            background: linear-gradient(135deg, #34A853, #0F9D58);
            color: white;
        }
        
        .description {
            margin-top: 20px;
            color: #7f8c8d;
            font-size: 0.85em;
            line-height: 1.5;
        }
        
        .auto-redirect {
            margin-top: 25px;
            padding: 15px;
            background: rgba(52, 152, 219, 0.1);
            border-radius: 10px;
            font-size: 0.8em;
            color: #3498db;
        }
        
        .loading {
            display: inline-block;
            width: 20px;
            height: 20px;
            border: 2px solid #3498db;
            border-radius: 50%;
            border-top-color: transparent;
            animation: spin 1s ease-in-out infinite;
            margin-right: 8px;
        }
        
        @keyframes spin {
            to { transform: rotate(360deg); }
        }
        
        @media (max-width: 480px) {
            .container { 
                padding: 20px; 
                margin: 10px;
            }
            .btn { 
                min-width: 120px; 
                padding: 10px 16px;
                font-size: 0.85em;
            }
            h1 { font-size: 1.2em; }
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="logo">🕌</div>
        
        <img src="${thumbnailUrl}" 
             alt="${videoTitle}" 
             class="video-thumbnail" 
             onerror="this.src='${fallbackThumbnail}'; this.onerror=null;">
        
        <h1>${videoTitle}</h1>
        <div class="uploader">📤 Partagé par ${uploaderName}</div>
        
        <div class="download-buttons">
            <a href="${appStoreUrl}" class="btn btn-ios" onclick="trackClick('ios')">
                📱 App Store
            </a>
            <a href="${playStoreUrl}" class="btn btn-android" onclick="trackClick('android')">
                📱 Google Play
            </a>
        </div>
        
        <div class="description">
            🎬 Découvrez cette vidéo et des centaines d'autres sur l'application 3ilm Nafi3<br>
            🕌 Votre source de contenu islamique éducatif et authentique
        </div>
        
        <div class="auto-redirect" id="autoRedirect" style="display: none;">
            <div class="loading"></div>
            Redirection automatique en cours...
        </div>
    </div>

    <script>
        // Fonction de tracking des clics
        function trackClick(platform) {
            try {
                fetch('/api/share-stats', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({
                        video_id: '${videoId}',
                        platform: platform,
                        action: 'store_click',
                        timestamp: new Date().toISOString()
                    })
                }).catch(() => {}); // Ignore les erreurs silencieusement
            } catch (e) {}
        }
        
        // Détection du device et redirection intelligente
        function detectDeviceAndRedirect() {
            const userAgent = navigator.userAgent.toLowerCase();
            const isMobile = /android|iphone|ipad|ipod|blackberry|iemobile|opera mini/.test(userAgent);
            
            if (!isMobile) return; // Pas de redirection sur desktop
            
            // Afficher le message de redirection
            document.getElementById('autoRedirect').style.display = 'block';
            
            let redirectUrl;
            let deepLink;
            
            if (/iphone|ipad|ipod/.test(userAgent)) {
                // iOS
                redirectUrl = '${appStoreUrl}';
                deepLink = '3ilmnafi3://video/${videoId}';
                trackClick('ios_auto');
            } else if (/android/.test(userAgent)) {
                // Android  
                redirectUrl = '${playStoreUrl}';
                deepLink = '3ilmnafi3://video/${videoId}';
                trackClick('android_auto');
            } else {
                return; // Autre mobile OS
            }
            
            // Tentative d'ouverture de l'app en premier
            const startTime = Date.now();
            window.location.href = deepLink;
            
            // Si l'app ne s'ouvre pas dans 2.5 secondes, rediriger vers le store
            setTimeout(() => {
                // Vérifier si l'utilisateur est toujours sur la page
                if (Date.now() - startTime < 3000) {
                    window.location.href = redirectUrl;
                }
            }, 2500);
        }
        
        // Lancer la détection après 3 secondes pour laisser le temps de voir l'aperçu
        setTimeout(detectDeviceAndRedirect, 3000);
        
        // Preload des images pour améliorer l'expérience
        window.addEventListener('load', () => {
            const img = new Image();
            img.src = '${thumbnailUrl}';
        });
    </script>
</body>
</html>
    `;
    
    // Log de la requête de partage
    console.log(`📱 Partage de vidéo: ${videoId} - "${videoTitle}" par ${uploaderName}`);
    
    res.send(html);
});

/**
 * Route pour les statistiques de partage (optionnelle)
 */
router.post('/api/share-stats', (req, res) => {
    const { video_id, platform, action, timestamp } = req.body;
    
    // Ici vous pouvez enregistrer les stats en base de données
    console.log(`📊 Stats partage: Video ${video_id}, Platform: ${platform}, Action: ${action}`);
    
    res.status(200).json({ success: true });
});

module.exports = router;