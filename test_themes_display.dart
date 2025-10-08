import 'dart:io';

import 'lib/constants.dart';

void main() {
  print('=== Vérification de l\'affichage des thèmes ===');
  print('Nombre total de thèmes: ${themes.length}');
  print('Nombre d\'images disponibles: ${themes_images.length}');
  print('');
  
  // Vérifier que chaque thème a une image correspondante
  for (int i = 0; i < themes.length; i++) {
    String themeName = themes[i];
    String imagePath = themes_images[i];
    
    print('${i+1}. Thème: "$themeName" -> Image: "$imagePath" -> Route: /page${i+1}');
    
    // Vérifier spécifiquement le thème Science
    if (themeName == 'Science') {
      print('   ✅ Thème Science trouvé en position ${i+1} avec image $imagePath');
    }
  }
  
  print('');
  print('=== Vérification des fichiers d\'images ===');
  Directory assetsDir = Directory('assets/images');
  if (assetsDir.existsSync()) {
    List<FileSystemEntity> files = assetsDir.listSync();
    List<String> jpgFiles = files
        .where((file) => file.path.endsWith('.jpg'))
        .map((file) => file.path.split('\\').last)
        .toList();
    
    jpgFiles.sort();
    print('Images JPG trouvées: ${jpgFiles.length}');
    
    for (String imageFile in jpgFiles) {
      bool isUsed = themes_images.contains(imageFile);
      print('  - $imageFile ${isUsed ? "✅ utilisée" : "❌ non utilisée"}');
    }
    
    // Vérifier spécifiquement 2.jpg pour Science
    if (jpgFiles.contains('2.jpg')) {
      print('');
      print('✅ L\'image 2.jpg pour le thème Science existe bien !');
    } else {
      print('');
      print('❌ L\'image 2.jpg pour le thème Science est manquante !');
    }
  } else {
    print('❌ Le dossier assets/images n\'existe pas !');
  }
  
  print('');
  print('=== Calcul des rangées pour l\'affichage (2 thèmes par rangée) ===');
  int numberOfRows = (themes.length + 1) ~/ 2;
  print('Nombre de rangées calculées: $numberOfRows');
  
  for (int row = 0; row < numberOfRows; row++) {
    int leftIndex = row * 2;
    int rightIndex = row * 2 + 1;
    
    String leftTheme = themes[leftIndex];
    String rightTheme = rightIndex < themes.length ? themes[rightIndex] : '[Vide]';
    
    print('Rangée ${row+1}: "$leftTheme" | "$rightTheme"');
  }
}