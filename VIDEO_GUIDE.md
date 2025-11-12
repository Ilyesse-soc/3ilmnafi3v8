# Guide des Vidéos - Discover Islam Page

## Problèmes de lecture vidéo et solutions

### Problème identifié
L'erreur `UnimplementedError: init() has not been implemented` indique que le plugin `video_player` ne fonctionne pas correctement sur Windows.

### Solutions implémentées

#### 1. **Utilisation de Chewie**
- Remplacement du `VideoPlayer` direct par `Chewie`
- Chewie est un wrapper plus robuste qui gère mieux les erreurs
- Contrôles vidéo intégrés (play/pause/seek)

#### 2. **Système de fallback intelligent**
- Si Chewie échoue, basculement automatique vers une simulation
- Simulation avec barre de progression et interface visuelle
- L'utilisateur peut toujours progresser dans l'expérience

#### 3. **Interface améliorée**
- Correction du débordement (overflow) des boutons
- Texte plus court pour éviter les problèmes d'affichage
- Contraintes de taille sur les boutons

### Fichiers vidéo disponibles
- `assets/videos/mp4/video1.mp4` - La terre a-t-elle un créateur ?
- `assets/videos/mp4/video2.mp4` - Méditation sur le monde
- `assets/videos/mp4/video4.mp4` - Découvrir l'islam
- `assets/videos/mp4/video6.mp4` - Comment se convertir

### Fichier audio
- `assets/audio/shahada.mp3` - Récitation de la Shahada

## Fonctionnement du système vidéo

1. **Tentative de lecture normale** avec Chewie
2. **En cas d'échec** → Simulation avec dialogue modal
3. **Progression maintenue** même en mode simulation
4. **Déblocage séquentiel** des vidéos suivantes

## Tests à effectuer

### Test 1: Lecture normale
1. Ouvrir l'app
2. Aller sur la page Découverte
3. Cliquer sur "Regarder" pour la première vidéo
4. Vérifier si le player Chewie s'affiche

### Test 2: Mode simulation
1. Si l'erreur `UnimplementedError` apparaît
2. Vérifier que la dialogue de simulation s'ouvre
3. Observer la barre de progression
4. Confirmer que la vidéo est marquée comme "Vue" après

### Test 3: Audio Shahada
1. Progresser jusqu'à la section Shahada
2. Cliquer sur "Écouter"
3. Vérifier la lecture de `assets/audio/shahada.mp3`

## Notes techniques

- **Compatibilité**: Windows nécessite des plugins vidéo spéciaux
- **Alternative**: Considérer l'utilisation de vidéos en ligne (YouTube/Vimeo)
- **Performance**: Le mode simulation est plus léger et fonctionne toujours

## Améliorations futures possibles

1. **Intégration YouTube**: Remplacer les assets par des URLs YouTube
2. **Player web**: Utiliser un player HTML5 pour Windows
3. **Cache intelligent**: Télécharger les vidéos à la demande
4. **Sous-titres**: Ajouter des sous-titres pour l'accessibilité