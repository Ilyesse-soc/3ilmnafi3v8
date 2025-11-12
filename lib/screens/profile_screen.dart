// profile_screen.dart

import 'dart:convert';

import 'package:_3ilm_nafi3/constants.dart'; // expose `green`
import 'package:_3ilm_nafi3/models/user.dart';
import 'package:_3ilm_nafi3/screens/friends_page.dart';
import 'package:_3ilm_nafi3/screens/myvideos.dart';
import 'package:_3ilm_nafi3/screens/splash_screen.dart';
import 'package:_3ilm_nafi3/screens/upload_page_v2.dart';
import 'package:_3ilm_nafi3/widgets/robust_profile_image.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/diagnostic_service.dart';
import 'saved_videos_page.dart';

// -------------------- Modèle Palier --------------------
class Palier {
  final int seuil;
  final String nomAr;
  final String nomFr;
  final String desc;
  Palier(this.seuil, this.nomAr, this.nomFr, this.desc);
}

final List<Palier> paliers = [
  Palier(1, 'المُبتدئ (Al-Mubtadi)', "Le Débutant", "Il commence à partager humblement"),
  Palier(30, 'الطَّالِب (Aṭ-Ṭālib)', 'L’Étudiant', 'Il entre sur le chemin de la science'),
  Palier(50, 'المُتَعَلِّم (Al-Mutaʿallim)', 'L’Apprenant appliqué', 'Il progresse et s’implique dans l’apprentissage'),
  Palier(70, 'السَّامِع (As-Sāmiʿ)', 'L’Auditeur attentif', 'Il écoute avec soin et réflexion'),
  Palier(100, 'المُتَفَقِّه (Al-Mutafaqqih)', 'L’Initié au fiqh', 'Il commence à comprendre les règles de la religion'),
  Palier(150, 'المُتَذَكِّر (Al-Mutadhakkir)', 'Le Rappelé', 'Il médite et applique ce qu’il a appris'),
  Palier(200, 'المُوَحِّد (Al-Muwaḥḥid)', 'Le Monothéiste', 'Il renforce son tawḥīd et s’enracine dans l’unicité d’Allah'),
  Palier(250, 'المُتَّبِع (Al-Mutābiʿ)', 'Le Suiveur de la Sunnah', 'Il imite le Prophète ﷺ dans ses actes'),
  Palier(300, 'الحَرِيص على السُّنَّة', 'Le Soucieux de la Sunnah', 'Il veille scrupuleusement à la suivre'),
  Palier(350, 'المُجْتَهِد (Al-Mujtahid)', 'L’Assidu', 'Il persévère avec sérieux et régularité'),
  Palier(400, 'الصَّابِر (Aṣ-Ṣābir)', 'Le Patient', 'Il supporte les épreuves sur le chemin d’Allah'),
  Palier(450, 'المُتَقَدِّم (Al-Mutaqaddim)', 'Le Progressant', 'Il avance avec constance vers la science'),
  Palier(500, 'الثَّابِت (Ath-Thābit)', 'Le Ferme', 'Il reste droit et solide sur la vérité'),
  Palier(550, 'النَّاصِح (An-Nāṣiḥ)', 'Le Conseiller sincère', 'Il conseille avec loyauté et bienveillance'),
  Palier(600, 'المُعِين على الخير', 'L’Aide dans le bien', 'Il soutient et encourage les autres dans le bien'),
  Palier(650, 'نَاشِر السُّنَّة', 'Le Diffuseur de la Sunnah', 'Il la transmet avec clarté et loyauté'),
  Palier(700, 'الدَّاعِي إلى الحق', 'L’Appelant à la vérité', 'Il invite à l’Islam authentique'),
  Palier(750, 'المُثَبِّت (Al-Muthabbit)', 'L’Affermisseur', 'Il renforce les autres dans leur engagement'),
  Palier(800, 'المُنَاضِل عن السُّنَّة', 'Le Défenseur de la Sunnah', 'Il la protège contre les innovations et les doutes'),
  Palier(850, 'المُقْبِل على العِلْم', 'Tourné vers la science', 'Il donne la priorité à l’apprentissage'),
  Palier(900, 'المَنْشُور بالخير', 'Répandu par le bien', 'Connu pour sa piété et sa droiture'),
  Palier(950, 'الغَالِب بالحق', 'Victorieux par la vérité', 'Il triomphe par la science et la piété'),
  Palier(1000, 'صَاحِب السُّنَّة', 'Le Compagnon de la Sunnah', 'Il s’y attache fermement et constamment'),
  Palier(1100, 'نُور السُّنَّة', 'La Lumière de la Sunnah', 'Exemple rayonnant pour les autres'),
  Palier(1500, 'عُرْوَة السُّنَّة الوُثْقَى', 'Le Pilier inébranlable', 'Niveau ultime, solide et ferme sur la voie prophétique'),
];

// -------------------- API helpers --------------------
Future<User?> fetchUserData() async {
  final prefs = await SharedPreferences.getInstance();
  final userID = prefs.getString("loggedID");
  final url = Uri.parse('https://3ilmnafi3.digilocx.fr/api/users/$userID');
  final res = await http.get(url);
  if (res.statusCode == 200) return User.fromJson(json.decode(res.body));
  throw Exception('Failed to load user data');
}

Future<Map<String, int>> fetchUserStats() async {
  final prefs = await SharedPreferences.getInstance();
  final userID = prefs.getString("loggedID");
  
  try {
    // Récupérer les stats personnalisées de cet utilisateur spécifique
    Map<String, int> personalStats = {
      'likes': 0, 
      'followers': 0, 
      'following': 0, 
      'videos': 0,
      'viewed_videos': 0,
      'saved_videos': 0,
      'shared_videos': 0
    };
    
    // 1. Récupérer les stats de base depuis l'API
    final statsUrl = Uri.parse('https://3ilmnafi3.digilocx.fr/api/users/$userID/stats');
    final statsRes = await http.get(statsUrl);
    
    if (statsRes.statusCode == 200) {
      final jsonBody = json.decode(statsRes.body) as Map<String, dynamic>;
      personalStats.addAll({
        'likes': jsonBody['likes'] ?? 0,
        'followers': jsonBody['followers'] ?? 0,
        'following': jsonBody['following'] ?? 0,
      });
    }
    
    // 2. Récupérer le nombre de vidéos uploadées par CET utilisateur
    final videosUrl = Uri.parse('https://3ilmnafi3.digilocx.fr/api/videos?uploaderId=$userID');
    final videosRes = await http.get(videosUrl);
    
    if (videosRes.statusCode == 200) {
      final videosData = json.decode(videosRes.body) as List;
      personalStats['videos'] = videosData.length;
    }
    
    // 3. Récupérer les activités personnelles depuis SharedPreferences
    List<String>? viewedVideos = prefs.getStringList('viewed_videos_$userID');
    List<String>? savedVideos = prefs.getStringList('saved_videos_$userID');
    List<String>? likedVideos = prefs.getStringList('liked_videos_$userID');
    
    personalStats['viewed_videos'] = viewedVideos?.length ?? 0;
    personalStats['saved_videos'] = savedVideos?.length ?? 0;
    personalStats['shared_videos'] = prefs.getInt('shared_count_$userID') ?? 0;
    
    print('📊 Stats personnelles utilisateur $userID: $personalStats');
    return personalStats;
    
  } catch (e) {
    print('❌ Erreur récupération stats personnelles: $e');
    return {'likes': 0, 'followers': 0, 'following': 0, 'videos': 0, 'viewed_videos': 0, 'saved_videos': 0, 'shared_videos': 0};
  }
}

// -------------------- Fonction de déconnexion robuste --------------------
Future<void> performLogout(BuildContext context) async {
  // Afficher loading indicator simple
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return const Center(child: CircularProgressIndicator());
    },
  );

  try {
    final prefs = await SharedPreferences.getInstance();
    
    // Nettoyer TOUTES les données utilisateur
    await Future.wait([
      prefs.remove("loggedID"),
      prefs.remove("admin"), 
      prefs.remove("username"),
      prefs.remove("email"),
      prefs.remove("profilePic"),
      prefs.remove("userRole"),
      // Ajouter d'autres clés si nécessaire
    ]);
    
    if (!context.mounted) return;
    Navigator.pop(context); // Fermer loading
    
    // Navigation vers login avec clear de la stack
    Navigator.pushNamedAndRemoveUntil(
      context, 
      "/login", 
      (route) => false, // Supprimer toutes les routes précédentes
    );
    
    // Message de confirmation
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Vous êtes déconnecté'),
        backgroundColor: Colors.green,
      ),
    );
    
  } catch (e) {
    if (!context.mounted) return;
    Navigator.pop(context); // Fermer loading
    
    // Afficher erreur mais continuer la déconnexion
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Erreur lors de la déconnexion: $e'),
        backgroundColor: Colors.orange,
      ),
    );
    
    // Forcer la navigation même en cas d'erreur
    Navigator.pushNamedAndRemoveUntil(
      context, 
      "/login", 
      (route) => false,
    );
  }
}

Future<Map<String, dynamic>> sendAddRequest(String targetUsername) async {
  final prefs = await SharedPreferences.getInstance();
  final userID = prefs.getString("loggedID");
  if (userID == null || userID.isEmpty) {
    return {'success': false, 'message': 'Veuillez vous connecter.'};
  }
  
  // Nettoyer le nom d'utilisateur pour éviter d'envoyer le mot de passe
  final cleanUserID = userID.split(';')[0].replaceAll(RegExp(r'/'), '');
  
  final url = Uri.parse('https://3ilmnafi3.digilocx.fr/api/follow/request');
  try {
    final res = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'from': cleanUserID, 'to_username': targetUsername}),
    );
    final body = res.body.isNotEmpty ? res.body : '${res.statusCode}';
    return {'success': res.statusCode == 200 || res.statusCode == 201, 'message': body};
  } catch (e) {
    return {'success': false, 'message': e.toString()};
  }
}

Future<Map<String, dynamic>> followUserApi(String targetUsername) async {
  final prefs = await SharedPreferences.getInstance();
  final userID = prefs.getString("loggedID");
  if (userID == null || userID.isEmpty) {
    return {'success': false, 'message': 'Veuillez vous connecter.'};
  }
  
  // Nettoyer le nom d'utilisateur pour éviter d'envoyer le mot de passe
  final cleanUserID = userID.split(';')[0].replaceAll(RegExp(r'/'), '');
  
  final url = Uri.parse('https://3ilmnafi3.digilocx.fr/api/follow');
  try {
    final res = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'from': cleanUserID, 'to_username': targetUsername}),
    );
    final body = res.body.isNotEmpty ? res.body : '${res.statusCode}';
    if (res.statusCode == 200 || res.statusCode == 201) {
      try {
        await http.post(
          Uri.parse('https://3ilmnafi3.digilocx.fr/api/notify/follow'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'from': cleanUserID, 'to_username': targetUsername}),
        );
      } catch (_) {}
      return {'success': true, 'message': body};
    }
    return {'success': false, 'message': body};
  } catch (e) {
    return {'success': false, 'message': e.toString()};
  }
}

Future<Map<String, dynamic>> unfollowUserApi(String targetUsername) async {
  final prefs = await SharedPreferences.getInstance();
  final userID = prefs.getString("loggedID");
  if (userID == null || userID.isEmpty) {
    return {'success': false, 'message': 'Veuillez vous connecter.'};
  }
  
  // Nettoyer le nom d'utilisateur pour éviter d'envoyer le mot de passe
  final cleanUserID = userID.split(';')[0].replaceAll(RegExp(r'/'), '');
  
  final url = Uri.parse('https://3ilmnafi3.digilocx.fr/api/unfollow');
  try {
    final res = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'from': cleanUserID, 'to_username': targetUsername}),
    );
    final body = res.body.isNotEmpty ? res.body : '${res.statusCode}';
    return {'success': res.statusCode == 200 || res.statusCode == 204, 'message': body};
  } catch (e) {
    return {'success': false, 'message': e.toString()};
  }
}

Future<void> updatePic(String username, String password, String newPic, String isAdmin) async {
  final prefs = await SharedPreferences.getInstance();
  final userID = prefs.getString("loggedID");
  final url = Uri.parse('https://3ilmnafi3.digilocx.fr/api/users/$userID');
  final body = isAdmin == "admin"
      ? jsonEncode({'username': '$username;$password;$newPic;$isAdmin'})
      : jsonEncode({'username': '$username;$password;$newPic'});
  await http.put(url, headers: {'Content-Type': 'application/json'}, body: body);
}

Future<void> deleteAcc(BuildContext context) async {
  final prefs = await SharedPreferences.getInstance();
  final uID = prefs.getString("loggedID");
  final res = await http.delete(Uri.parse("https://3ilmnafi3.digilocx.fr/api/users/$uID"));
  if (res.statusCode == 200) {
    await prefs.clear();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => SplashScreen()),
      (_) => false,
    );
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Compte supprimé')));
  } else {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Suppression impossible')));
  }
}

// -------------------- UI --------------------
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<User?> _userFuture;
  late Future<Map<String, int>> _statsFuture;
  final ImagePicker _picker = ImagePicker();
  Map<String, int> _currentStats = {'likes': 0, 'followers': 0, 'following': 0, 'videos': 0, 'viewed_videos': 0, 'saved_videos': 0, 'shared_videos': 0};
  
  // Variables pour les paliers personnels
  int _personalScore = 0;
  int _personalLevel = 1;
  String _personalLevelName = 'Le Débutant';
  String _personalLevelArabic = 'المُبتدئ (Al-Mubtadi)';

  @override
  void initState() {
    super.initState();
    _userFuture = fetchUserData();
    _statsFuture = fetchUserStats();
    _loadPersonalLevel();
  }

  // Charger le niveau personnel de cet utilisateur
  Future<void> _loadPersonalLevel() async {
    final prefs = await SharedPreferences.getInstance();
    final userID = prefs.getString("loggedID") ?? '';
    
    setState(() {
      _personalScore = prefs.getInt('personal_score_$userID') ?? 0;
      _personalLevel = prefs.getInt('personal_level_$userID') ?? 1;
      _personalLevelName = prefs.getString('personal_level_name_$userID') ?? 'Le Débutant';
      _personalLevelArabic = prefs.getString('personal_level_arabic_$userID') ?? 'المُبتدئ (Al-Mubtadi)';
    });
  }

  // Calculer et sauvegarder le score personnel
  Future<void> _calculatePersonalScore(Map<String, int> stats) async {
    final prefs = await SharedPreferences.getInstance();
    final userID = prefs.getString("loggedID") ?? '';
    
    // Formule de calcul personnalisée pour chaque utilisateur
    final int newScore = (stats['videos']! * 15) +           // Vidéos uploadées (15 pts chacune)
                        (stats['likes']! * 3) +              // Likes reçus (3 pts chacune)
                        (stats['followers']! * 8) +          // Followers (8 pts chacun)
                        (stats['viewed_videos']! * 1) +      // Vidéos vues (1 pt chacune)
                        (stats['saved_videos']! * 2) +       // Vidéos sauvées (2 pts chacune)
                        (stats['shared_videos']! * 5);       // Partages (5 pts chacun)
    
    // Déterminer le nouveau palier personnel
    Palier? newPalier = paliers.first;
    for (final p in paliers.reversed) {
      if (newScore >= p.seuil) {
        newPalier = p;
        break;
      }
    }
    
    final int newLevel = paliers.indexOf(newPalier ?? paliers.first) + 1;
    
    // Sauvegarder les données personnelles de cet utilisateur
    await prefs.setInt('personal_score_$userID', newScore);
    await prefs.setInt('personal_level_$userID', newLevel);
    await prefs.setString('personal_level_name_$userID', newPalier?.nomFr ?? 'Le Débutant');
    await prefs.setString('personal_level_arabic_$userID', newPalier?.nomAr ?? 'المُبتدئ (Al-Mubtadi)');
    
    setState(() {
      _personalScore = newScore;
      _personalLevel = newLevel;
      _personalLevelName = newPalier?.nomFr ?? 'Le Débutant';
      _personalLevelArabic = newPalier?.nomAr ?? 'المُبتدئ (Al-Mubtadi)';
    });
    
    print('🏆 Palier personnel mis à jour pour $userID: $_personalLevelName (Score: $_personalScore)');
  }

  Widget _statItem(String label, int value) {
    return Column(
      children: [
        Text('$value', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF133434))),
        const SizedBox(height: 6),
        Text(label, style: TextStyle(color: Colors.grey[700])),
      ],
    );
  }

  Widget _statItemWithNotif(String label, int value, {bool hasNotification = false}) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Text('$value', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF133434))),
                if (hasNotification)
                  Positioned(
                    right: -8,
                    top: -2,
                    child: Container(
                      padding: EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Icon(
                        Icons.notifications_active,
                        color: Colors.white,
                        size: 10,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(label, style: TextStyle(color: Colors.grey[700])),
          ],
        ),
      ],
    );
  }

  Future<void> _pickVideo() async {
    final XFile? picked = await _picker.pickVideo(source: ImageSource.gallery);
    if (!mounted) return;
    if (picked != null) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => UploadPageV2(videoPath: picked.path)));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Aucune vidéo sélectionnée')));
    }
  }

  void _shareVideo() {
    // Affiche un dialog pour partager l'application ou une vidéo favorite
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF667eea), Color(0xFF764ba2)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.share, color: Colors.white, size: 48),
              SizedBox(height: 16),
              Text(
                'Partager 3ilm Nafi3',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 12),
              Text(
                'Invitez vos proches à découvrir du contenu islamique authentique',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
              SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildQuickShareButton('WhatsApp', Icons.chat, Colors.green, () {
                    Navigator.pop(context);
                    _shareApp('whatsapp');
                  }),
                  _buildQuickShareButton('Instagram', Icons.camera_alt, Colors.purple, () {
                    Navigator.pop(context);
                    _shareApp('instagram');
                  }),
                  _buildQuickShareButton('Autre', Icons.more_horiz, Colors.grey, () {
                    Navigator.pop(context);
                    _shareApp('general');
                  }),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickShareButton(String label, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          SizedBox(height: 4),
          Text(label, style: TextStyle(color: Colors.white, fontSize: 12)),
        ],
      ),
    );
  }

  void _shareApp(String platform) async {
    const appMessage = '''🕌 Découvre 3ilm Nafi3 - L'app de contenu islamique authentique !

📱 Télécharge maintenant :
• iOS : https://apps.apple.com/app/3ilm-nafi3/id123456789
• Android : https://play.google.com/store/apps/details?id=com.example._3ilm_nafi3

🎬 Vidéos éducatives
🕌 Contenu authentique
📚 Savoir utile

Rejoins notre communauté ! 🤲''';

    try {
      await Share.share(appMessage);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors du partage')),
        );
      }
    }
  }

  // Fonction de diagnostic temporaire
  void _runDiagnostic() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Test des fonctionnalités...'),
            ],
          ),
        ),
      ),
    );

    final results = await DiagnosticService.runFullDiagnostic(
      testUsername: 'admin', // Utilisateur test
      testVideoId: 'test123', // ID de vidéo test
    );

    Navigator.of(context).pop(); // Fermer le dialog de loading

    // Afficher les résultats
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('🔍 Résultats Diagnostic'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              ...results['results'].entries.map<Widget>((entry) {
                final key = entry.key;
                final value = entry.value;
                final status = value['success'] ? '✅' : '❌';
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    '$status $key: ${value['message']}',
                    style: TextStyle(
                      color: value['success'] ? Colors.green : Colors.red,
                      fontSize: 12,
                    ),
                  ),
                );
              }).toList(),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _selectProfilePicture(String u, String p, String a) {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Changer la photo de profil"),
          content: SizedBox(
            height: 280,
            width: double.maxFinite,
            child: GridView.builder(
              physics: const BouncingScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4, crossAxisSpacing: 12, mainAxisSpacing: 12,
              ),
              itemCount: 35,
              itemBuilder: (context, index) {
                final id = '${index + 1}';
                return InkWell(
                  onTap: () async {
                    final selected = id == '35' ? '0' : id;
                    await updatePic(u, p, selected, a);
                    if (!mounted) return;
                    Navigator.pop(context);
                    // Forcer une reconstruction complète du widget
                    setState(() {
                      // Simplement déclencher un rebuild, la Future sera recréée dans initState ou build
                    });
                    // Recréer la Future après setState()
                    _userFuture = fetchUserData();
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Photo mise à jour')));
                  },
                  child: CircleAvatar(
                    backgroundImage: AssetImage('assets/images/profiles/profile${index + 1}.PNG'),
                    backgroundColor: Colors.white,
                  ),
                );
              },
            ),
          ),
          actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer'))],
        );
      },
    );
  }

  Widget _greenButton({required IconData icon, required String label, required VoidCallback onTap}) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, color: Colors.white),
        label: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: green,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          minimumSize: const Size(double.infinity, 50),
          elevation: 0,
        ),
      ),
    );
  }

  Widget _orangeButton({required IconData icon, required String label, required VoidCallback onTap}) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, color: Colors.white),
        label: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.orange,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          minimumSize: const Size(double.infinity, 50),
          elevation: 0,
        ),
      ),
    );
  }

  void _showProgressionDialog(BuildContext context, Map<String, int> stats) {
    // Utiliser les données personnelles calculées
    final int score = _personalScore;
    
    // Déterminer le palier actuel et le prochain POUR CET UTILISATEUR
    Palier? palierActuel;
    Palier? prochainPalier;
    int seuilPrec = 0;
    
    for (final p in paliers) {
      if (score >= p.seuil) {
        palierActuel = p;
        seuilPrec = p.seuil;
      } else {
        prochainPalier = p;
        break;
      }
    }
    
    final int seuilNext = prochainPalier?.seuil ?? paliers.last.seuil;
    final int denom = (seuilNext - seuilPrec).clamp(1, 1 << 30);
    final double progress = (score - seuilPrec) / denom;
    final bool palierDebloque = score >= 1;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            constraints: const BoxConstraints(maxHeight: 600, maxWidth: 400),
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // En-tête personnalisé
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Ma Progression Personnelle',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.orange),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Informations personnelles sur le score
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.orange.shade50, Colors.orange.shade100],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.orange.shade300),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '🏆 Votre palier actuel',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange.shade800,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        _personalLevelArabic,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange.shade700,
                        ),
                      ),
                      Text(
                        _personalLevelName,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.orange.shade600,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Score personnel: $_personalScore points',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange.shade700,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Détail: ${stats['videos']} vidéos (${stats['videos']! * 15} pts) + ${stats['likes']} likes (${stats['likes']! * 3} pts) + ${stats['followers']} abonnés (${stats['followers']! * 8} pts) + ${stats['viewed_videos']} vues (${stats['viewed_videos']! * 1} pts)',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Jauge de progression personnelle
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Progression vers le prochain palier',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: palierDebloque ? Colors.orange : Colors.grey)),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: palierDebloque ? progress.clamp(0, 1) : 0,
                      minHeight: 10,
                      backgroundColor: Colors.grey.shade300,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.orange),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      palierDebloque
                          ? (prochainPalier != null
                              ? 'Prochain palier : ${prochainPalier.nomFr} ($_personalScore/${prochainPalier.seuil})'
                              : 'Félicitations ! Vous avez atteint le niveau maximum !')
                          : 'Commencez à partager du contenu pour débloquer votre premier palier.',
                      style: TextStyle(fontSize: 13, color: palierDebloque ? Colors.orange : Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Liste des paliers avec l'état personnel
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Tous les paliers disponibles',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.orange)),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: ListView.builder(
                    itemCount: paliers.length,
                    itemBuilder: (context, i) {
                      final p = paliers[i];
                      final unlocked = _personalScore >= p.seuil;
                      final isCurrent = p.nomFr == _personalLevelName;
                      
                      return Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isCurrent 
                              ? Colors.orange.shade100
                              : (unlocked ? Colors.orange.shade50 : Colors.grey.shade200),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isCurrent 
                                ? Colors.orange.shade500
                                : (unlocked ? Colors.orange.shade300 : Colors.grey.shade400),
                            width: isCurrent ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isCurrent ? Icons.star : (unlocked ? Icons.verified : Icons.lock_outline),
                              color: isCurrent ? Colors.orange.shade600 : (unlocked ? Colors.orange : Colors.grey)
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(p.nomAr,
                                      style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: isCurrent ? Colors.orange.shade700 : (unlocked ? Colors.orange : Colors.grey))),
                                  Text(p.nomFr + (isCurrent ? ' (ACTUEL)' : ''),
                                      style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: isCurrent ? Colors.orange.shade600 : (unlocked ? Colors.orange.shade700 : Colors.grey.shade600))),
                                  Text(p.desc,
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: isCurrent ? Colors.orange.shade500 : (unlocked ? Colors.grey.shade700 : Colors.grey.shade500))),
                                ],
                              ),
                            ),
                            Text('${p.seuil}',
                                style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: isCurrent ? Colors.orange.shade600 : (unlocked ? Colors.orange : Colors.grey))),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _infoField({required IconData icon, required String label, required String value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF133434))),
        const SizedBox(height: 8),
        TextField(
          enabled: false,
          controller: TextEditingController(text: value),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: const Color(0xFF133434)),
            disabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/title.png',
              fit: BoxFit.cover,
              color: Colors.white.withOpacity(0.93),
              colorBlendMode: BlendMode.lighten,
            ),
          ),
          Center(
            child: FutureBuilder<User?>(
              future: _userFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return CircularProgressIndicator(color: green);
                }

                if (snapshot.hasError) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.96),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 18, offset: Offset(0, 8))],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.wifi_off, size: 48, color: Colors.grey),
                          const SizedBox(height: 12),
                          const Text('Service indisponible.\nDéconnectez-vous puis réessayez.', textAlign: TextAlign.center),
                          const SizedBox(height: 16),
                          _greenButton(
                            icon: Icons.logout_rounded,
                            label: 'Se déconnecter',
                            onTap: () => performLogout(context),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (!snapshot.hasData) {
                  return const Text('Aucun utilisateur trouvé.');
                }

                final user = snapshot.data!;
                final parts = user.username.split(";");
                final uname = parts.isNotEmpty ? parts[0].replaceAll(RegExp(r'/'), '') : '';
                final pwd = parts.length > 1 ? parts[1] : '';
                final pic = parts.length > 2 ? parts[2] : '0';
                final role = parts.length > 3 ? parts[3] : '';

                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.96),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 18, offset: Offset(0, 8))],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Jauge
                        // Logo / titre
                        Image.asset('assets/images/transparent.jpg', height: 90),
                        const SizedBox(height: 16),
                        const Text('Mon Profil',
                            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF133434))),
                        const SizedBox(height: 20),

                        // Avatar
                        Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: green, width: 2),
                              ),
                              child: RobustClippedProfileImage(
                                profilePic: pic,
                                size: 92,
                                backgroundColor: Colors.white,
                                iconColor: const Color(0xFF133434),
                                iconSize: 48,
                              ),
                            ),
                            Material(
                              color: Colors.white,
                              shape: const CircleBorder(),
                              child: IconButton(
                                tooltip: 'Modifier',
                                icon: Icon(Icons.edit, color: green, size: 20),
                                onPressed: () => _selectProfilePicture(uname, pwd, role),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Stats avec calcul automatique du palier personnel
                        FutureBuilder<Map<String, int>>(
                          future: _statsFuture,
                          builder: (context, snapshotStats) {
                            final stats = snapshotStats.data ?? {'likes': 0, 'followers': 0, 'following': 0, 'videos': 0, 'viewed_videos': 0, 'saved_videos': 0, 'shared_videos': 0};
                            _currentStats = stats;
                            
                            // Calculer le palier personnel automatiquement
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              _calculatePersonalScore(stats);
                            });
                            
                            return Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  children: [
                                    _statItem('Vidéos', stats['videos'] ?? 0),
                                    _statItemWithNotif('Likes', stats['likes'] ?? 0, hasNotification: (stats['likes'] ?? 0) > 0),
                                    _statItemWithNotif('Amis', stats['followers'] ?? 0, hasNotification: (stats['followers'] ?? 0) > 0),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                
                                // Affichage du palier personnel actuel
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [Colors.orange.shade100, Colors.orange.shade50],
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Colors.orange.shade300),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        _personalLevelArabic,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.orange.shade700,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                      Text(
                                        _personalLevelName,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.orange.shade600,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        'Score personnel: $_personalScore points',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.orange.shade500,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                        ),

                        const SizedBox(height: 16),

                        _infoField(icon: Icons.person, label: "Nom d'utilisateur", value: uname),
                        const SizedBox(height: 16),

                        // Partager une vidéo - en premier et en orange
                        _orangeButton(
                          icon: Icons.file_upload, 
                          label: 'Partager une vidéo', 
                          onTap: _pickVideo,
                        ),
                        const SizedBox(height: 12),

                        _greenButton(
                          icon: Icons.videocam,
                          label: 'Mes vidéos',
                          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => MyVideosPage())),
                        ),
                        const SizedBox(height: 12),

                        // Bouton Amis avec icône de notification
                        _greenButton(
                          icon: Icons.people, 
                          label: 'Mes amis', 
                          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => FriendsPage())),
                        ),
                        const SizedBox(height: 12),

                        // Bouton Progression
                        _greenButton(
                          icon: Icons.trending_up,
                          label: 'Progression',
                          onTap: () => _showProgressionDialog(context, _currentStats),
                        ),
                        const SizedBox(height: 12),

                        _greenButton(
                          icon: Icons.bookmark,
                          label: 'Mes vidéos enregistrées',
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => SavedVideosPage()),
                            );
                          },
                        ),
                        const SizedBox(height: 12),

                        // Déconnexion et suppression
                        _greenButton(
                          icon: Icons.logout_rounded,
                          label: 'Se déconnecter',
                          onTap: () => performLogout(context),
                        ),
                        const SizedBox(height: 12),
                        _greenButton(
                          icon: Icons.delete_forever,
                          label: 'Supprimer mon compte',
                          onTap: () => deleteAcc(context),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
