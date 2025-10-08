import 'package:_3ilm_nafi3/constants.dart';
import 'package:_3ilm_nafi3/widgets/clickable_theme_item.dart';
import 'package:flutter/material.dart';
// import 'package:share_plus/share_plus.dart'; // retiré, plus utilisé ici

class CustomScrollBehavior extends ScrollBehavior {
  @override
  Widget buildOverscrollIndicator(BuildContext context, Widget child, ScrollableDetails details) {
    return GlowingOverscrollIndicator(
      axisDirection: details.direction,
      color: Colors.white,
      child: child,
    );
  }
}

class HomeScreen extends StatelessWidget {
  @override
Widget build(BuildContext context) {
  return Scaffold(
    body: Stack(
      children: [
        // 🔵 FOND AVEC L’IMAGE
        Container(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage("assets/images/title.png"), // ton image
              fit: BoxFit.cover,
              colorFilter: ColorFilter.mode(
                Colors.white.withOpacity(0.9), // lisibilité
                BlendMode.lighten,
              ),
            ),
          ),
        ),

        // 🔲 CONTENU
        ScrollConfiguration(
          behavior: CustomScrollBehavior(),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(height: MediaQuery.of(context).size.height / 20),
              Expanded(
                child: Center(
                  child: Image.asset("assets/images/title.png"), // logo titre
                ),
              ),
              Container(
                width: MediaQuery.of(context).size.width,
                height: 2 * MediaQuery.of(context).size.height / 3,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(50),
                    topRight: Radius.circular(50),
                  ),
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'Thèmes',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'Montserrat',
                              color: Color(0xFF1C8B6C), // 💙 Bleu marocain
                              decorationThickness: 2,
                              decorationColor: Color(0xFF1C8B6C),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: GestureDetector(
                                      onTap: () {
                                        Navigator.pushNamed(context, '/page1');
                                      },
                                      child: ClickableThemeItem(
                                        imagePath: 'assets/images/${themes_images[0]}', // 1.jpg pour Tawhid
                                        text: themes[0], // Tawhid
                                        routeName: '/page1',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ...List.generate((themes.length - 1 + 1) ~/ 2, (index) {
                              final leftIndex = index * 2 + 1; // +1 pour ignorer Tawhid
                              final rightIndex = leftIndex + 1;

                              return Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    if (leftIndex < themes.length)
                                      Flexible(
                                        child: GestureDetector(
                                          onTap: () {
                                            _navigateToTheme(context, themes[leftIndex], leftIndex);
                                          },
                                          child: ClickableThemeItem(
                                            imagePath: 'assets/images/${themes_images[leftIndex]}',
                                            text: themes[leftIndex],
                                            routeName: '/page${leftIndex + 1}',
                                          ),
                                        ),
                                      ),
                                    if (rightIndex < themes.length)
                                      Flexible(
                                        child: GestureDetector(
                                          onTap: () {
                                            _navigateToTheme(context, themes[rightIndex], rightIndex);
                                          },
                                          child: ClickableThemeItem(
                                            imagePath: 'assets/images/${themes_images[rightIndex]}',
                                            text: themes[rightIndex],
                                            routeName: '/page${rightIndex + 1}',
                                          ),
                                        ),
                                      )
                                    else
                                      Flexible(child: Container()), // Espace vide si pas de thème à droite
                                  ],
                                ),
                              );
                            }),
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
      ],
    ),
  );
}

  void _navigateToTheme(BuildContext context, String theme, int index) {
    // Navigation vers les routes /pageX définies dans main.dart
    Navigator.pushNamed(context, '/page${index + 1}');
  }
}