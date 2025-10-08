# Instructions pour ajouter la police Lateef (OPTIONNEL)

## Problème résolu temporairement ✅
Le texte arabe "بسم الله الرحمن الرحيم" s'affiche maintenant correctement avec la police système par défaut.

## Pour ajouter la police Lateef (optionnel) :

1. **Télécharger la police** :
   - Aller sur : https://software.sil.org/lateef/
   - Télécharger "Lateef-Regular.ttf"
   - Placer le fichier dans le dossier `fonts/`

2. **Configurer pubspec.yaml** :
   ```yaml
   fonts:
     - family: Lateef
       fonts:
         - asset: fonts/Lateef-Regular.ttf
   ```

3. **Modifier le code** :
   ```dart
   Text(
     'بسم الله الرحمن الرحيم',
     style: TextStyle(
       fontSize: 18,
       color: Colors.green.shade700,
       fontWeight: FontWeight.bold,
       fontFamily: 'Lateef', // Ajouter cette ligne
     ),
   ),
   ```

4. **Nettoyer et recompiler** :
   ```cmd
   flutter clean
   flutter pub get
   flutter run -d windows
   ```

## État actuel ✅
L'application fonctionne sans erreur avec la police système par défaut qui gère correctement l'arabe.