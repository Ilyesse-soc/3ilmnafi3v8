import 'package:flutter/material.dart';

/// Widget robuste pour afficher les images de profil avec gestion d'erreurs complète
class RobustProfileImage extends StatelessWidget {
  final String? profilePic;
  final double radius;
  final Color backgroundColor;
  final Color iconColor;
  final double iconSize;

  const RobustProfileImage({
    Key? key,
    required this.profilePic,
    this.radius = 25,
    this.backgroundColor = Colors.grey,
    this.iconColor = Colors.white,
    this.iconSize = 30,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Vérifier si le profilePic est valide
    final bool hasValidProfilePic = profilePic != null && 
                                   profilePic!.isNotEmpty && 
                                   profilePic != "0" && 
                                   profilePic != "null";

    return CircleAvatar(
      radius: radius,
      backgroundColor: backgroundColor,
      child: hasValidProfilePic 
          ? null 
          : Icon(
              Icons.person, 
              color: iconColor, 
              size: iconSize,
            ),
      backgroundImage: hasValidProfilePic
          ? AssetImage(
              "assets/images/small_profiles/profile$profilePic.PNG",
            )
          : null,
    );
  }
}

/// Widget pour les images de profil clippées en cercle (version pour profile_screen)
class RobustClippedProfileImage extends StatelessWidget {
  final String? profilePic;
  final double size;
  final Color backgroundColor;
  final Color iconColor;
  final double iconSize;

  const RobustClippedProfileImage({
    Key? key,
    required this.profilePic,
    this.size = 92,
    this.backgroundColor = Colors.white,
    this.iconColor = const Color(0xFF133434),
    this.iconSize = 48,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Vérifier si le profilePic est valide
    final bool hasValidProfilePic = profilePic != null && 
                                   profilePic!.isNotEmpty && 
                                   profilePic != "0" && 
                                   profilePic != "null";

    return CircleAvatar(
      radius: size / 2,
      backgroundColor: backgroundColor,
      child: hasValidProfilePic
          ? ClipOval(
              child: Image.asset(
                "assets/images/small_profiles/profile$profilePic.PNG",
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    Icons.person,
                    color: iconColor,
                    size: iconSize,
                  );
                },
              ),
            )
          : Icon(
              Icons.person,
              color: iconColor,
              size: iconSize,
            ),
    );
  }
}