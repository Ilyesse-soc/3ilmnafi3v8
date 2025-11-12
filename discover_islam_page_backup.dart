import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';

// Alias pour compatibilité avec main.dart
typedef DiscoverIslamPage = IbrahimPresentationPage;

class IbrahimPresentationPage extends StatefulWidget {
  const IbrahimPresentationPage({Key? key}) : super(key: key);

  @override
  State<IbrahimPresentationPage> createState() => _IbrahimPresentationPageState();
}

class _IbrahimPresentationPageState extends State<IbrahimPresentationPage>
    with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  final AudioPlayer _audioPlayer = AudioPlayer();
  
  // Contrôleurs d'animation
  late AnimationController _headerAnimController;
  late AnimationController _pulseController;
  late AnimationController _shimmerController;
  late AnimationController _floatingController;
  late Animation<double> _headerFadeIn;
  late Animation<Offset> _headerSlideIn;
  
  // État des vidéos
  List<bool> videosWatched = List.filled(6, false);
  VideoPlayerController? _currentVideoController;
  int? _currentPlayingVideo;
  
  // État utilisateur
  String? userChoice;
  bool hasConverted = false;
  bool shahadaCompleted = false;
  bool isPlayingAudio = false;
  bool _bioExpanded = false;

  // Couleurs avec effets
  final Color primaryGreen = const Color(0xFF1B7F5C);
  final Color lightGreen = const Color(0xFF2D8659);
  final Color accentOrange = const Color(0xFFFF8C42);
  final Color goldAccent = const Color(0xFFFFD700);
  final Color backgroundColor = const Color(0xFFF8F9FA);

  // Données des vidéos
  final List<Map<String, String>> videosData = [
    {
      'title': '🌍 La terre a-t-elle un créateur ?',
      'duration': '7min36',
      'emoji': '🌍',
      'description': 'Dans cette vidéo, le frère Ibrahim nous invite à méditer sur la beauté et la perfection de notre planète. Entre science et spiritualité, il pose la question essentielle : la Terre, avec tout son équilibre, peut-elle être le fruit du hasard ?',
      'path': 'assets/videos/mp4/video1.mp4'
    },
    {
      'title': '👤 Méditation sur le monde',
      'duration': '6min50',
      'emoji': '👤',
      'description': 'À travers cette méditation guidée, découvre comment l\'observation du monde qui nous entoure peut renforcer notre foi et éveiller nos cœurs à la présence d\'Allah dans chaque détail de la création.',
      'path': 'assets/videos/mp4/video2.mp4'
    },
    {
      'title': '🪐 Les signes d\'Allah dans l\'univers',
      'duration': '14min05',
      'emoji': '🪐',
      'description': 'Des galaxies aux océans, chaque élément de l\'univers témoigne de la grandeur du Créateur. Cette vidéo explore les signes d\'Allah visibles dans la nature, la science et l\'ordre cosmique, nous rappelant la puissance et la sagesse divines.',
      'path': 'assets/videos/mp4/video3.mp4'
    },
    {
      'title': '🌙 Découvrir l\'islam : foi, paix et lumière',
      'duration': '5min41',
      'emoji': '🌙',
      'description': 'Une introduction claire à l\'islam. Cette vidéo présente les fondements de la foi musulmane, ses valeurs de paix et de fraternité, et la lumière qu\'elle apporte à ceux qui cherchent le sens de la vie.',
      'path': 'assets/videos/mp4/video4.mp4'
    },
    {
      'title': '💬 De la recherche à la foi : interview avec Luca',
      'duration': '42min44',
      'emoji': '💬',
      'description': 'Un témoignage sincère et inspirant. Lucas partage son parcours de recherche spirituelle, sa conversion à l\'islam, ses échanges avec ses parents et les réponses qu\'il a trouvées dans la foi. Une discussion authentique pleine d\'émotions et de sagesse.',
      'path': 'assets/videos/mp4/video5.mp4'
    },
    {
      'title': '✨ Comment se convertir à l\'Islam ?',
      'duration': '2min25',
      'emoji': '✨',
      'description': 'Une courte vidéo explicative pour ceux qui souhaitent embrasser l\'islam. Étapes simples, sincérité du cœur, et compréhension de la "shahada" — un guide clair pour franchir ce pas spirituel vers la foi.',
      'path': 'assets/videos/mp4/video6.mp4'
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _setupAnimations();
  }

  void _setupAnimations() {
    // Animation d'entrée du header
    _headerAnimController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _headerFadeIn = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _headerAnimController, curve: Curves.easeIn),
    );
    _headerSlideIn = Tween<Offset>(
      begin: const Offset(0, -0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _headerAnimController,
      curve: Curves.elasticOut,
    ));

    // Animation de pulsation
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);

    // Animation shimmer
    _shimmerController = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    )..repeat();

    // Animation flottante
    _floatingController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    )..repeat(reverse: true);

    _headerAnimController.forward();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      for (int i = 0; i < 6; i++) {
        videosWatched[i] = prefs.getBool('video_${i + 1}_watched') ?? false;
      }
      userChoice = prefs.getString('user_choice');
      hasConverted = prefs.getBool('user_converted') ?? false;
      shahadaCompleted = prefs.getBool('shahada_completed') ?? false;
    });
  }

  Future<void> _saveVideoWatched(int index) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('video_${index + 1}_watched', true);
  }

  Future<void> _saveUserChoice(String choice) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_choice', choice);
    if (choice == 'oui') {
      await prefs.setBool('user_converted', true);
    }
  }

  Future<void> _saveShahadaCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('shahada_completed', true);
  }

  void _playVideo(int index) {
    print('🎬 Tentative de lecture de la vidéo $index');
    
    if (_currentVideoController != null) {
      _currentVideoController!.pause();
      _currentVideoController!.dispose();
    }

    // Pour le moment, utilisons des URLs de test ou simulons la lecture
    final String videoPath = videosData[index]['path']!;
    print('📁 Chemin de la vidéo: $videoPath');
    
    try {
      final controller = VideoPlayerController.asset(videoPath);
      controller.initialize().then((_) {
        print('✅ Vidéo initialisée avec succès');
        setState(() {
          _currentVideoController = controller;
          _currentPlayingVideo = index;
        });
        controller.play();

        controller.addListener(() {
          if (controller.value.position >= controller.value.duration) {
            _onVideoCompleted(index);
          }
        });
      }).catchError((error) {
        print('❌ Erreur lors de l\'initialisation de la vidéo: $error');
        // Simuler la lecture pour la démo
        _simulateVideoPlayback(index);
      });
    } catch (e) {
      print('❌ Erreur lors de la création du contrôleur vidéo: $e');
      // Simuler la lecture pour la démo
      _simulateVideoPlayback(index);
    }
  }

  // Méthode pour simuler la lecture vidéo en cas d'erreur
  void _simulateVideoPlayback(int index) {
    print('🎭 Simulation de la lecture vidéo $index');
    setState(() {
      _currentPlayingVideo = index;
    });
    
    // Simuler une durée de vidéo (ex: 3 secondes)
    Future.delayed(const Duration(seconds: 3), () {
      _onVideoCompleted(index);
    });
  }

  void _onVideoCompleted(int index) async {
    setState(() {
      videosWatched[index] = true;
    });
    await _saveVideoWatched(index);

    Future.delayed(const Duration(milliseconds: 800), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 1200),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  Future<void> _playShahadaAudio() async {
    setState(() => isPlayingAudio = true);
    await _audioPlayer.play(AssetSource('audio/shahada.mp3'));
    
    _audioPlayer.onPlayerComplete.listen((event) {
      setState(() => isPlayingAudio = false);
    });
  }

  Future<void> _pauseShahadaAudio() async {
    await _audioPlayer.pause();
    setState(() => isPlayingAudio = false);
  }

  void _completeShadaha() async {
    setState(() {
      shahadaCompleted = true;
      hasConverted = true;
    });
    await _saveShahadaCompleted();
    _showConversionDialog();
  }

  void _showConversionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => ScaleTransition(
        scale: CurvedAnimation(
          parent: _pulseController,
          curve: Curves.elasticOut,
        ),
        child: AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          content: Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TweenAnimationBuilder(
                  duration: const Duration(milliseconds: 800),
                  tween: Tween<double>(begin: 0, end: 1),
                  builder: (context, double value, child) {
                    return Transform.scale(
                      scale: value,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [goldAccent, accentOrange],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: goldAccent.withOpacity(0.5),
                              blurRadius: 30,
                              spreadRadius: 10,
                            ),
                          ],
                        ),
                        child: const Icon(Icons.star, size: 60, color: Colors.white),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),
                ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    colors: [primaryGreen, lightGreen],
                  ).createShader(bounds),
                  child: const Text(
                    'Allah Akbar ! 🎉',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Bienvenue à toi en Islam !\n\nQu\'Allah fasse de toi une clé de bien pour les musulmans, Amin !',
                  style: TextStyle(
                    color: Colors.grey[800],
                    fontSize: 18,
                    height: 1.8,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                _buildAnimatedButton(
                  text: 'Al Hamdoulillah',
                  color: primaryGreen,
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _currentVideoController?.dispose();
    _audioPlayer.dispose();
    _headerAnimController.dispose();
    _pulseController.dispose();
    _shimmerController.dispose();
    _floatingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          _buildAnimatedAppBar(),
          SliverToBoxAdapter(
            child: Column(
              children: [
                _buildBiographySection(),
                _buildVideosSection(),
                if (videosWatched[5] && userChoice == null) 
                  _buildConversionQuestion(),
                if (userChoice == 'oui' && !shahadaCompleted) 
                  _buildShahadaSection(),
                if (userChoice == 'info' && !hasConverted) 
                  _buildReadyButton(),
                const SizedBox(height: 60),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // AppBar animé avec effet de parallaxe
  Widget _buildAnimatedAppBar() {
    return SliverAppBar(
      expandedHeight: 250,
      floating: false,
      pinned: true,
      backgroundColor: primaryGreen,
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: true,
        title: AnimatedBuilder(
          animation: _shimmerController,
          builder: (context, child) {
            return ShaderMask(
              shaderCallback: (bounds) {
                return LinearGradient(
                  colors: [Colors.white, goldAccent, Colors.white],
                  stops: [
                    _shimmerController.value - 0.3,
                    _shimmerController.value,
                    _shimmerController.value + 0.3,
                  ],
                  tileMode: TileMode.mirror,
                ).createShader(bounds);
              },
              child: const Text(
                'Frère Ibrahim',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                ),
              ),
            );
          },
        ),
        background: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    primaryGreen,
                    lightGreen,
                    primaryGreen.withOpacity(0.8),
                  ],
                ),
              ),
            ),
            // Effet de particules animées
            ...List.generate(20, (index) {
              return AnimatedBuilder(
                animation: _floatingController,
                builder: (context, child) {
                  final double offset = math.sin(
                    (_floatingController.value * 2 * math.pi) + (index * 0.5),
                  ) * 30;
                  return Positioned(
                    left: (index * 25) % MediaQuery.of(context).size.width,
                    top: 50 + offset,
                    child: Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.3),
                        boxShadow: [
                          BoxShadow(
                            color: goldAccent.withOpacity(0.5),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  // Section Biographie animée
  Widget _buildBiographySection() {
    return FadeTransition(
      opacity: _headerFadeIn,
      child: SlideTransition(
        position: _headerSlideIn,
        child: Container(
          margin: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.white, backgroundColor],
            ),
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: primaryGreen.withOpacity(0.2),
                blurRadius: 30,
                spreadRadius: 5,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              // Avatar avec effet de glow
              Padding(
                padding: const EdgeInsets.all(24),
                child: AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    return Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            accentOrange,
                            goldAccent,
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: accentOrange.withOpacity(0.6 * _pulseController.value),
                            blurRadius: 30,
                            spreadRadius: 10,
                          ),
                        ],
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                        child: CircleAvatar(
                          radius: 70,
                          backgroundColor: primaryGreen.withOpacity(0.1),
                          child: Icon(Icons.person, size: 90, color: primaryGreen),
                        ),
                      ),
                    );
                  },
                ),
              ),
              // Nom avec effet shimmer
              AnimatedBuilder(
                animation: _shimmerController,
                builder: (context, child) {
                  return ShaderMask(
                    shaderCallback: (bounds) {
                      return LinearGradient(
                        colors: [primaryGreen, lightGreen, accentOrange, primaryGreen],
                        stops: [
                          _shimmerController.value - 0.3,
                          _shimmerController.value,
                          _shimmerController.value + 0.1,
                          _shimmerController.value + 0.3,
                        ],
                        tileMode: TileMode.mirror,
                      ).createShader(bounds);
                    },
                    child: const Text(
                      'Ibrahim Abou al Qasim',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [accentOrange.withOpacity(0.2), goldAccent.withOpacity(0.2)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '📚 Étudiant, enseignant et conférencier',
                  style: TextStyle(
                    color: primaryGreen,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 24),
              // Contenu biographie avec animation expand/collapse
              AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeInOut,
                child: Column(
                  children: [
                    _buildBioContent(),
                    InkWell(
                      onTap: () => setState(() => _bioExpanded = !_bioExpanded),
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 20),
                        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [primaryGreen, lightGreen],
                          ),
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: [
                            BoxShadow(
                              color: primaryGreen.withOpacity(0.4),
                              blurRadius: 15,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _bioExpanded ? 'Voir moins' : 'En savoir plus',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            AnimatedRotation(
                              turns: _bioExpanded ? 0.5 : 0,
                              duration: const Duration(milliseconds: 300),
                              child: const Icon(
                                Icons.keyboard_arrow_down,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBioContent() {
    return AnimatedSize(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBioSection(
              '📖 Biographie',
              'Pierre Ibrahim Abou al Qasim est un étudiant, enseignant et conférencier francophone engagé dans la transmission du savoir islamique authentique.\n\nConverti à l\'Islam en 2004, il a consacré plusieurs années à l\'étude et à la diffusion de la science religieuse, suivant le Coran et la Sounnah avec la compréhension des pieux prédécesseurs.',
            ),
            if (_bioExpanded) ...[
              const SizedBox(height: 20),
              _buildBioSection(
                '🎓 Formation académique',
                'Il a étudié à l\'Université Islamique de Médine de 2015 à 2023 :',
              ),
              _buildDiploma('Diplôme de l\'Institut de langue arabe de Médine', '2017'),
              _buildDiploma('Diplôme du lycée de Médine', '2019'),
              _buildDiploma('Licence de la faculté de Daʿwah et des fondements de la religion', '2023'),
              const SizedBox(height: 12),
              _buildInfoCard(
                'Actuellement, il poursuit ses études en Égypte, approfondissant ses connaissances dans les sciences religieuses.',
              ),
              const SizedBox(height: 20),
              _buildBioSection(
                '🌟 Engagement et transmission',
                'Fondateur de l\'Institut Al-Madinah, il œuvre à la formation d\'étudiants francophones désireux d\'apprendre la langue arabe.\n\nÀ travers sa chaîne "Apprendre l\'Islam facilement", il met à disposition du public francophone des vidéos pédagogiques simplifiées sur l\'islam, destinées à faciliter l\'accès à la connaissance et à encourager la mise en pratique.',
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBioSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: accentOrange,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          content,
          style: TextStyle(
            color: Colors.grey[700],
            fontSize: 16,
            height: 1.8,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }

  Widget _buildDiploma(String text, String year) {
    return TweenAnimationBuilder(
      duration: const Duration(milliseconds: 800),
      tween: Tween<double>(begin: 0, end: 1),
      builder: (context, double value, child) {
        return Transform.translate(
          offset: Offset(50 * (1 - value), 0),
          child: Opacity(
            opacity: value,
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    primaryGreen.withOpacity(0.1),
                    lightGreen.withOpacity(0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: primaryGreen.withOpacity(0.3), width: 2),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [goldAccent, accentOrange],
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: goldAccent.withOpacity(0.4),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.school, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          text,
                          style: TextStyle(
                            color: Colors.grey[800],
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          year,
                          style: TextStyle(
                            color: accentOrange,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoCard(String text) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: accentOrange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: accentOrange.withOpacity(0.3), width: 2),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: accentOrange, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: Colors.grey[800],
                fontSize: 15,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Section vidéos avec animations d'apparition
  Widget _buildVideosSection() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedBuilder(
            animation: _shimmerController,
            builder: (context, child) {
              return ShaderMask(
                shaderCallback: (bounds) {
                  return LinearGradient(
                    colors: [primaryGreen, accentOrange, primaryGreen],
                    stops: [
                      _shimmerController.value - 0.3,
                      _shimmerController.value,
                      _shimmerController.value + 0.3,
                    ],
                    tileMode: TileMode.mirror,
                  ).createShader(bounds);
                },
                child: const Text(
                  '🎬 Vidéos à découvrir',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          ...List.generate(6, (index) {
            if (index == 0 || videosWatched[index - 1]) {
              return TweenAnimationBuilder(
                duration: Duration(milliseconds: 600 + (index * 100)),
                tween: Tween<double>(begin: 0, end: 1),
                builder: (context, double value, child) {
                  return Transform.scale(
                    scale: value,
                    child: Opacity(
                      opacity: value,
                      child: _buildVideoCard(index),
                    ),
                  );
                },
              );
            }
            return const SizedBox.shrink();
          }),
        ],
      ),
    );
  }

  Widget _buildVideoCard(int index) {
    final video = videosData[index];
    final isPlaying = _currentPlayingVideo == index;

    return AnimatedBuilder(
      animation: _floatingController,
      builder: (context, child) {
        final offset = math.sin(_floatingController.value * 2 * math.pi + index) * 5;
        return Transform.translate(
          offset: Offset(0, offset),
          child: Container(
            margin: const EdgeInsets.only(bottom: 24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.white, backgroundColor],
              ),
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: primaryGreen.withOpacity(0.15),
                  blurRadius: 20,
                  spreadRadius: 5,
                  offset: const Offset(0, 10),
                ),
                BoxShadow(
                  color: accentOrange.withOpacity(0.1),
                  blurRadius: 30,
                  spreadRadius: -5,
                  offset: const Offset(0, 15),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Thumbnail vidéo avec overlay animé
                Stack(
                  children: [
                    if (isPlaying && _currentVideoController != null && _currentVideoController!.value.isInitialized)
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
                        child: Stack(
                          children: [
                            AspectRatio(
                              aspectRatio: _currentVideoController!.value.aspectRatio,
                              child: VideoPlayer(_currentVideoController!),
                            ),
                            // Overlay avec effets de lumière
                            Positioned.fill(
                              child: AnimatedBuilder(
                                animation: _shimmerController,
                                builder: (context, child) {
                                  return Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          Colors.transparent,
                                          primaryGreen.withOpacity(0.1 * _shimmerController.value),
                                          Colors.transparent,
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
                        child: Container(
                          height: 220,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                primaryGreen.withOpacity(0.8),
                                lightGreen,
                                accentOrange.withOpacity(0.6),
                              ],
                            ),
                          ),
                          child: Stack(
                            children: [
                              // Effet de particules animées en arrière-plan
                              ...List.generate(15, (i) {
                                return AnimatedBuilder(
                                  animation: _floatingController,
                                  builder: (context, child) {
                                    final offset = math.sin(
                                      (_floatingController.value * 2 * math.pi) + (i * 0.4),
                                    ) * 20;
                                    return Positioned(
                                      left: (i * 30) % 300,
                                      top: 40 + offset + (i * 10) % 150,
                                      child: Container(
                                        width: 6,
                                        height: 6,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.white.withOpacity(0.4),
                                          boxShadow: [
                                            BoxShadow(
                                              color: goldAccent.withOpacity(0.6),
                                              blurRadius: 15,
                                              spreadRadius: 3,
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                );
                              }),
                              // Emoji géant au centre
                              Center(
                                child: AnimatedBuilder(
                                  animation: _pulseController,
                                  builder: (context, child) {
                                    return Transform.scale(
                                      scale: 1.0 + (_pulseController.value * 0.2),
                                      child: Container(
                                        padding: const EdgeInsets.all(20),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.white.withOpacity(0.2),
                                          boxShadow: [
                                            BoxShadow(
                                              color: goldAccent.withOpacity(0.6 * _pulseController.value),
                                              blurRadius: 40,
                                              spreadRadius: 20,
                                            ),
                                          ],
                                        ),
                                        child: Text(
                                          video['emoji']!,
                                          style: const TextStyle(fontSize: 60),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              // Icône play avec animation
                              Center(
                                child: AnimatedBuilder(
                                  animation: _pulseController,
                                  builder: (context, child) {
                                    return Container(
                                      margin: const EdgeInsets.only(top: 100),
                                      padding: const EdgeInsets.all(20),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: RadialGradient(
                                          colors: [
                                            Colors.white,
                                            Colors.white.withOpacity(0.8),
                                          ],
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.white.withOpacity(0.5 * _pulseController.value),
                                            blurRadius: 30,
                                            spreadRadius: 10,
                                          ),
                                        ],
                                      ),
                                      child: Icon(
                                        Icons.play_arrow_rounded,
                                        size: 50,
                                        color: primaryGreen,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),

                    // Badge durée avec animation
                    Positioned(
                      top: 12,
                      right: 12,
                      child: AnimatedBuilder(
                        animation: _pulseController,
                        builder: (context, child) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [accentOrange, goldAccent],
                              ),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: accentOrange.withOpacity(0.6 * _pulseController.value),
                                  blurRadius: 15,
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.access_time, color: Colors.white, size: 16),
                                const SizedBox(width: 6),
                                Text(
                                  video['duration']!,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                    // Badge "Vue" si vidéo terminée
                    if (videosWatched[index])
                      Positioned(
                        top: 12,
                        left: 12,
                        child: TweenAnimationBuilder(
                          duration: const Duration(milliseconds: 600),
                          tween: Tween<double>(begin: 0, end: 1),
                          builder: (context, double value, child) {
                            return Transform.scale(
                              scale: value,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [primaryGreen, lightGreen],
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: primaryGreen.withOpacity(0.5),
                                      blurRadius: 15,
                                      spreadRadius: 3,
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Icon(Icons.check_circle, color: Colors.white, size: 16),
                                    SizedBox(width: 6),
                                    Text(
                                      'Vue',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                      ),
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
                // Contenu de la carte
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        video['title']!,
                        style: TextStyle(
                          color: primaryGreen,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        video['description']!,
                        style: TextStyle(
                          color: Colors.grey[700],
                          fontSize: 15,
                          height: 1.7,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _buildAnimatedButton(
                        text: isPlaying ? '⏸ En lecture' : '▶ Regarder',
                        color: isPlaying ? accentOrange : primaryGreen,
                        onPressed: () => _playVideo(index),
                        icon: isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Question de conversion avec animations
  Widget _buildConversionQuestion() {
    return TweenAnimationBuilder(
      duration: const Duration(milliseconds: 1000),
      tween: Tween<double>(begin: 0, end: 1),
      builder: (context, double value, child) {
        return Transform.scale(
          scale: value,
          child: Opacity(
            opacity: value,
            child: Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white,
                    primaryGreen.withOpacity(0.05),
                    accentOrange.withOpacity(0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  width: 3,
                  color: Colors.transparent,
                ),
                boxShadow: [
                  BoxShadow(
                    color: primaryGreen.withOpacity(0.2),
                    blurRadius: 30,
                    spreadRadius: 5,
                    offset: const Offset(0, 10),
                  ),
                  BoxShadow(
                    color: accentOrange.withOpacity(0.1),
                    blurRadius: 40,
                    spreadRadius: -5,
                    offset: const Offset(0, 20),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Icône animée
                  AnimatedBuilder(
                    animation: _pulseController,
                    builder: (context, child) {
                      return Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              goldAccent.withOpacity(0.8),
                              accentOrange.withOpacity(0.6),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: goldAccent.withOpacity(0.6 * _pulseController.value),
                              blurRadius: 40,
                              spreadRadius: 15,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.favorite_rounded,
                          size: 50,
                          color: Colors.white,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  AnimatedBuilder(
                    animation: _shimmerController,
                    builder: (context, child) {
                      return ShaderMask(
                        shaderCallback: (bounds) {
                          return LinearGradient(
                            colors: [primaryGreen, accentOrange, primaryGreen],
                            stops: [
                              _shimmerController.value - 0.3,
                              _shimmerController.value,
                              _shimmerController.value + 0.3,
                            ],
                            tileMode: TileMode.mirror,
                          ).createShader(bounds);
                        },
                        child: const Text(
                          'Souhaitez-vous embrasser l\'Islam ?',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      Expanded(
                        child: _buildAnimatedButton(
                          text: 'Oui ✨',
                          color: primaryGreen,
                          onPressed: () {
                            setState(() => userChoice = 'oui');
                            _saveUserChoice('oui');
                          },
                          gradient: LinearGradient(
                            colors: [primaryGreen, lightGreen],
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildAnimatedButton(
                          text: 'Je m\'informe 📚',
                          color: accentOrange,
                          onPressed: () {
                            setState(() => userChoice = 'info');
                            _saveUserChoice('info');
                            // TODO: Navigation vers le composant des thèmes
                          },
                          gradient: LinearGradient(
                            colors: [accentOrange, goldAccent],
                          ),
                          isOutlined: true,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // Section Shahada avec animations
  Widget _buildShahadaSection() {
    return TweenAnimationBuilder(
      duration: const Duration(milliseconds: 1000),
      tween: Tween<double>(begin: 0, end: 1),
      builder: (context, double value, child) {
        return Transform.scale(
          scale: value,
          child: Opacity(
            opacity: value,
            child: Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white,
                    primaryGreen.withOpacity(0.08),
                  ],
                ),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: primaryGreen.withOpacity(0.25),
                    blurRadius: 35,
                    spreadRadius: 5,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Icône étoile animée
                  AnimatedBuilder(
                    animation: _pulseController,
                    builder: (context, child) {
                      return Transform.rotate(
                        angle: _pulseController.value * 2 * math.pi,
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [goldAccent, accentOrange],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: goldAccent.withOpacity(0.7 * _pulseController.value),
                                blurRadius: 50,
                                spreadRadius: 20,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.star_rounded,
                            size: 60,
                            color: Colors.white,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Répète après lui',
                    style: TextStyle(
                      color: primaryGreen,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: accentOrange.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '🎧 N\'hésite pas à mettre pause ou revenir en arrière',
                      style: TextStyle(
                        color: Colors.grey[700],
                        fontSize: 15,
                        fontStyle: FontStyle.italic,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 28),
                  // Player audio avec animation
                  AnimatedBuilder(
                    animation: _pulseController,
                    builder: (context, child) {
                      return Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              primaryGreen.withOpacity(0.1),
                              lightGreen.withOpacity(0.05),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(
                            color: primaryGreen.withOpacity(0.3),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: primaryGreen.withOpacity(0.15 * _pulseController.value),
                              blurRadius: 25,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            InkWell(
                              onTap: isPlayingAudio ? _pauseShahadaAudio : _playShahadaAudio,
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    colors: [primaryGreen, lightGreen],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: primaryGreen.withOpacity(0.5),
                                      blurRadius: 20,
                                      spreadRadius: 5,
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  isPlayingAudio ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                  size: 40,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 20),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isPlayingAudio ? '🎵 En lecture...' : '🎙️ Shahada',
                                  style: TextStyle(
                                    color: primaryGreen,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Écouter et répéter',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 28),
                  _buildAnimatedButton(
                    text: 'Al Hamdoulillah j\'ai fini ✅',
                    color: accentOrange,
                    onPressed: _completeShadaha,
                    gradient: LinearGradient(
                      colors: [accentOrange, goldAccent],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // Bouton "Je suis prêt(e)" avec animation
  Widget _buildReadyButton() {
    return TweenAnimationBuilder(
      duration: const Duration(milliseconds: 800),
      tween: Tween<double>(begin: 0, end: 1),
      builder: (context, double value, child) {
        return Transform.scale(
          scale: value,
          child: Opacity(
            opacity: value,
            child: Container(
              margin: const EdgeInsets.all(20),
              child: _buildAnimatedButton(
                text: 'Je suis prêt(e) à rentrer en Islam 🌟',
                color: primaryGreen,
                onPressed: () {
                  setState(() => userChoice = 'oui');
                  _saveUserChoice('oui');
                },
                gradient: LinearGradient(
                  colors: [primaryGreen, lightGreen, accentOrange.withOpacity(0.8)],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // Widget bouton animé réutilisable
  Widget _buildAnimatedButton({
    required String text,
    required Color color,
    required VoidCallback onPressed,
    IconData? icon,
    Gradient? gradient,
    bool isOutlined = false,
  }) {
    return AnimatedBuilder(
      animation: _floatingController,
      builder: (context, child) {
        final offset = math.sin(_floatingController.value * 2 * math.pi) * 3;
        return Transform.translate(
          offset: Offset(0, offset),
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(25),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 24),
              decoration: BoxDecoration(
                gradient: isOutlined ? null : (gradient ?? LinearGradient(colors: [color, color])),
                color: isOutlined ? Colors.transparent : null,
                borderRadius: BorderRadius.circular(25),
                border: isOutlined ? Border.all(color: color, width: 3) : null,
                boxShadow: isOutlined ? [] : [
                  BoxShadow(
                    color: color.withOpacity(0.4),
                    blurRadius: 20,
                    spreadRadius: 2,
                    offset: const Offset(0, 8),
                  ),
                  BoxShadow(
                    color: color.withOpacity(0.2),
                    blurRadius: 30,
                    spreadRadius: -5,
                    offset: const Offset(0, 15),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, color: isOutlined ? color : Colors.white, size: 24),
                    const SizedBox(width: 12),
                  ],
                  Text(
                    text,
                    style: TextStyle(
                      color: isOutlined ? color : Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}