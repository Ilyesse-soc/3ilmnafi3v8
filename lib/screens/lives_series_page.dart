/*import 'dart:async'; // Ajouté pour TimeoutException
import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart'; // Ajouté pour détecter la plateforme
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const _bgGradientStart = Color(0xFF0F1724);
const _bgGradientEnd = Color(0xFF071226);
const _accent = Color(0xFF1C8B6C);
const _glassColor = Colors.white24;

class SerieDetailPage extends StatelessWidget {
  final String title;
  final String image;
  const SerieDetailPage({required this.title, required this.image, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_bgGradientStart, _bgGradientEnd],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
              child: Column(
                children: [
                  Hero(
                    tag: title,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: image.startsWith('http')
                          ? Image.network(image, height: 300, width: double.infinity, fit: BoxFit.cover)
                          : Image.asset(image, height: 300, width: double.infinity, fit: BoxFit.cover),
                    ),
                  ),
                  SizedBox(height: 22),
                  _GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Détails',
                                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                            Row(children: [
                              Icon(Icons.access_time, color: Colors.white70, size: 18),
                              SizedBox(width: 6),
                              Text('45 min', style: TextStyle(color: Colors.white70)),
                            ])
                          ],
                        ),
                        SizedBox(height: 12),
                        Text('Description courte. Ici on met un pitch rapide et percutant.',
                            style: TextStyle(color: Colors.white70)),
                        SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _Tag('Développement'),
                            _Tag('Cloud'),
                            _Tag('Sécurité'),
                          ],
                        ),
                        SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _accent,
                                  padding: EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                onPressed: () {},
                                icon: Icon(Icons.play_arrow),
                                label: Text('Lancer la série'),
                              ),
                            ),
                            SizedBox(width: 12),
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: Colors.white24),
                                padding: EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              onPressed: () {},
                              child: Icon(Icons.bookmark_border, color: Colors.white),
                            )
                          ],
                        )
                      ],
                    ),
                  ),
                  SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.all(18.0),
                    child:
                        Text('© 3ilmTV • Tout droit réservé', style: TextStyle(color: Colors.white24), textAlign: TextAlign.center),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LivesSeriesPage extends StatefulWidget {
  @override
  _LivesSeriesPageState createState() => _LivesSeriesPageState();
}

class _LivesSeriesPageState extends State<LivesSeriesPage> with SingleTickerProviderStateMixin {
  // Pour la persistance locale des vidéos de l'étudiant (ramène depuis API ou stock local)
  List<Map<String, dynamic>> studentVideos = [];

  // Contrôleurs pour le formulaire CRUD
  final _videoTitleController = TextEditingController();
  final _videoBioController = TextEditingController();
  final _videoNameController = TextEditingController();
  String? _videoImagePath;

  // Identifiants par défaut demandés (dev only)
  final _idController = TextEditingController(text: 'talib@3ilm');
  final _passwordController = TextEditingController(text: 'salafsfrenchaccount');

  bool _isAuthenticated = false;
  String? _error;
  String? _currentUserId; // ID de l'utilisateur connecté

  // mock data local pour la demo. chaque série a un id pour l'upload et un champ 'video' (url)
  List<Map<String, String>> seriesList = List.generate(
    8,
    (i) => {
      'id': '${i + 1}',
      'title': 'Série ${i + 1} - Concepts avancés',
      'image': 'https://picsum.photos/seed/serie$i/600/400',
      'video': '' // vide par défaut, remplacé après upload
    },
  );

  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(vsync: this, duration: Duration(seconds: 2))..repeat(reverse: true);
    fetchStudentVideos();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _idController.dispose();
    _passwordController.dispose();
    _videoTitleController.dispose();
    _videoBioController.dispose();
    _videoNameController.dispose();
    super.dispose();
  }

  String _backendHost() {
    if (kIsWeb) return 'http://localhost:3000';
    try {
      if (Platform.isAndroid) return 'http://10.0.2.2:3000'; // Android emulator
      if (Platform.isIOS) return 'http://localhost:3000'; // iOS simulator shares host
    } catch (_) {}
    // Par défaut (Windows/Mac/Linux ou device physique) : utiliser IP de la machine hôte si nécessaire.
    return 'http://localhost:3000';
  }

  Future<void> fetchStudentVideos() async {
    if (_currentUserId == null) return; // Ne pas récupérer les vidéos si pas connecté
    
    final url = Uri.parse('${_backendHost()}/api/student-videos?userId=${_currentUserId}');
    try {
      final res = await http.get(url).timeout(Duration(seconds: 5));
      if (res.statusCode == 200) {
        final List<dynamic> data = json.decode(res.body);
        if (!mounted) return;
        // Filtrer seulement les vidéos de l'utilisateur connecté
        final userVideos = data.where((video) => video['userId'] == _currentUserId).toList();
        setState(() => studentVideos = userVideos.map((e) => Map<String, dynamic>.from(e)).toList());
      } else {
        debugPrint('Fetch videos failed: ${res.statusCode}');
      }
    } on SocketException catch (e) {
      debugPrint('SocketException: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Impossible de joindre le backend. Vérifie que le serveur tourne et l\'URL.')),
      );
    } on TimeoutException {
      debugPrint('Timeout fetching student videos');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Temps d\'attente dépassé. Backend lent ou inaccessible.')));
    } catch (e) {
      debugPrint('Erreur fetchStudentVideos: $e');
    }
  }

  void _login() {
    setState(() => _error = null);
    if (_idController.text.isEmpty || _passwordController.text.isEmpty) {
      setState(() => _error = 'Veuillez remplir tous les champs.');
      return;
    }
    if (_idController.text == 'talib@3ilm' && _passwordController.text == 'salafsfrenchaccount') {
      setState(() {
        _isAuthenticated = true;
        _error = null;
        _currentUserId = _idController.text; // Stocker l'ID utilisateur
      });
      Navigator.of(context).pop();
      // Récupérer les vidéos de l'utilisateur après connexion
      fetchStudentVideos();
    } else {
      setState(() => _error = 'Identifiant ou mot de passe incorrect.');
    }
  }

  Future<void> uploadStudentVideo(String videoPath) async {
    if (_currentUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: utilisateur non connecté')));
      return;
    }

    try {
      var request = http.MultipartRequest('POST', Uri.parse('${_backendHost()}/api/student-videos'));
      request.fields['title'] = _videoTitleController.text;
      request.fields['bio'] = _videoBioController.text;
      request.fields['name'] = _videoNameController.text;
      request.fields['userId'] = _currentUserId!; // Ajouter l'ID utilisateur
      request.files.add(await http.MultipartFile.fromPath('video', videoPath));
      if (_videoImagePath != null) {
        request.files.add(await http.MultipartFile.fromPath('image', _videoImagePath!));
      }
      final streamedResponse = await request.send();
      if (streamedResponse.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Vidéo uploadée !')));
        await fetchStudentVideos();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur upload vidéo (${streamedResponse.statusCode})')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e')));
    } finally {
      _videoTitleController.clear();
      _videoBioController.clear();
      _videoNameController.clear();
      _videoImagePath = null;
    }
  }

  // Supprimer une vidéo (seulement si elle appartient à l'utilisateur connecté)
  Future<void> deleteStudentVideo(String videoId, String videoUserId) async {
    if (_currentUserId == null || _currentUserId != videoUserId) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: vous ne pouvez supprimer que vos propres vidéos')),
      );
      return;
    }

    try {
      final url = Uri.parse('${_backendHost()}/api/student-videos/$videoId?userId=${_currentUserId}');
      final res = await http.delete(url);
      if (res.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Vidéo supprimée !')));
        await fetchStudentVideos(); // Rafraîchir la liste
      } else {
        final errorMsg = res.statusCode == 403 
            ? 'Vous ne pouvez supprimer que vos propres vidéos'
            : 'Erreur suppression vidéo (${res.statusCode})';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMsg)),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e')));
    }
  }

  // Afficher une boîte de dialogue de confirmation avant suppression
  void _showDeleteConfirmDialog(String videoId, String videoUserId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Confirmer la suppression'),
        content: Text('Êtes-vous sûr de vouloir supprimer cette vidéo ? Cette action est irréversible.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              deleteStudentVideo(videoId, videoUserId);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  // Pick an image file for thumbnail
  Future<void> _pickImage() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result != null && result.files.single.path != null) {
      setState(() {
        _videoImagePath = result.files.single.path;
      });
    }
  }

  // Pick a video and open info dialog (then upload)
  Future<void> _uploadVideoForSeries(int index) async {
    try {
      final result = await FilePicker.platform.pickFiles(type: FileType.video);
      if (result == null) return;
      final path = result.files.single.path;
      if (path == null) return;
      // Open dialog to add metadata, then call uploadStudentVideo
      _showVideoInfoDialog(path);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e')));
    }
  }

  void _showVideoInfoDialog(String videoPath) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Ajouter les infos de la vidéo'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: _videoNameController, decoration: InputDecoration(labelText: 'Nom')),
              TextField(controller: _videoTitleController, decoration: InputDecoration(labelText: 'Titre')),
              TextField(controller: _videoBioController, decoration: InputDecoration(labelText: 'Biographie')),
              SizedBox(height: 12),
              _videoImagePath != null
                  ? Image.file(File(_videoImagePath!), height: 80)
                  : Container(height: 80, color: Colors.grey[200], child: Center(child: Text('Aucune image'))),
              TextButton.icon(
                icon: Icon(Icons.image),
                label: Text('Choisir une image'),
                onPressed: () async {
                  await _pickImage();
                  // refresh the dialog UI after picking
                  (ctx as Element).markNeedsBuild();
                },
              ),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            child: Text('Enregistrer'),
            onPressed: () {
              Navigator.of(ctx).pop();
              uploadStudentVideo(videoPath);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalCards = _isAuthenticated ? seriesList.length + studentVideos.length : seriesList.length;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('3ilmTV', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            onPressed: () {},
            icon: Icon(Icons.settings, color: Colors.white70),
          )
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient:
              LinearGradient(colors: [_bgGradientStart, _bgGradientEnd], begin: Alignment.topLeft, end: Alignment.bottomRight),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Lives', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
                    ScaleTransition(
                      scale: Tween(begin: 0.96, end: 1.06).animate(CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut)),
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: _accent, shape: StadiumBorder()),
                        icon: Icon(Icons.videocam),
                        label: Text('Lancer un live'),
                        onPressed: () => _showLogin(context),
                      ),
                    )
                  ],
                ),
              ),

              SizedBox(
                height: 220,
                child: ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  scrollDirection: Axis.horizontal,
                  itemCount: totalCards,
                  itemBuilder: (context, i) {
                    if (i < seriesList.length) {
                      // séries classiques
                      final s = seriesList[i];
                      final hasVideo = (s['video'] ?? '').isNotEmpty;
                      return GestureDetector(
                        onTap: () =>
                            Navigator.push(context, MaterialPageRoute(builder: (_) => SerieDetailPage(title: s['title']!, image: hasVideo ? s['video']! : s['image']!))),
                        child: Container(
                          width: 320,
                          margin: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: hasVideo
                                    ? _VideoBox(url: s['video']!)
                                    : ColorFiltered(
                                        colorFilter: ColorFilter.mode(Colors.black26, BlendMode.darken),
                                        child: Image.network(s['image']!, height: double.infinity, width: double.infinity, fit: BoxFit.cover),
                                      ),
                              ),
                              Positioned.fill(
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      gradient: LinearGradient(colors: [Colors.transparent, Colors.black38], begin: Alignment.topCenter, end: Alignment.bottomCenter),
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                left: 16,
                                bottom: 16,
                                child: Row(
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(s['title']!, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                                        SizedBox(height: 6),
                                        Row(
                                          children: [
                                            ElevatedButton(
                                              onPressed: () => Navigator.push(context,
                                                  MaterialPageRoute(builder: (_) => SerieDetailPage(title: s['title']!, image: hasVideo ? s['video']! : s['image']!))),
                                              child: Text('Voir'),
                                            ),
                                            SizedBox(width: 8),
                                            if (_isAuthenticated)
                                              ElevatedButton.icon(
                                                onPressed: () => _uploadVideoForSeries(i),
                                                icon: Icon(Icons.upload_file),
                                                label: Text('Uploader vidéo'),
                                                style: ElevatedButton.styleFrom(backgroundColor: Colors.white12),
                                              ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              )
                            ],
                          ),
                        ),
                      );
                    } else {
                      // vidéos de l'étudiant
                      final v = studentVideos[i - seriesList.length];
                      final videoUrl = v['video']?.toString() ?? '';
                      final hasVideo = videoUrl.isNotEmpty;
                      return Container(
                        width: 320,
                        margin: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: hasVideo ? _VideoBox(url: videoUrl) : Container(color: Colors.black12),
                            ),
                            Positioned(
                              left: 16,
                              bottom: 16,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(v['title'] ?? '', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                                  SizedBox(height: 6),
                                  Text(v['bio'] ?? '', style: TextStyle(color: Colors.white70, fontSize: 12)),
                                  SizedBox(height: 6),
                                  Text(v['name'] ?? '', style: TextStyle(color: Colors.white54, fontSize: 12)),
                                  SizedBox(height: 8),
                                  // Bouton de suppression seulement pour les vidéos de l'utilisateur connecté
                                  if (_isAuthenticated && v['userId'] == _currentUserId)
                                    ElevatedButton.icon(
                                      onPressed: () => _showDeleteConfirmDialog(v['id']?.toString() ?? '', v['userId']?.toString() ?? ''),
                                      icon: Icon(Icons.delete, size: 16, color: Colors.black),
                                      label: Text('Supprimer'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red[600],
                                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                      ),
                                    ),
                                  if (v['image'] != null && v['image'].toString().isNotEmpty)
                                    v['image'].toString().startsWith('http')
                                        ? Image.network(v['image'], height: 40)
                                        : Image.file(File(v['image']), height: 40),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                  },
                ),
              ),

              SizedBox(height: 18),
              // Espace étudiant
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18.0),
                child: _GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Espace étudiant', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                      SizedBox(height: 8),
                      Text(_isAuthenticated ? 'Connecté. Tu peux uploader des vidéos pour remplacer les séries.' : 'Connecte-toi pour uploader des vidéos.',
                          style: TextStyle(color: Colors.white70)),
                      SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: _accent),
                              onPressed: _isAuthenticated ? () {} : () => _showLogin(context),
                              child: Text(_isAuthenticated ? 'Gérer mes uploads' : 'Connexion étudiant'),
                            ),
                          ),
                        ],
                      ),
                      if (_isAuthenticated) ...[
                        SizedBox(height: 12),
                        Text('Mes séries', style: TextStyle(color: Colors.white70)),
                        SizedBox(height: 8),
                        SizedBox(
                          height: 90,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: seriesList.length,
                            itemBuilder: (context, i) {
                              final s = seriesList[i];
                              final hasVideo = (s['video'] ?? '').isNotEmpty;
                              return Container(
                                width: 180,
                                margin: EdgeInsets.only(right: 12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: hasVideo ? _VideoBox(url: s['video']!) : Image.network(s['image']!, width: double.infinity, fit: BoxFit.cover),
                                      ),
                                    ),
                                    SizedBox(height: 6),
                                    Row(
                                      children: [
                                        Expanded(child: Text(s['title']!, style: TextStyle(color: Colors.white70, fontSize: 12), overflow: TextOverflow.ellipsis)),
                                        IconButton(onPressed: () => _uploadVideoForSeries(i), icon: Icon(Icons.upload_file, color: Colors.white70)),
                                      ],
                                    )
                                  ],
                                ),
                              );
                            },
                          ),
                        )
                      ]
                    ],
                  ),
                ),
              ),
              SizedBox(height: 12),
              Expanded(child: SizedBox()),
              Padding(
                padding: const EdgeInsets.all(18.0),
                child: Text('© 3ilmTV • Tout droit réservé', style: TextStyle(color: Colors.white24), textAlign: TextAlign.center),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLogin(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: _GlassCard(
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('Connexion étudiant', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              TextField(controller: _idController, decoration: InputDecoration(hintText: 'Identifiant', hintStyle: TextStyle(color: Colors.white54), filled: true, fillColor: Colors.white12, border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none))),
              SizedBox(height: 8),
              TextField(controller: _passwordController, obscureText: true, decoration: InputDecoration(hintText: 'Mot de passe', hintStyle: TextStyle(color: Colors.white54), filled: true, fillColor: Colors.white12, border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none))),
              if (_error != null) ...[
                SizedBox(height: 8),
                Text(_error!, style: TextStyle(color: Colors.redAccent)),
              ],
              SizedBox(height: 12),
              ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: _accent), onPressed: _login, child: Text('Connexion'))
            ]),
          ),
        ),
      ),
    );
  }
}

// Widget pour afficher une vidéo (remplace la box image si upload)
class _VideoBox extends StatelessWidget {
  final String url;
  const _VideoBox({required this.url, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.play_circle_fill, color: Colors.white, size: 64),
          SizedBox(height: 8),
          Text('Vidéo uploadée', style: TextStyle(color: Colors.white)),
          Text(url, style: TextStyle(color: Colors.white54, fontSize: 10), overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

// Widgets utilitaires
class _GlassCard extends StatelessWidget {
  final Widget child;
  const _GlassCard({required this.child, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _glassColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white12),
            boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 12, offset: Offset(0, 6))],
          ),
          child: child,
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String text;
  const _Tag(this.text, {Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: Colors.white10),
      child: Text(text, style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600, fontSize: 12)),
    );
  }
}
*/


// Nouveau code - Page d'attente 3ilmTV

import 'package:flutter/material.dart';

// Alias pour que main.dart puisse utiliser LivesSeriesPage
class LivesSeriesPage extends StatefulWidget {
  const LivesSeriesPage({Key? key}) : super(key: key);

  @override
  State<LivesSeriesPage> createState() => _LivesSeriesPageState();
}

class _LivesSeriesPageState extends State<LivesSeriesPage> {
  @override
  Widget build(BuildContext context) {
    return const IlmTvHomePage();
  }
}

class IlmTvHomePage extends StatefulWidget {
  const IlmTvHomePage({Key? key}) : super(key: key);

  @override
  State<IlmTvHomePage> createState() => _IlmTvHomePageState();
}

class _IlmTvHomePageState extends State<IlmTvHomePage>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _scaleController;
  late AnimationController _rotateController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotateAnimation;
  bool _isExpanded = false;

  final List<Map<String, dynamic>> _checkpoints = [
    {
      'icon': Icons.video_library,
      'title': 'Vidéos Islamiques',
      'subtitle': 'Bientôt des vidéos avec des étudiants islamiques',
      'color': Colors.green,
    },
    {
      'icon': Icons.playlist_play,
      'title': 'Playlists Éducatives',
      'subtitle': 'Collections de cours organisés par thème',
      'color': Colors.teal,
    },
    {
      'icon': Icons.school,
      'title': 'Étudiants en Sciences Islamiques',
      'subtitle': 'Profitez de l\'enseignement authentique',
      'color': Colors.blue,
    },
    {
      'icon': Icons.mosque,
      'title': 'Cours de Tawhid & Fiqh',
      'subtitle': 'Apprenez les bases de votre religion',
      'color': Colors.amber,
    },
    
  ];

  @override
  void initState() {
    super.initState();

    // Animation de fondu
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );

    // Animation d'échelle
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );

    // Animation de rotation subtile
    _rotateController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);
    _rotateAnimation = Tween<double>(begin: -0.02, end: 0.02).animate(
      CurvedAnimation(parent: _rotateController, curve: Curves.easeInOut),
    );

    // Démarrage des animations
    _fadeController.forward();
    _scaleController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _scaleController.dispose();
    _rotateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.green.shade50,
              Colors.teal.shade50,
              Colors.blue.shade50,
            ],
          ),
          image: DecorationImage(
            image: AssetImage("assets/images/title.png"),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.white.withOpacity(0.9),
              BlendMode.lighten,
            ),
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // En-tête avec logo
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.withOpacity(0.3),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Image.asset('assets/images/logo.png'),
                      ),
                    ),
                    Text(
                      'بسم الله الرحمن الرحيم',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.green.shade700,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Animation du titre principal
                        FadeTransition(
                          opacity: _fadeAnimation,
                          child: ScaleTransition(
                            scale: _scaleAnimation,
                            child: AnimatedBuilder(
                              animation: _rotateAnimation,
                              builder: (context, child) {
                                return Transform.rotate(
                                  angle: _rotateAnimation.value,
                                  child: child,
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.all(30),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.green.withOpacity(0.3),
                                      blurRadius: 30,
                                      spreadRadius: 5,
                                    ),
                                  ],
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.play_circle_filled,
                                      size: 80,
                                      color: Colors.green.shade600,
                                    ),
                                    const SizedBox(height: 20),
                                    Text(
                                      '3ilmTv',
                                      style: TextStyle(
                                        fontSize: 48,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green.shade700,
                                        letterSpacing: 2,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 20,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.amber.shade100,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        'En Production',
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.amber.shade900,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 50),

                        // Bouton déroulant avec checkpoints
                        FadeTransition(
                          opacity: _fadeAnimation,
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(15),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 10,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                // Bouton principal
                                InkWell(
                                  onTap: () {
                                    setState(() {
                                      _isExpanded = !_isExpanded;
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Colors.green.shade600,
                                          Colors.teal.shade600,
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: const [
                                            Icon(
                                              Icons.stars,
                                              color: Colors.white,
                                              size: 28,
                                            ),
                                            SizedBox(width: 15),
                                            Text(
                                              'Découvrez nos projets',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                        AnimatedRotation(
                                          turns: _isExpanded ? 0.5 : 0,
                                          duration:
                                              const Duration(milliseconds: 300),
                                          child: const Icon(
                                            Icons.keyboard_arrow_down,
                                            color: Colors.white,
                                            size: 30,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                // Checkpoints déroulants
                                AnimatedCrossFade(
                                  firstChild: const SizedBox.shrink(),
                                  secondChild: Column(
                                    children: _checkpoints
                                        .asMap()
                                        .entries
                                        .map((entry) {
                                      int idx = entry.key;
                                      Map<String, dynamic> checkpoint =
                                          entry.value;

                                      return TweenAnimationBuilder<double>(
                                        duration: Duration(
                                            milliseconds: 300 + (idx * 100)),
                                        tween: Tween(
                                            begin: 0.0,
                                            end: _isExpanded ? 1.0 : 0.0),
                                        builder: (context, value, child) {
                                          return Opacity(
                                            opacity: value,
                                            child: Transform.translate(
                                              offset: Offset(
                                                  0, 20 * (1 - value)),
                                              child: child,
                                            ),
                                          );
                                        },
                                        child: Container(
                                          margin: const EdgeInsets.symmetric(
                                            horizontal: 15,
                                            vertical: 8,
                                          ),
                                          padding: const EdgeInsets.all(15),
                                          decoration: BoxDecoration(
                                            color:
                                                checkpoint['color'].withOpacity(0.1),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            border: Border.all(
                                              color: checkpoint['color']
                                                  .withOpacity(0.3),
                                              width: 2,
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.all(10),
                                                decoration: BoxDecoration(
                                                  color: checkpoint['color'],
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                                child: Icon(
                                                  checkpoint['icon'],
                                                  color: Colors.white,
                                                  size: 28,
                                                ),
                                              ),
                                              const SizedBox(width: 15),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      checkpoint['title'],
                                                      style: TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: checkpoint[
                                                            'color'],
                                                      ),
                                                    ),
                                                    const SizedBox(height: 5),
                                                    Text(
                                                      checkpoint['subtitle'],
                                                      style: TextStyle(
                                                        fontSize: 13,
                                                        color: Colors.grey[700],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Icon(
                                                Icons.check_circle,
                                                color: checkpoint['color'],
                                                size: 24,
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                  crossFadeState: _isExpanded
                                      ? CrossFadeState.showSecond
                                      : CrossFadeState.showFirst,
                                  duration: const Duration(milliseconds: 300),
                                ),

                                if (_isExpanded) const SizedBox(height: 10),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 30),

                        // Message de bénédiction
                        FadeTransition(
                          opacity: _fadeAnimation,
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 20),
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.8),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                color: Colors.green.shade200,
                                width: 2,
                              ),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.favorite,
                                  color: Colors.red.shade400,
                                  size: 30,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'Qu\'Allah nous accorde le savoir bénéfique',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontStyle: FontStyle.italic,
                                    color: Colors.green.shade800,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  'آمين يا رب العالمين',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green.shade700,
                                  ),
                                ),
                              ],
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
      ),
    );
  }
}
