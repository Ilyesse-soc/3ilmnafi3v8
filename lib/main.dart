import 'package:_3ilm_nafi3/screens/admin_page.dart';
import 'package:_3ilm_nafi3/screens/admin_video_page.dart';
import 'package:_3ilm_nafi3/screens/discover_islam_page.dart';
import 'package:_3ilm_nafi3/screens/home_screen.dart';
import 'package:_3ilm_nafi3/screens/lives_series_page.dart';
import 'package:_3ilm_nafi3/screens/login_screen.dart';
import 'package:_3ilm_nafi3/screens/register_screen.dart';
import 'package:_3ilm_nafi3/screens/require_profile.dart';
import 'package:_3ilm_nafi3/screens/splash_screen.dart';
import 'package:_3ilm_nafi3/screens/terms_conditions_page.dart';
import 'package:_3ilm_nafi3/screens/theme_subcategories_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fvp/fvp.dart';
import 'package:google_fonts/google_fonts.dart';

import 'services/notification_service.dart';
import 'services/user_service.dart'; // Ajout

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialiser FVP pour Windows
  registerWith();
  
  await NotificationService.initialize();

  // Initialiser UserService pour éviter les erreurs null
  UserService.initializeDemoUser();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '3ilm Nafi3',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        textTheme: GoogleFonts.montserratTextTheme(Theme.of(context).textTheme),
        useMaterial3: true,
      ),
      // ✅ Démarrer directement sur MainPage au lieu de SplashScreen
      home: MainPage(),
      routes: {
        '/home': (context) => MainPage(),
        '/themes': (context) => MainPage(), // ✅ Route pour les thèmes (page principale)
        '/login': (context) => LoginPage(),
        '/register': (context) => RegisterPage(),
        '/splash': (context) => SplashScreen(), // ✅ Splash accessible via route si besoin
        '/adminConsole': (context) => AdminPage(),
        '/admin_video_page': (context) => AdminValidationPage(),
        '/page1': (context) => ThemeSubcategoriesPage(
              themeName: "Tawhid",
            ),
        '/page2': (context) => ThemeSubcategoriesPage(
              themeName: "Science",
            ),
        '/page3': (context) => ThemeSubcategoriesPage(
              themeName: "Prière",
            ),
        '/page4': (context) => ThemeSubcategoriesPage(
              themeName: "Ramadan",
            ),
        '/page5': (context) => ThemeSubcategoriesPage(
              themeName: "Zakat",
            ),
        '/page6': (context) => ThemeSubcategoriesPage(
              themeName: "Hajj",
            ),
        '/page7': (context) => ThemeSubcategoriesPage(
              themeName: "Le Coran",
            ),
        '/page8': (context) => ThemeSubcategoriesPage(
              themeName: "La Sunna",
            ),
        '/page9': (context) => ThemeSubcategoriesPage(
              themeName: "Prophètes",
            ),
        '/page10': (context) => ThemeSubcategoriesPage(
              themeName: "73 Sectes",
            ),
        '/page11': (context) => ThemeSubcategoriesPage(
              themeName: "Compagnons",
            ),
        '/page12': (context) => ThemeSubcategoriesPage(
              themeName: "Les Savants",
            ),
        '/page13': (context) => ThemeSubcategoriesPage(
              themeName: "Les innovations",
            ),
        '/page14': (context) => ThemeSubcategoriesPage(
              themeName: "La mort",
            ),
        '/page15': (context) => ThemeSubcategoriesPage(
              themeName: "La tombe",
            ),
        '/page16': (context) => ThemeSubcategoriesPage(
              themeName: "Le jour dernier",
            ),
        '/page17': (context) => ThemeSubcategoriesPage(
              themeName: "Les 4 Imams",
            ),
        '/page18': (context) => ThemeSubcategoriesPage(
              themeName: "Les Anges",
            ),
        '/page19': (context) => ThemeSubcategoriesPage(
              themeName: "Les Djinns",
            ),
        '/page20': (context) => ThemeSubcategoriesPage(
              themeName: "Les gens du livre",
            ),
        '/page21': (context) => ThemeSubcategoriesPage(
              themeName: "99 Noms",
            ),
        '/page22': (context) => ThemeSubcategoriesPage(
              themeName: "Femmes",
            ),
        '/page23': (context) => ThemeSubcategoriesPage(
              themeName: "Voyage",
            ),
        '/page24': (context) => ThemeSubcategoriesPage(
              themeName: "Signes",
            ),
        '/page25': (context) => ThemeSubcategoriesPage(
              themeName: "Adkars",
            ),
        '/page26': (context) => ThemeSubcategoriesPage(
              themeName: "Mariage",
            ),
        '/page27': (context) => ThemeSubcategoriesPage(
              themeName: "2 fêtes",
            ),
        '/page28': (context) => ThemeSubcategoriesPage(
              themeName: "Jours importants",
            ),
        '/page29': (context) => ThemeSubcategoriesPage(
              themeName: "Hijra",
            ),
        '/page30': (context) => ThemeSubcategoriesPage(
              themeName: "Djihad",
            ),
        '/page31': (context) => ThemeSubcategoriesPage(
              themeName: "Gouverneurs musulmans",
            ),
        '/page32': (context) => ThemeSubcategoriesPage(
              themeName: "Transactions",
            ),
      },
    );
  }
}

class MainPage extends StatefulWidget {
  @override
  _MainPageState createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  // ✅ Démarrer sur HomeScreen (index 2) au lieu de TermsAndConditionsPage
  int _currentIndex = 2;

  final List<Widget> _pages = [
    TermsAndConditionsPage(), // Settings
    DiscoverIslamPage(),      // Découvrir l'Islam
    HomeScreen(),             // ✅ Page principale avec les thèmes
    LivesSeriesPage(),        // Lives (3ilmTV)
    RequireProfile(),         // Profile
  ];

  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white, // ✅ fond blanc
        selectedItemColor: Color(0xFF1C8B6C), // ✅ bleu marocain sélectionné
        unselectedItemColor: Colors.grey,     // ✅ gris clair non sélectionné
        currentIndex: _currentIndex,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        iconSize: 35,
        type: BottomNavigationBarType.fixed,
        onTap: _onItemTapped,
        items: [
          BottomNavigationBarItem(
            icon: ImageIcon(
              AssetImage('assets/images/logo3.png'),
              color: _currentIndex == 0
                  ? Color(0xFF1C8B6C)
                  : Colors.grey,
              size: 50,
            ),
            label: 'Settings',
          ),
          BottomNavigationBarItem(
            icon: ImageIcon(
              AssetImage('assets/images/Dcvrtislam.png'),
              color: _currentIndex == 1
                  ? Color(0xFF1C8B6C)
                  : Colors.grey,
              size: 50,
            ),
            label: 'Découvrir',
          ),
          BottomNavigationBarItem(
            icon: ImageIcon(
              AssetImage('assets/images/5logo.png'),
              color: _currentIndex == 2
                  ? Color(0xFF1C8B6C)
                  : Colors.grey,
              size: 70,
            ),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: ImageIcon(
              AssetImage('assets/images/3ilmtvimg.png'),
              color: _currentIndex == 3
                  ? Color(0xFF1C8B6C)
                  : Colors.grey,
              size: 45,
            ),
            label: 'Lives',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}