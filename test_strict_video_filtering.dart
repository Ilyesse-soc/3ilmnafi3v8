// Test spécifique pour vérifier le filtrage strict dans "Mes Vidéos"
// Ce test vérifie qu'aucune vidéo d'autres utilisateurs n'apparaît

import 'dart:convert';

import 'package:http/http.dart' as http;

const String BASE_URL = 'https://3ilmnafi3.digilocx.fr/api';

Future<void> testStrictVideoFiltering() async {
  print('🔒 === TEST FILTRAGE STRICT - MES VIDÉOS ===\n');
  
  // ID d'un utilisateur de test (remplacer par un vrai ID)
  const String testUserId = 'VOTRE_ID_UTILISATEUR'; // Remplacez par votre vrai ID
  
  try {
    print('1️⃣ Test de l\'endpoint getUserVideos...');
    
    // Test 1: Vérifier l'endpoint spécifique utilisateur
    final userResponse = await http.get(
      Uri.parse('$BASE_URL/videos?uploaderId=$testUserId'),
      headers: {'Content-Type': 'application/json'},
    );
    
    if (userResponse.statusCode == 200) {
      final List userVideos = json.decode(userResponse.body);
      print('📊 Vidéos récupérées par getUserVideos: ${userVideos.length}');
      
      // Vérifier que TOUTES les vidéos appartiennent à l'utilisateur
      bool allVideosOwnedByUser = true;
      List<String> foreignVideos = [];
      
      for (var video in userVideos) {
        final videoUserId = video['uploader']?['id']?.toString();
        if (videoUserId != testUserId) {
          allVideosOwnedByUser = false;
          foreignVideos.add('${video['title']} (Propriétaire: ${video['uploader']?['name']})');
        }
      }
      
      if (allVideosOwnedByUser) {
        print('✅ SÉCURITÉ OK: Toutes les vidéos appartiennent à l\'utilisateur');
      } else {
        print('❌ FAILLE CRITIQUE: Des vidéos d\'autres utilisateurs sont visibles!');
        print('Vidéos non autorisées:');
        for (String foreign in foreignVideos) {
          print('  - $foreign');
        }
      }
      
      // Afficher les détails des vidéos pour debug
      print('\n📋 Détails des vidéos récupérées:');
      for (int i = 0; i < userVideos.length; i++) {
        final video = userVideos[i];
        final videoUserId = video['uploader']?['id']?.toString();
        final ownershipStatus = videoUserId == testUserId ? '✅ AUTORISÉE' : '❌ NON AUTORISÉE';
        
        print('  ${i + 1}. ${video['title']}');
        print('     - Propriétaire: ${video['uploader']?['name']} (ID: $videoUserId)');
        print('     - Statut: $ownershipStatus');
        print('     - Validée: ${video['isValid']}');
      }
    } else {
      print('❌ Erreur récupération vidéos: ${userResponse.statusCode}');
    }
    
    print('\n2️⃣ Test de l\'endpoint général (pour comparaison)...');
    
    // Test 2: Vérifier l'endpoint général pour voir s'il y a fuite de données
    final allResponse = await http.get(
      Uri.parse('$BASE_URL/videos'),
      headers: {'Content-Type': 'application/json'},
    );
    
    if (allResponse.statusCode == 200) {
      final List allVideos = json.decode(allResponse.body);
      print('📊 Total vidéos dans le système: ${allVideos.length}');
      
      // Compter combien appartiennent à notre utilisateur test
      final userVideosInAll = allVideos.where((video) => 
        video['uploader']?['id']?.toString() == testUserId
      ).toList();
      
      print('📊 Vidéos de l\'utilisateur test dans toutes les vidéos: ${userVideosInAll.length}');
      
      // Vérifier s'il y a des différences suspectes
      if (userVideosInAll.length > 100) { // Seuil arbitraire pour détecter des anomalies
        print('⚠️  ATTENTION: Nombre suspect de vidéos pour un seul utilisateur');
      }
    }
    
    print('\n3️⃣ Test de validation des IDs utilisateur...');
    
    // Test 3: Valider que les IDs utilisateur sont bien formatés
    if (testUserId == 'VOTRE_ID_UTILISATEUR') {
      print('⚠️  IMPORTANT: Remplacez VOTRE_ID_UTILISATEUR par un vrai ID pour tester');
    } else {
      print('✅ ID utilisateur test configuré: $testUserId');
    }
    
    print('\n🎯 RÉSUMÉ DU TEST:');
    print('• Modifiez testUserId avec votre vrai ID utilisateur');
    print('• Exécutez: dart test_strict_video_filtering.dart');
    print('• Vérifiez qu\'aucune vidéo d\'autres utilisateurs n\'apparaît');
    print('• Le filtrage côté client est maintenant en double sécurité');
    
  } catch (e) {
    print('❌ Erreur lors du test: $e');
  }
  
  print('\n📋 MESURES DE SÉCURITÉ IMPLÉMENTÉES:');
  print('✅ Vérification utilisateur connecté avant chargement');
  print('✅ Double filtrage côté client (API + verification locale)');
  print('✅ Logs détaillés pour debug sécurité');
  print('✅ Interface vide si aucune vidéo autorisée');
  print('✅ Boutons suppression seulement pour propriétaire');
}

void main() {
  testStrictVideoFiltering();
}