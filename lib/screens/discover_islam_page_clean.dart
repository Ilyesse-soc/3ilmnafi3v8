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
  
  // Couleurs du thème
  final Color primaryGreen = const Color(0xFF2E7D32);
  final Color lightGreen = const Color(0xFF4CAF50);
  final Color accentOrange = const Color(0xFFFF8F00);
  final Color goldAccent = const Color(0xFFFFD700);
  final Color backgroundColor = const Color(0xFFF8F9FA);

  // Contrôleurs d'animation
  late AnimationController _headerAnimController;
  late AnimationController _pulseController;
  late AnimationController _shimmerController;
  late AnimationController _floatingController;

  late Animation<double> _headerFadeIn;
  late Animation<Offset> _headerSlideIn;

  // État des vidéos
  VideoPlayerController? _currentVideoController;
  int? _currentPlayingVideo;
  List<bool> videosWatched = [false, false, false, false];

  // Player audio pour la shahada
  AudioPlayer? _audioPlayer;
  bool isPlayingAudio = false;

  // État utilisateur
  String? userChoice;
  bool userConverted = false;
  bool shahadaCompleted = false;

  // Données des vidéos (seulement celles qui existent)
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
      'title': '🌙 Découvrir l\'islam : foi, paix et lumière',
      'duration': '5min41',
      'emoji': '🌙',
      'description': 'Une introduction claire à l\'islam. Cette vidéo présente les fondements de la foi musulmane, ses valeurs de paix et de fraternité, et la lumière qu\'elle apporte à ceux qui cherchent le sens de la vie.',
      'path': 'assets/videos/mp4/video4.mp4'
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
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();

    // Animation de shimmer
    _shimmerController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();

    // Animation flottante
    _floatingController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat();

    _headerAnimController.forward();
  }

  @override
  void dispose() {
    _headerAnimController.dispose();
    _pulseController.dispose();
    _shimmerController.dispose();
    _floatingController.dispose();
    _currentVideoController?.dispose();
    _audioPlayer?.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      userChoice = prefs.getString('user_choice');
      userConverted = prefs.getBool('user_converted') ?? false;
      shahadaCompleted = prefs.getBool('shahada_completed') ?? false;
    });
  }

  Future<void> _saveUserChoice(String choice) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_choice', choice);
    if (choice == 'oui') {
      await prefs.setBool('user_converted', true);
    }
  }

  void _playVideo(int index) {
    print('🎬 Tentative de lecture de la vidéo $index');
    
    if (_currentVideoController != null) {
      _currentVideoController!.pause();
      _currentVideoController!.dispose();
    }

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
        _simulateVideoPlayback(index);
      });
    } catch (e) {
      print('❌ Erreur lors de la création du contrôleur vidéo: $e');
      _simulateVideoPlayback(index);
    }
  }

  void _simulateVideoPlayback(int index) {
    print('🎭 Simulation de la lecture vidéo $index');
    setState(() {
      _currentPlayingVideo = index;
    });
    
    Future.delayed(const Duration(seconds: 3), () {
      _onVideoCompleted(index);
    });
  }

  void _onVideoCompleted(int index) {
    print('📹 Vidéo $index terminée');
    setState(() {
      videosWatched[index] = true;
      _currentPlayingVideo = null;
    });
    _currentVideoController?.dispose();
    _currentVideoController = null;
  }

  void _playShahadaAudio() async {
    try {
      _audioPlayer = AudioPlayer();
      await _audioPlayer!.play(AssetSource('audio/shahada.mp3'));
      setState(() {
        isPlayingAudio = true;
      });
    } catch (e) {
      print('❌ Erreur lecture audio: $e');
    }
  }

  void _pauseShahadaAudio() async {
    await _audioPlayer?.pause();
    setState(() {
      isPlayingAudio = false;
    });
  }

  void _completeShadaha() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('shahada_completed', true);
    setState(() {
      shahadaCompleted = true;
      userConverted = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: CustomScrollView(
        slivers: [
          _buildAnimatedAppBar(),
          SliverToBoxAdapter(child: _buildBiographySection()),
          SliverToBoxAdapter(child: _buildVideosSection()),
          if (userChoice == null) 
            SliverToBoxAdapter(child: _buildConversionQuestion()),
          if (userChoice == 'oui' && !shahadaCompleted)
            SliverToBoxAdapter(child: _buildShahadaSection()),
          if (userConverted || shahadaCompleted)
            SliverToBoxAdapter(child: _buildReadyButton()),
        ],
      ),
    );
  }

  Widget _buildAnimatedAppBar() {
    return SliverAppBar(
      expandedHeight: 250,
      floating: false,
      pinned: true,
      backgroundColor: primaryGreen,
      flexibleSpace: FlexibleSpaceBar(
        background: AnimatedBuilder(
          animation: _headerAnimController,
          builder: (context, child) {
            return FadeTransition(
              opacity: _headerFadeIn,
              child: SlideTransition(
                position: _headerSlideIn,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        primaryGreen,
                        lightGreen,
                      ],
                    ),
                  ),
                  child: Stack(
                    children: [
                      // Effets de particules animées
                      ...List.generate(20, (index) {
                        return AnimatedBuilder(
                          animation: _floatingController,
                          builder: (context, child) {
                            final offset = math.sin((_floatingController.value * 2 * math.pi) + index) * 30;
                            return Positioned(
                              left: (index * 40) % 400,
                              top: 100 + offset,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: goldAccent.withOpacity(0.6),
                                  boxShadow: [
                                    BoxShadow(
                                      color: goldAccent,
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
                      // Contenu centré
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withOpacity(0.2),
                                boxShadow: [
                                  BoxShadow(
                                    color: goldAccent.withOpacity(0.5),
                                    blurRadius: 30,
                                    spreadRadius: 10,
                                  ),
                                ],
                              ),
                              child: const Text(
                                '🎓',
                                style: TextStyle(fontSize: 80),
                              ),
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              'Frère Ibrahim',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 1.5,
                                shadows: [
                                  Shadow(
                                    offset: Offset(0, 2),
                                    blurRadius: 10,
                                    color: Colors.black26,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Spécialiste en Sciences Islamiques',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white,
                                fontWeight: FontWeight.w300,
                                letterSpacing: 0.5,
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
        ),
      ),
    );
  }

  Widget _buildBiographySection() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Biographie',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: primaryGreen,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Le frère Ibrahim est un érudit reconnu en sciences islamiques avec plus de 15 ans d\'expérience dans l\'enseignement et la da\'wa. Il se consacre à aider les gens à découvrir la beauté et la sagesse de l\'Islam.',
            style: TextStyle(
              fontSize: 16,
              height: 1.6,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideosSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.video_library, color: primaryGreen, size: 32),
              const SizedBox(width: 12),
              Text(
                'Vidéos de Découverte',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: primaryGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          // Liste des vidéos
          ...List.generate(videosData.length, (index) {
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

    return Container(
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
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Thumbnail avec player vidéo
          Stack(
            children: [
              if (isPlaying && _currentVideoController != null && _currentVideoController!.value.isInitialized)
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
                  child: AspectRatio(
                    aspectRatio: _currentVideoController!.value.aspectRatio,
                    child: VideoPlayer(_currentVideoController!),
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
                        // Emoji au centre
                        Center(
                          child: AnimatedBuilder(
                            animation: _pulseController,
                            builder: (context, child) {
                              return Transform.scale(
                                scale: 1.0 + (_pulseController.value * 0.1),
                                child: Text(
                                  video['emoji']!,
                                  style: const TextStyle(fontSize: 80),
                                ),
                              );
                            },
                          ),
                        ),
                        // Icône play
                        Center(
                          child: Container(
                            margin: const EdgeInsets.only(top: 120),
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.white.withOpacity(0.5),
                                  blurRadius: 20,
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.play_arrow_rounded,
                              size: 40,
                              color: primaryGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              // Badge durée
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [accentOrange, goldAccent]),
                    borderRadius: BorderRadius.circular(20),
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
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Badge "Vue" si terminée
              if (videosWatched[index])
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [primaryGreen, lightGreen]),
                      borderRadius: BorderRadius.circular(20),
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
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          // Contenu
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
    );
  }

  Widget _buildConversionQuestion() {
    return Container(
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryGreen.withOpacity(0.1), accentOrange.withOpacity(0.1)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: primaryGreen.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            'Êtes-vous prêt(e) à embrasser l\'Islam ?',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: primaryGreen,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _buildAnimatedButton(
                  text: 'Oui, je suis prêt(e)',
                  color: primaryGreen,
                  onPressed: () {
                    setState(() {
                      userChoice = 'oui';
                    });
                    _saveUserChoice('oui');
                  },
                  icon: Icons.favorite,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildAnimatedButton(
                  text: 'Pas encore',
                  color: accentOrange,
                  onPressed: () {
                    setState(() {
                      userChoice = 'non';
                    });
                    _saveUserChoice('non');
                  },
                  icon: Icons.schedule,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildShahadaSection() {
    return Container(
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [primaryGreen, lightGreen]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Text(
            '🕌 Prononcez la Shahada',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Text(
              'أَشْهَدُ أَنْ لا إِلَهَ إِلا اللهُ وَأَشْهَدُ أَنَّ مُحَمَّدًا رَسُولُ اللهِ',
              style: TextStyle(
                fontSize: 20,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'J\'atteste qu\'il n\'y a de divinité digne d\'adoration qu\'Allah et que Mohammed est Son messager',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white,
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          _buildAnimatedButton(
            text: isPlayingAudio ? '⏸ Pause Audio' : '🎵 Écouter',
            color: isPlayingAudio ? accentOrange : goldAccent,
            onPressed: isPlayingAudio ? _pauseShahadaAudio : _playShahadaAudio,
            icon: isPlayingAudio ? Icons.pause : Icons.play_arrow,
          ),
          const SizedBox(height: 16),
          _buildAnimatedButton(
            text: '✨ J\'ai prononcé la Shahada',
            color: accentOrange,
            onPressed: _completeShadaha,
            icon: Icons.check_circle,
          ),
        ],
      ),
    );
  }

  Widget _buildReadyButton() {
    return Container(
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [primaryGreen, lightGreen, accentOrange]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Text(
            '🎉 Félicitations !',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Bienvenue dans la communauté musulmane ! Que votre chemin soit rempli de paix et de bénédictions.',
            style: TextStyle(
              fontSize: 18,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          _buildAnimatedButton(
            text: '🌟 Continuer votre apprentissage',
            color: goldAccent,
            onPressed: () {},
            icon: Icons.school,
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedButton({
    required String text,
    required Color color,
    required VoidCallback onPressed,
    required IconData icon,
  }) {
    return AnimatedBuilder(
      animation: _floatingController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, math.sin(_floatingController.value * 2 * math.pi) * 2),
          child: ElevatedButton.icon(
            onPressed: onPressed,
            icon: Icon(icon, color: Colors.white),
            label: Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              elevation: 10,
              shadowColor: color.withOpacity(0.5),
            ),
          ),
        );
      },
    );
  }
}