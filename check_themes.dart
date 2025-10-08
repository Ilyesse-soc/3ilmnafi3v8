import 'lib/constants.dart';

void main() {
  print('Nombre total de thèmes: ${themes.length}');
  print('Position du thème Mariage: ${themes.indexOf("Mariage") + 1}');
  print('\nTous les thèmes:');
  for (int i = 0; i < themes.length; i++) {
    print('${i + 1}. ${themes[i]}');
  }
}