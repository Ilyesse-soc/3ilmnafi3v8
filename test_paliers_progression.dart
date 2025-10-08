// Test du système de paliers pour vérifier son fonctionnement

import 'dart:convert';

import 'package:http/http.dart' as http;

// Copie des paliers du système
class Palier {
  final int seuil;
  final String nomAr;
  final String nomFr;
  final String desc;
  Palier(this.seuil, this.nomAr, this.nomFr, this.desc);
}

final List<Palier> paliers = [
  Palier(1, 'المُبتدئ (Al-Mubtadi)', "Le Débutant", "Il commence à partager humblement"),
  Palier(30, 'الطَّالِب (Aṭ-Ṭālib)', "L'Étudiant", "Il entre sur le chemin de la science"),
  Palier(50, 'المُتَعَلِّم (Al-Mutaʿallim)', "L'Apprenant appliqué", "Il progresse et s'implique dans l'apprentissage"),
  Palier(70, 'السَّامِع (As-Sāmiʿ)', "L'Auditeur attentif", "Il écoute avec soin et réflexion"),
  Palier(100, 'المُتَفَقِّه (Al-Mutafaqqih)', "L'Initié au fiqh", "Il commence à comprendre les règles de la religion"),
  Palier(150, 'المُتَذَكِّر (Al-Mutadhakkir)', "Le Rappelé", "Il médite et applique ce qu'il a appris"),
  Palier(200, 'المُوَحِّد (Al-Muwaḥḥid)', "Le Monothéiste", "Il renforce son tawḥīd et s'enracine dans l'unicité d'Allah"),
  Palier(250, 'المُتَّبِع (Al-Mutābiʿ)', "Le Suiveur de la Sunnah", "Il imite le Prophète ﷺ dans ses actes"),
  Palier(300, 'الحَرِيص على السُّنَّة', "Le Soucieux de la Sunnah", "Il veille scrupuleusement à la suivre"),
  Palier(350, 'المُجْتَهِد (Al-Mujtahid)', "L'Assidu", "Il persévère avec sérieux et régularité"),
  Palier(400, 'الصَّابِر (Aṣ-Ṣābir)', "Le Patient", "Il supporte les épreuves sur le chemin d'Allah"),
  Palier(450, 'المُتَقَدِّم (Al-Mutaqaddim)', "Le Progressant", "Il avance avec constance vers la science"),
  Palier(500, 'الثَّابِت (Ath-Thābit)', "Le Ferme", "Il reste droit et solide sur la vérité"),
  Palier(550, 'النَّاصِح (An-Nāṣiḥ)', "Le Conseiller sincère", "Il conseille avec loyauté et bienveillance"),
  Palier(600, 'المُعِين على الخير', "L'Aide dans le bien", "Il soutient et encourage les autres dans le bien"),
  Palier(650, 'نَاشِر السُّنَّة', "Le Diffuseur de la Sunnah", "Il la transmet avec clarté et loyauté"),
  Palier(700, 'الدَّاعِي إلى الحق', "L'Appelant à la vérité", "Il invite à l'Islam authentique"),
  Palier(750, 'المُثَبِّت (Al-Muthabbit)', "L'Affermisseur", "Il renforce les autres dans leur engagement"),
  Palier(800, 'المُنَاضِل عن السُّنَّة', "Le Défenseur de la Sunnah", "Il la protège contre les innovations et les doutes"),
  Palier(850, 'المُقْبِل على العِلْم', "Tourné vers la science", "Il donne la priorité à l'apprentissage"),
  Palier(900, 'المَنْشُور بالخير', "Répandu par le bien", "Connu pour sa piété et sa droiture"),
  Palier(950, 'الغَالِب بالحق', "Victorieux par la vérité", "Il triomphe par la science et la piété"),
  Palier(1000, 'صَاحِب السُّنَّة', "Le Compagnon de la Sunnah", "Il s'y attache fermement et constamment"),
  Palier(1100, 'نُور السُّنَّة', "La Lumière de la Sunnah", "Exemple rayonnant pour les autres"),
  Palier(1500, 'عُرْوَة السُّنَّة الوُثْقَى', "Le Pilier inébranlable", "Niveau ultime, solide et ferme sur la voie prophétique"),
];

// Fonction pour calculer le palier d'un utilisateur
String calculateUserProgression(Map<String, int> stats) {
  final int videosCount = stats['videos'] ?? 0;
  final int likesCount = stats['likes'] ?? 0;
  final int followersCount = stats['followers'] ?? 0;
  
  // Formule de calcul du score
  final int score = (videosCount * 10) + (likesCount * 2) + (followersCount * 5);
  
  // Déterminer le palier actuel et le prochain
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
  
  String result = '';
  result += '🎯 === PROGRESSION UTILISATEUR ===\n';
  result += 'Statistiques:\n';
  result += '  • Vidéos: $videosCount (${videosCount * 10} points)\n';
  result += '  • Likes: $likesCount (${likesCount * 2} points)\n';
  result += '  • Abonnés: $followersCount (${followersCount * 5} points)\n';
  result += '  • SCORE TOTAL: $score points\n\n';
  
  if (palierActuel != null) {
    result += '✅ Palier actuel: ${palierActuel.nomFr}\n';
    result += '   "${palierActuel.desc}"\n\n';
  } else {
    result += '❌ Aucun palier atteint\n\n';
  }
  
  if (prochainPalier != null) {
    result += '🎯 Prochain palier: ${prochainPalier.nomFr}\n';
    result += '   Seuil requis: ${prochainPalier.seuil} points\n';
    result += '   Manque: ${prochainPalier.seuil - score} points\n';
    result += '   Progression: ${(progress * 100).toStringAsFixed(1)}%\n\n';
  } else {
    result += '🏆 TOUS LES PALIERS DÉBLOQUÉS !\n\n';
  }
  
  return result;
}

Future<void> testUserProgression() async {
  print('🧪 === TEST DU SYSTÈME DE PALIERS ===\n');
  
  // Test 1: Utilisateur débutant
  Map<String, int> statsDebutant = {
    'videos': 0,
    'likes': 0, 
    'followers': 0,
  };
  print('Test 1 - Utilisateur débutant:');
  print(calculateUserProgression(statsDebutant));
  
  // Test 2: Utilisateur avec quelques vidéos
  Map<String, int> statsIntermediaire = {
    'videos': 3,
    'likes': 15,
    'followers': 2,
  };
  print('Test 2 - Utilisateur intermédiaire:');
  print(calculateUserProgression(statsIntermediaire));
  
  // Test 3: Utilisateur avancé
  Map<String, int> statsAvance = {
    'videos': 25,
    'likes': 150,
    'followers': 20,
  };
  print('Test 3 - Utilisateur avancé:');
  print(calculateUserProgression(statsAvance));
  
  // Test 4: Expert
  Map<String, int> statsExpert = {
    'videos': 100,
    'likes': 500,
    'followers': 50,
  };
  print('Test 4 - Utilisateur expert:');
  print(calculateUserProgression(statsExpert));
  
  // Test avec un vrai utilisateur (si ID fourni)
  const String testUserId = 'VOTRE_ID_UTILISATEUR'; // Remplacez par votre ID
  
  if (testUserId != 'VOTRE_ID_UTILISATEUR') {
    try {
      print('Test 5 - Vrai utilisateur ($testUserId):');
      
      // Récupérer les stats réelles
      final statsRes = await http.get(
        Uri.parse('https://3ilmnafi3.digilocx.fr/api/users/$testUserId/stats'),
      );
      
      final videosRes = await http.get(
        Uri.parse('https://3ilmnafi3.digilocx.fr/api/videos?uploaderId=$testUserId'),
      );
      
      Map<String, int> realStats = {'videos': 0, 'likes': 0, 'followers': 0};
      
      if (statsRes.statusCode == 200) {
        final jsonBody = json.decode(statsRes.body);
        realStats['likes'] = jsonBody['likes'] ?? 0;
        realStats['followers'] = jsonBody['followers'] ?? 0;
      }
      
      if (videosRes.statusCode == 200) {
        final videosData = json.decode(videosRes.body) as List;
        realStats['videos'] = videosData.length;
      }
      
      print(calculateUserProgression(realStats));
      
    } catch (e) {
      print('Erreur lors du test avec vrai utilisateur: $e\n');
    }
  } else {
    print('Pour tester avec un vrai utilisateur, remplacez VOTRE_ID_UTILISATEUR par votre vrai ID\n');
  }
  
  print('🎉 Tests terminés !');
  print('\n📋 COMMENT AMÉLIORER SON SCORE:');
  print('• Uploader des vidéos: +10 points par vidéo');
  print('• Recevoir des likes: +2 points par like');
  print('• Gagner des abonnés: +5 points par abonné');
}

void main() {
  testUserProgression();
}