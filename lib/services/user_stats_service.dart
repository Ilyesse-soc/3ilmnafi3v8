import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class UserStatsService {
  static const String baseUrl = 'https://3ilmnafi3.digilocx.fr/api';

  /// Récupère les statistiques individuelles d'un utilisateur spécifique
  static Future<Map<String, int>> getUserIndividualStats(String userId) async {
    try {
      print('📊 Récupération des stats individuelles pour utilisateur $userId');

      final url = Uri.parse('$baseUrl/profiles/$userId/stats');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['success'] == true && data['stats'] != null) {
          final stats = data['stats'];
          
          final individualStats = <String, int>{
            'videos': (stats['videos'] as num?)?.toInt() ?? 0,
            'likes': (stats['likes'] as num?)?.toInt() ?? 0,
            'followers': (stats['followers'] as num?)?.toInt() ?? 0,
            'following': (stats['following'] as num?)?.toInt() ?? 0,
            'score': (stats['score'] as num?)?.toInt() ?? 0,
          };

          print('✅ Stats individuelles récupérées pour $userId: $individualStats');
          return individualStats;
        } else {
          print('❌ Réponse API invalide pour les stats de $userId');
          return _getDefaultStats();
        }
      } else {
        print('❌ Erreur HTTP ${response.statusCode} pour les stats de $userId');
        return _getDefaultStats();
      }
    } catch (e) {
      print('❌ Exception lors de la récupération des stats de $userId: $e');
      return _getDefaultStats();
    }
  }

  /// Récupère les stats de l'utilisateur actuellement connecté
  static Future<Map<String, int>> getCurrentUserStats() async {
    try {
      final currentUserId = await getCurrentUserId();
      if (currentUserId == null) {
        print('⚠️ Aucun utilisateur connecté pour récupérer les stats');
        return _getDefaultStats();
      }

      return await getUserIndividualStats(currentUserId);
    } catch (e) {
      print('❌ Erreur lors de la récupération des stats utilisateur actuel: $e');
      return _getDefaultStats();
    }
  }

  /// Récupère l'ID de l'utilisateur actuellement connecté
  static Future<String?> getCurrentUserId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Essayer plusieurs clés possibles
      String? userId = prefs.getString('userId') ?? 
                      prefs.getString('loggedID') ?? 
                      prefs.getString('user_id') ??
                      prefs.getString('currentUserId');

      if (userId != null && userId.isNotEmpty && userId != 'null') {
        print('✅ Utilisateur connecté trouvé: $userId');
        return userId;
      } else {
        print('⚠️ Aucun utilisateur connecté trouvé');
        return null;
      }
    } catch (e) {
      print('❌ Erreur lors de la récupération de l\'ID utilisateur: $e');
      return null;
    }
  }

  /// Met à jour les statistiques après une action (upload vidéo, like reçu, etc.)
  static Future<void> refreshUserStats() async {
    try {
      final currentUserId = await getCurrentUserId();
      if (currentUserId == null) return;

      // Forcer la récupération des nouvelles stats
      final newStats = await getUserIndividualStats(currentUserId);
      
      // Optionnel: Sauvegarder en cache local pour performance
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('cached_user_stats', json.encode(newStats));
      await prefs.setString('stats_last_updated', DateTime.now().toIso8601String());

      print('🔄 Stats utilisateur rafraîchies: $newStats');
    } catch (e) {
      print('❌ Erreur lors du rafraîchissement des stats: $e');
    }
  }

  /// Calcule le palier actuel basé sur le score individuel
  static Map<String, dynamic> calculateUserLevel(Map<String, int> stats) {
    final score = stats['score'] ?? 0;
    
    // Liste des paliers (copie de user_profile_page.dart)
    final paliers = [
      {'seuil': 1, 'nom': 'Le Débutant', 'desc': 'Il commence à partager humblement'},
      {'seuil': 30, 'nom': 'L\'Étudiant', 'desc': 'Il entre sur le chemin de la science'},
      {'seuil': 50, 'nom': 'L\'Apprenant appliqué', 'desc': 'Il progresse et s\'implique'},
      {'seuil': 70, 'nom': 'L\'Auditeur attentif', 'desc': 'Il écoute attentivement'},
      {'seuil': 100, 'nom': 'L\'Initié au fiqh', 'desc': 'Il comprend les règles'},
      {'seuil': 150, 'nom': 'Le Rappelé', 'desc': 'Il se souvient et rappelle aux autres'},
      {'seuil': 200, 'nom': 'Le Bénéficiaire', 'desc': 'Il tire profit et fait profiter'},
      {'seuil': 250, 'nom': 'L\'Assidu', 'desc': 'Il persévère dans l\'apprentissage'},
      {'seuil': 300, 'nom': 'Le Proche de la science', 'desc': 'Il se rapproche de la connaissance'},
      {'seuil': 400, 'nom': 'Le Compagnon des savants', 'desc': 'Il accompagne les gens de science'},
      {'seuil': 500, 'nom': 'Le Porteur de science', 'desc': 'Il porte et transmet la science'},
      {'seuil': 600, 'nom': 'Le Véridique', 'desc': 'Il est sincère dans sa quête'},
      {'seuil': 700, 'nom': 'L\'Éclairé', 'desc': 'Il illumine le chemin pour les autres'},
      {'seuil': 800, 'nom': 'Le Guide', 'desc': 'Il guide vers la vérité'},
      {'seuil': 900, 'nom': 'Le Phare de science', 'desc': 'Il rayonne de connaissance'},
      {'seuil': 1000, 'nom': 'Le Compagnon de la Sunnah', 'desc': 'Il s\'y attache fermement'},
      {'seuil': 1100, 'nom': 'La Lumière de la Sunnah', 'desc': 'Exemple rayonnant'},
      {'seuil': 1500, 'nom': 'Le Pilier inébranlable', 'desc': 'Niveau ultime'},
    ];

    // Trouver le palier actuel
    Map<String, dynamic>? palierActuel;
    Map<String, dynamic>? prochainPalier;
    
    for (final palier in paliers) {
      final seuil = (palier['seuil'] as num).toInt();
      if (score >= seuil) {
        palierActuel = palier;
      } else {
        prochainPalier = palier;
        break;
      }
    }

    final seuilPrec = (palierActuel?['seuil'] as num?)?.toInt() ?? 0;
    final seuilNext = (prochainPalier?['seuil'] as num?)?.toInt() ?? (paliers.last['seuil'] as num).toInt();
    final progress = seuilNext > seuilPrec ? (score - seuilPrec) / (seuilNext - seuilPrec) : 1.0;

    return {
      'score': score,
      'palierActuel': palierActuel,
      'prochainPalier': prochainPalier,
      'progression': progress.clamp(0.0, 1.0),
      'pointsManquants': prochainPalier != null ? (prochainPalier['seuil'] as num).toInt() - score : 0,
      'isMaxLevel': prochainPalier == null,
    };
  }

  /// Stats par défaut pour un nouvel utilisateur
  static Map<String, int> _getDefaultStats() {
    return {
      'videos': 0,
      'likes': 0,
      'followers': 0,
      'following': 0,
      'score': 0,
    };
  }

  /// Vérifie si les stats en cache sont encore valides (< 5 minutes)
  static Future<Map<String, int>?> getCachedStats() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedStatsJson = prefs.getString('cached_user_stats');
      final lastUpdated = prefs.getString('stats_last_updated');

      if (cachedStatsJson != null && lastUpdated != null) {
        final lastUpdateTime = DateTime.parse(lastUpdated);
        final now = DateTime.now();
        final difference = now.difference(lastUpdateTime).inMinutes;

        // Cache valide pendant 5 minutes
        if (difference < 5) {
          final cachedStats = json.decode(cachedStatsJson);
          return Map<String, int>.from(cachedStats);
        }
      }
    } catch (e) {
      print('⚠️ Erreur lecture cache stats: $e');
    }
    return null;
  }

  /// Récupère les stats avec cache intelligent
  static Future<Map<String, int>> getStatsWithCache() async {
    // Essayer le cache d'abord
    final cachedStats = await getCachedStats();
    if (cachedStats != null) {
      print('📋 Utilisation des stats en cache');
      return cachedStats;
    }

    // Sinon, récupérer du serveur
    print('🌐 Récupération des stats depuis le serveur');
    final freshStats = await getCurrentUserStats();
    
    // Sauvegarder en cache
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('cached_user_stats', json.encode(freshStats));
      await prefs.setString('stats_last_updated', DateTime.now().toIso8601String());
    } catch (e) {
      print('⚠️ Erreur sauvegarde cache: $e');
    }

    return freshStats;
  }
}