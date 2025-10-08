import 'dart:io';

import 'lib/constants.dart';

void main() {
  print('Vérification des thèmes et images:');
  print('Total de thèmes: ${themes.length}');
  print('Total d\'images définies: ${themes_images.length}');
  print('');
  
  for (int i = 0; i < themes.length; i++) {
    String themeName = themes[i];
    String imageName = i < themes_images.length ? themes_images[i] : 'NON DÉFINIE';
    String imagePath = 'assets/images/$imageName';
    
    // Vérifier si le fichier existe
    File imageFile = File('d:\\3ilmnafi3v5\\$imagePath');
    bool exists = imageFile.existsSync();
    
    String status = exists ? '✅' : '❌';
    
    print('${i + 1}. $themeName');
    print('   Image: $imageName $status');
    print('   Route: /page${i + 1}');
    print('');
  }
  
  // Vérifier spécifiquement le thème Science
  int scienceIndex = themes.indexOf('Science');
  if (scienceIndex != -1) {
    print('🎓 THÈME SCIENCE:');
    print('Position: ${scienceIndex + 1}');
    print('Image: ${themes_images[scienceIndex]}');
    print('Chemin: assets/images/${themes_images[scienceIndex]}');
    
    File scienceImage = File('d:\\3ilmnafi3v5\\assets\\images\\${themes_images[scienceIndex]}');
    print('Fichier existe: ${scienceImage.existsSync() ? "OUI ✅" : "NON ❌"}');
  }
}