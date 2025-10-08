import 'package:_3ilm_nafi3/constants.dart';
import 'package:_3ilm_nafi3/services/video_service.dart';
import 'package:_3ilm_nafi3/utils/nom_respectueux.dart';
import 'package:_3ilm_nafi3/widgets/robust_network_image.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/video.dart';

// Retirer la fonction main ici, elle doit être dans main.dart
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await NotificationService.initialize();
//   runApp(MyApp());
// }

class MyVideosPage extends StatefulWidget {
  @override
  _MyVideosPageState createState() => _MyVideosPageState();
}

class _MyVideosPageState extends State<MyVideosPage> {
  List<Video> myVideos = [];
  String? loggedID;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadMyVideos();
  }

  Future<void> loadMyVideos() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    loggedID = prefs.getString('loggedID');

    print('🔍 Chargement des vidéos pour l\'utilisateur: $loggedID');

    // 🔒 SÉCURITÉ : Vérifier que l'utilisateur est connecté
    if (loggedID == null || loggedID!.isEmpty) {
      print('❌ Erreur: Aucun utilisateur connecté');
      setState(() {
        myVideos = [];
        isLoading = false;
      });
      return;
    }

    try {
      // Utiliser VideoService pour récupérer les vidéos de l'utilisateur
      final allUserVideos = await VideoService.getUserVideos();
      
      print('📊 Total vidéos récupérées depuis l\'API: ${allUserVideos.length}');
      
      // 🔒 SÉCURITÉ : Double filtrage pour s'assurer qu'on ne montre QUE les vidéos de l'utilisateur connecté
      final myOnlyVideos = allUserVideos.where((video) {
        final videoUserId = video.uploader['id']?.toString();
        final isMyVideo = videoUserId == loggedID;
        
        if (!isMyVideo) {
          print('⚠️ SÉCURITÉ: Vidéo filtrée - "${video.title}" appartient à ${videoUserId}, pas à ${loggedID}');
        }
        
        return isMyVideo;
      }).toList();
      
      print('🔒 Vidéos après filtrage sécurité: ${myOnlyVideos.length}');
      
      setState(() {
        myVideos = myOnlyVideos;
        
        print('✅ Mes vidéos: ${myVideos.length}');
        
        // Debug: afficher les infos des vidéos avec leur statut
        for (int i = 0; i < myVideos.length; i++) {
          final video = myVideos[i];
          print('  ${i + 1}. ${video.title}');
          print('     - Image: ${video.imageUrl ?? "null"}');
          print('     - Valid: ${video.isValid}');
          print('     - Uploader: ${video.uploader['name'] ?? 'Utilisateur inconnu'}');
          print('     - Status: ${video.isValid ? "✅ Validée" : "⏳ En attente"}');
        }
        
        isLoading = false;
      });
    } catch (e) {
      print('❌ Erreur lors du chargement des vidéos: $e');
      setState(() => isLoading = false);
    }
  }

  Future<void> deleteVideo(String id, String uploaderUserId) async {
    // Vérifier que l'utilisateur connecté peut supprimer cette vidéo
    if (loggedID == null || loggedID != uploaderUserId) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Erreur: Vous ne pouvez supprimer que vos propres vidéos')),
      );
      return;
    }

    // Afficher confirmation avant suppression
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Confirmer la suppression'),
        content: Text('Êtes-vous sûr de vouloir supprimer cette vidéo ? Cette action est irréversible.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Supprimer'),
          ),
        ],
      ),
    );

    if (shouldDelete != true) return;

    try {
      final response = await http.delete(
        Uri.parse("https://3ilmnafi3.digilocx.fr/api/videos/$id"),
        headers: {
          'Content-Type': 'application/json',
          'userId': loggedID!, // Ajouter l'ID utilisateur dans les headers pour vérification côté serveur
        },
      );
      
      if (response.statusCode == 200) {
        setState(() {
          myVideos.removeWhere((video) => video.id == id);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('✅ Vidéo supprimée avec succès')),
        );
      } else if (response.statusCode == 403) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Accès refusé: Cette vidéo ne vous appartient pas')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Erreur serveur. Veuillez réessayer plus tard.')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Erreur de connexion: $e')),
      );
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.video_library_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          SizedBox(height: 16),
          Text(
            'Aucune vidéo',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Vous n\'avez pas encore uploadé de vidéos.',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.add_circle_outline),
            label: Text('Uploader une vidéo'),
            style: ElevatedButton.styleFrom(
              backgroundColor: green,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Mes vidéos')),
      body:
          isLoading
              ? Center(child: CircularProgressIndicator(color: green,))
              : myVideos.isEmpty
                  ? _buildEmptyState()
                  : GridView.builder(
                padding: EdgeInsets.all(8),
                itemCount: myVideos.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 9 / 16,
                ),
                itemBuilder: (context, index) {
                  final video = myVideos[index];
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 7,
                        child: Stack(
                          children: [
                            Container(
                              width: double.infinity,
                              height: double.infinity,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                color: Colors.grey.shade300,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 4,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: RobustNetworkImage(
                                  imageUrl: video.imageUrl,
                                  width: double.infinity,
                                  height: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            
                            // Indicateur de statut de validation
                            Positioned(
                              top: 4,
                              left: 4,
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: video.isValid ? Colors.green : Colors.orange,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  video.isValid ? 'Validée' : 'En attente',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            
                            // Bouton de suppression (seulement si c'est la vidéo de l'utilisateur connecté)
                            if (loggedID != null && video.uploader['id'] == loggedID)
                              Positioned(
                                top: 4,
                                right: 4,
                                child: IconButton(
                                  icon: Icon(Icons.cancel, color: Colors.white),
                                  onPressed:
                                    () => showDialog(
                                      context: context,
                                      builder:
                                          (context) => AlertDialog(
                                            title: Text('Supprimer'),
                                            content: Text(
                                              'Voulez-vous supprimer cette vidéo?',
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed:
                                                    () => Navigator.pop(
                                                      context,
                                                    ), 
                                                child: Text('Annuler',style: TextStyle(color: Colors.black),),
                                              ),
                                              TextButton(
                                                onPressed: () {
                                                  Navigator.pop(
                                                    context,
                                                  ); 
                                                  deleteVideo(
                                                    video.id,
                                                    video.uploader['id'] ?? '',
                                                  ); 
                                                },
                                                child: Text(
                                                  'Supprimer',
                                                  style: TextStyle(
                                                    color: Colors.red,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 4),
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Flexible(
                              child: Text(
                                video.title,
                                style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                              ),
                            ),
                            SizedBox(height: 2),
                            Flexible(
                              child: Text(
                                afficherNomRespectueux(
                                  video.uploader['name'] ?? 'Utilisateur inconnu',
                                  video.uploader['genre'] ?? 'homme', // valeur par défaut si absent
                                ),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey[600],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
    );
  }
}

// Supprimer la classe NotificationService d'ici, elle doit être dans lib/services/notification_service.dart
// Supprimer aussi la fonction afficherNomRespectueux d'ici, elle doit être dans lib/utils/nom_respectueux.dart
