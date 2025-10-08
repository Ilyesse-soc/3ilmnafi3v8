import 'lib/constants.dart';

void main() {
  print('Correspondance thèmes/routes:');
  for (int i = 0; i < themes.length; i++) {
    print('${i + 1}. ${themes[i]} → /page${i + 1}');
  }
}