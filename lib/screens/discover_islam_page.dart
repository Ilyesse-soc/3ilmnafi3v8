
import 'dart:math' as math;

import 'package:flutter/material.dart';

class DiscoverIslamPage extends StatefulWidget {
  const DiscoverIslamPage({Key? key}) : super(key: key);

  @override
  State<DiscoverIslamPage> createState() => _DiscoverIslamPageState();
}

class _DiscoverIslamPageState extends State<DiscoverIslamPage> {
  @override
  Widget build(BuildContext context) {
    return const IlmTvWaitingPage();
  }
}

class IlmTvWaitingPage extends StatefulWidget {
  const IlmTvWaitingPage({Key? key}) : super(key: key);

  @override
  State<IlmTvWaitingPage> createState() => _IlmTvWaitingPageState();
}

class _IlmTvWaitingPageState extends State<IlmTvWaitingPage>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _rotateController;
  late AnimationController _shimmerController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _rotateAnimation;
  
  bool _isDiscoveryExpanded = false;
  bool _isSeriesExpanded = false;
  bool _isLiveExpanded = false;

  final List<Map<String, dynamic>> _discoveryFeatures = [
    {
      'emoji': '🌍',
      'title': 'La terre a-t-elle un créateur ?',
      'duration': '7:36',
      'color': Color(0xFF1C8B6C),
    },
    {
      'emoji': '👤',
      'title': 'Méditation sur le monde',
      'duration': '6:50',
      'color': Color(0xFF2196F3),
    },
    {
      'emoji': '🪐',
      'title': 'Les signes d\'Allah dans l\'univers',
      'duration': '14:05',
      'color': Color(0xFF9C27B0),
    },
    {
      'emoji': '🌙',
      'title': 'Découvrir l\'islam : foi, paix et lumière',
      'duration': '5:41',
      'color': Color(0xFFFF9800),
    },
    {
      'emoji': '💬',
      'title': 'Interview avec Luca - Témoignage de conversion',
      'duration': '42:44',
      'color': Color(0xFFE91E63),
    },
    {
      'emoji': '✨',
      'title': 'Comment se convertir à l\'Islam ?',
      'duration': '2:25',
      'color': Color(0xFFFFC107),
    },
  ];

  final List<Map<String, dynamic>> _seriesFeatures = [
    {'icon': Icons.stars, 'title': 'Le Tawhid', 'color': Color(0xFF1C8B6C)},
    {'icon': Icons.person, 'title': 'Biographie du Prophète ﷺ', 'color': Color(0xFF2196F3)},
    {'icon': Icons.mosque, 'title': 'Les noms d\'Allah', 'color': Color(0xFF9C27B0)},
    {'icon': Icons.book, 'title': 'Les Prophètes et Messagers', 'color': Color(0xFFFF9800)},
    {'icon': Icons.favorite, 'title': 'Le mariage en Islam', 'color': Color(0xFFE91E63)},
    {'icon': Icons.flight, 'title': 'Le Hajj', 'color': Color(0xFF00BCD4)},
    {'icon': Icons.calendar_today, 'title': 'Le Ramadan', 'color': Color(0xFF8BC34A)},
    {'icon': Icons.account_balance_wallet, 'title': 'La Zakat', 'color': Color(0xFFFFEB3B)},
    {'icon': Icons.gavel, 'title': 'Jurisprudence (Fiqh)', 'color': Color(0xFF795548)},
    {'icon': Icons.warning, 'title': 'Les sectes - Mise en garde', 'color': Color(0xFFF44336)},
  ];

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _rotateController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();

    _rotateAnimation = Tween<double>(begin: 0.0, end: 2 * math.pi).animate(
      _rotateController,
    );

    _shimmerController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rotateController.dispose();
    _shimmerController.dispose();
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
              Color(0xFF0F1724),
              Color(0xFF1C8B6C),
              Color(0xFF0F1724),
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  SizedBox(height: 20),
                  
                  // Logo animé et titre principal
                  _buildAnimatedHeader(),
                  
                  SizedBox(height: 40),
                  
                  // Carte "Découvrir l'Islam"
                  _buildFeatureCard(
                    title: 'Découvrir l\'Islam',
                    subtitle: 'Parcours pour les personnes intéressées',
                    icon: Icons.explore,
                    gradient: LinearGradient(
                      colors: [Color(0xFF1C8B6C), Color(0xFF26A17B)],
                    ),
                    isExpanded: _isDiscoveryExpanded,
                    onTap: () => setState(() => _isDiscoveryExpanded = !_isDiscoveryExpanded),
                    children: _discoveryFeatures.map((feature) {
                      return _buildVideoItem(feature);
                    }).toList(),
                  ),
                  
                  SizedBox(height: 20),
                  
                  // Carte "Séries Islamiques"
                  _buildFeatureCard(
                    title: 'Séries Islamiques',
                    subtitle: 'Contenu pour musulmans et converti(e)s',
                    icon: Icons.video_library,
                    gradient: LinearGradient(
                      colors: [Color(0xFF2196F3), Color(0xFF1976D2)],
                    ),
                    isExpanded: _isSeriesExpanded,
                    onTap: () => setState(() => _isSeriesExpanded = !_isSeriesExpanded),
                    children: _seriesFeatures.map((serie) {
                      return _buildSerieItem(serie);
                    }).toList(),
                  ),
                  
                  SizedBox(height: 20),
                  
                  // Carte "Lives"
                  _buildFeatureCard(
                    title: 'Lives avec les étudiants',
                    subtitle: 'Cours en direct avec possibilité de questions',
                    icon: Icons.live_tv,
                    gradient: LinearGradient(
                      colors: [Color(0xFF9C27B0), Color(0xFF7B1FA2)],
                    ),
                    isExpanded: _isLiveExpanded,
                    onTap: () => setState(() => _isLiveExpanded = !_isLiveExpanded),
                    children: [
                      _buildLiveFeatureItem(
                        Icons.title,
                        'Titre personnalisable',
                        'L\'étudiant peut définir le sujet',
                      ),
                      _buildLiveFeatureItem(
                        Icons.menu_book,
                        'Livre de référence',
                        'Indication du livre utilisé si nécessaire',
                      ),
                      _buildLiveFeatureItem(
                        Icons.access_time,
                        'Durée estimée',
                        'L\'étudiant indique la durée prévue',
                      ),
                      _buildLiveFeatureItem(
                        Icons.question_answer,
                        'Boîte à questions',
                        'Les viewers peuvent poser des questions en direct',
                      ),
                    ],
                  ),
                  
                  SizedBox(height: 40),
                  
                  // Message de patience
                  _buildPatientMessage(),
                  
                  SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedHeader() {
    return Column(
      children: [
        // Logo animé avec rotation
        AnimatedBuilder(
          animation: _rotateAnimation,
          builder: (context, child) {
            return Transform.rotate(
              angle: _rotateAnimation.value,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF1C8B6C),
                      Color(0xFF26A17B),
                      Color(0xFFB2DFDB),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0xFF1C8B6C).withOpacity(0.5),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    Icons.play_circle_filled,
                    size: 60,
                    color: Colors.white,
                  ),
                ),
              ),
            );
          },
        ),
        
        SizedBox(height: 30),
        
        // Titre avec animation de pulse
        ScaleTransition(
          scale: _pulseAnimation,
          child: ShaderMask(
            shaderCallback: (bounds) {
              return LinearGradient(
                colors: [
                  Colors.white,
                  Color(0xFF1C8B6C),
                  Colors.white,
                ],
              ).createShader(bounds);
            },
            child: Text(
              '3ilmTv',
              style: TextStyle(
                fontSize: 56,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 3,
              ),
            ),
          ),
        ),
        
        SizedBox(height: 15),
        
        // Badge "En Production"
        AnimatedBuilder(
          animation: _shimmerController,
          builder: (context, child) {
            return Container(
              padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFFFFB300),
                    Color(0xFFFFA000),
                    Color(0xFFFF6F00),
                  ],
                  stops: [
                    _shimmerController.value - 0.3,
                    _shimmerController.value,
                    _shimmerController.value + 0.3,
                  ].map((e) => e.clamp(0.0, 1.0)).toList(),
                ),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.orange.withOpacity(0.5),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.construction, color: Colors.white, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'En Production',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        
        SizedBox(height: 15),
        
        Text(
          'بسم الله الرحمن الرحيم',
          style: TextStyle(
            fontSize: 20,
            color: Colors.white70,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Gradient gradient,
    required bool isExpanded,
    required VoidCallback onTap,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 15,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          children: [
            // Header
            InkWell(
              onTap: onTap,
              child: Container(
                decoration: BoxDecoration(gradient: gradient),
                padding: EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icon, color: Colors.white, size: 28),
                    ),
                    SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            subtitle,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AnimatedRotation(
                      turns: isExpanded ? 0.5 : 0,
                      duration: Duration(milliseconds: 300),
                      child: Icon(
                        Icons.keyboard_arrow_down,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Contenu expandable
            AnimatedCrossFade(
              firstChild: SizedBox.shrink(),
              secondChild: Container(
                padding: EdgeInsets.all(15),
                child: Column(children: children),
              ),
              crossFadeState: isExpanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              duration: Duration(milliseconds: 300),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoItem(Map<String, dynamic> feature) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: feature['color'].withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: feature['color'].withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: feature['color'],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                feature['emoji'],
                style: TextStyle(fontSize: 24),
              ),
            ),
          ),
          SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  feature['title'],
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.access_time, color: Colors.white54, size: 14),
                    SizedBox(width: 4),
                    Text(
                      feature['duration'],
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white54,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Icon(Icons.lock, color: Colors.white30, size: 20),
        ],
      ),
    );
  }

  Widget _buildSerieItem(Map<String, dynamic> serie) {
    return Container(
      margin: EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: serie['color'].withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(serie['icon'], color: serie['color'], size: 24),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              serie['title'],
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Bientôt',
              style: TextStyle(
                fontSize: 10,
                color: Colors.orange,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveFeatureItem(IconData icon, String title, String subtitle) {
    return Container(
      margin: EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Color(0xFF9C27B0).withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Color(0xFF9C27B0), size: 20),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white54,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPatientMessage() {
    return Container(
      padding: EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF1C8B6C).withOpacity(0.2),
            Color(0xFF2196F3).withOpacity(0.2),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(Icons.favorite, color: Colors.red.shade300, size: 40),
          SizedBox(height: 15),
          Text(
            'Patience et confiance',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 10),
          Text(
            'Nous travaillons avec passion pour vous offrir un contenu de qualité',
            style: TextStyle(
              fontSize: 15,
              color: Colors.white70,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 15),
          Text(
            'إِنَّ مَعَ ٱلْعُسْرِ يُسْرًا',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1C8B6C),
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8),
          Text(
            '"Avec la difficulté vient certes la facilité"',
            style: TextStyle(
              fontSize: 13,
              fontStyle: FontStyle.italic,
              color: Colors.white60,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 15),
          Text(
            'Qu\'Allah nous facilite et agrée nos œuvres',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white70,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 5),
          Text(
            'آمين',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1C8B6C),
            ),
          ),
        ],
      ),
    );
  }
}


/*
import 'package:flutter/material.dart';



// Constantes de design pour Découvrir l'Islam
const _primaryColor = Color(0xFF1C8B6C);
const _secondaryColor = Color(0xFF2E7D32);
const _accentGold = Color(0xFFFFB300);
const _lightBg = Color(0xFFF5F5F5);
const _cardBg = Colors.white;

class DiscoverIslamPage extends StatefulWidget {
  const DiscoverIslamPage({Key? key}) : super(key: key);

  @override
  _DiscoverIslamPageState createState() => _DiscoverIslamPageState();
}

class _DiscoverIslamPageState extends State<DiscoverIslamPage> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Liste des contenus éducatifs
  final List<Map<String, dynamic>> islamicContent = [
    {
      'id': '1',
      'title': 'Les 5 Piliers de l\'Islam',
      'description': 'Découvrez les fondements de la pratique islamique',
      'image': 'assets/images/piliers.jpg',
      'category': 'Fondamentaux',
      'duration': '15 min',
      'difficulty': 'Débutant',
      'icon': Icons.mosque,
      'color': _primaryColor,
    },
    {
      'id': '2',
      'title': 'Les Articles de Foi',
      'description': 'Les six piliers de la croyance islamique',
      'image': 'assets/images/foi.jpg',
      'category': 'Croyance',
      'duration': '20 min',
      'difficulty': 'Débutant',
      'icon': Icons.favorite,
      'color': _accentGold,
    },
    {
      'id': '3',
      'title': 'Histoire du Prophète Muhammad ﷺ',
      'description': 'La vie et les enseignements du dernier Messager',
      'image': 'assets/images/prophete.jpg',
      'category': 'Histoire',
      'duration': '30 min',
      'difficulty': 'Intermédiaire',
      'icon': Icons.person,
      'color': _secondaryColor,
    },
    {
      'id': '4',
      'title': 'Le Noble Coran',
      'description': 'Introduction au livre sacré des musulmans',
      'image': 'assets/images/coran.jpg',
      'category': 'Coran',
      'duration': '25 min',
      'difficulty': 'Débutant',
      'icon': Icons.book,
      'color': Color(0xFF7B1FA2),
    },
    {
      'id': '5',
      'title': 'La Prière en Islam',
      'description': 'Apprendre les bases de la Salat',
      'image': 'assets/images/priere.jpg',
      'category': 'Pratique',
      'duration': '18 min',
      'difficulty': 'Débutant',
      'icon': Icons.access_time,
      'color': Color(0xFFE65100),
    },
    {
      'id': '6',
      'title': 'Éthique et Morale Islamique',
      'description': 'Les valeurs morales dans l\'Islam',
      'image': 'assets/images/ethique.jpg',
      'category': 'Morale',
      'duration': '22 min',
      'difficulty': 'Intermédiaire',
      'icon': Icons.psychology,
      'color': Color(0xFF388E3C),
    },
  ];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));

    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _lightBg,
      appBar: AppBar(
        backgroundColor: _primaryColor,
        elevation: 0,
        title: Text(
          'Découvrir l\'Islam',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
              // Action pour les favoris ou paramètres
            },
            icon: Icon(Icons.bookmark_border, color: Colors.white),
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Section d'en-tête avec image et accueil
              _buildHeaderSection(),
              
              const SizedBox(height: 20),
              
              // Section des catégories
              _buildCategoriesSection(),
              
              const SizedBox(height: 25),
              
              // Section du contenu principal
              _buildContentSection(),
              
              const SizedBox(height: 30),
              
              // Section témoignages/citations
              _buildQuotesSection(),
              
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_primaryColor, _secondaryColor],
        ),
      ),
      child: Stack(
        children: [
          // Image de fond
          Positioned.fill(
            child: Image.asset(
              'assets/images/Dcvrtislam.png',
              fit: BoxFit.cover,
            ),
          ),
          // Overlay gradient
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    _primaryColor.withOpacity(0.7),
                    _secondaryColor.withOpacity(0.8),
                  ],
                ),
              ),
            ),
          ),
          // Contenu texte
          Positioned(
            left: 20,
            right: 20,
            bottom: 30,
            child: SlideTransition(
              position: _slideAnimation,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bienvenue dans votre parcours spirituel',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      shadows: [
                        Shadow(
                          offset: Offset(0, 1),
                          blurRadius: 3,
                          color: Colors.black.withOpacity(0.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Explorez les enseignements de l\'Islam à votre rythme',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 16,
                      shadows: [
                        Shadow(
                          offset: Offset(0, 1),
                          blurRadius: 3,
                          color: Colors.black.withOpacity(0.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesSection() {
    final categories = ['Fondamentaux', 'Croyance', 'Histoire', 'Pratique', 'Morale'];
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Catégories',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: _primaryColor,
            ),
          ),
          const SizedBox(height: 15),
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              itemBuilder: (context, index) {
                return Container(
                  margin: const EdgeInsets.only(right: 12),
                  child: ElevatedButton(
                    onPressed: () {
                      // Filtrer par catégorie
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: index == 0 ? _primaryColor : Colors.white,
                      foregroundColor: index == 0 ? Colors.white : _primaryColor,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(color: _primaryColor, width: 1),
                      ),
                    ),
                    child: Text(
                      categories[index],
                      style: TextStyle(fontWeight: FontWeight.w600),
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

  Widget _buildContentSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Contenu recommandé',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: _primaryColor,
            ),
          ),
          const SizedBox(height: 15),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: islamicContent.length,
            itemBuilder: (context, index) {
              return _buildContentCard(islamicContent[index]);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildContentCard(Map<String, dynamic> content) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          _showContentDetail(content);
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Icône colorée
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: (content['color'] as Color).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  content['icon'],
                  color: content['color'],
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              // Contenu textuel
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      content['title'],
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      content['description'],
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _buildInfoChip(content['category'], Icons.category_outlined),
                        const SizedBox(width: 8),
                        _buildInfoChip(content['duration'], Icons.access_time),
                        const SizedBox(width: 8),
                        _buildInfoChip(content['difficulty'], Icons.signal_cellular_alt),
                      ],
                    ),
                  ],
                ),
              ),
              // Flèche
              Icon(
                Icons.arrow_forward_ios,
                color: Colors.grey[400],
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.grey[600]),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuotesSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [_primaryColor.withOpacity(0.1), _accentGold.withOpacity(0.1)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _primaryColor.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.format_quote,
            color: _primaryColor,
            size: 32,
          ),
          const SizedBox(height: 12),
          Text(
            '"Et quiconque craint Allah, Il lui donnera une issue favorable"',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontStyle: FontStyle.italic,
              color: _primaryColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Coran 65:2',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  void _showContentDetail(Map<String, dynamic> content) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Titre et icône
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: (content['color'] as Color).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      content['icon'],
                      color: content['color'],
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      content['title'],
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: _primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                content['description'],
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[700],
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),
              // Informations
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  _buildInfoChip(content['category'], Icons.category_outlined),
                  _buildInfoChip(content['duration'], Icons.access_time),
                  _buildInfoChip(content['difficulty'], Icons.signal_cellular_alt),
                ],
              ),
              const SizedBox(height: 30),
              // Bouton d'action
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    // Action pour commencer le contenu
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Contenu "${content['title']}" en cours de développement'),
                        backgroundColor: _primaryColor,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: Icon(Icons.play_arrow, color: Colors.white),
                  label: Text(
                    'Commencer',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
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
*/
