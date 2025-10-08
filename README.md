# 🕌 3ilm Nafi3 v7

Une application Flutter dédiée à la diffusion du savoir islamique bénéfique.

## 📱 Description

**3ilm Nafi3** est une application mobile développée en Flutter qui permet aux utilisateurs de découvrir et d'apprendre l'Islam à travers une interface moderne et intuitive. L'application offre un parcours éducatif complet avec des contenus authentiques et des fonctionnalités sociales.

## ✨ Fonctionnalités principales

### 🏠 Navigation intuitive
- **5 onglets principaux** avec des icônes personnalisées
- Navigation fluide entre les différentes sections
- Interface adaptée aux mobiles et desktop

### 🎓 Découvrir l'Islam (NOUVEAU)
- **Parcours éducatif structuré** pour les débutants
- 6 modules d'apprentissage interactifs :
  - Les 5 Piliers de l'Islam
  - Les Articles de Foi  
  - Histoire du Prophète Muhammad ﷺ
  - Le Noble Coran
  - La Prière en Islam
  - Éthique et Morale Islamique
- **Design immersif** avec animations et citations du Coran
- Système de catégories et difficulté progressive

### 🎨 Thèmes islamiques
- **32 thèmes couvrant** tous les aspects de l'Islam
- Navigation par catégories (Tawhid, Science, Prière, etc.)
- Images et contenus authentiques
- Système de sous-catégories détaillé

### 📺 3ilmTV
- Plateforme de streaming éducatif
- Vidéos de savants reconnus
- Système d'upload pour les étudiants
- Interface moderne avec glassmorphism

### 👥 Fonctionnalités sociales
- Système de suivi (follow/unfollow)
- Notifications personnalisées
- Profils utilisateurs
- Partage de contenus

## 🛠️ Technologies utilisées

### Frontend (Mobile)
- **Flutter 3.x** - Framework multiplateforme
- **Dart** - Langage de programmation
- **Google Fonts** - Typographie Montserrat
- **Material Design 3** - Interface moderne

### Backend (API)
- **Node.js** - Serveur JavaScript
- **Express.js** - Framework web
- **PostgreSQL** - Base de données relationnelle
- **Multer** - Upload de fichiers
- **JWT** - Authentification (prévu)

### Fonctionnalités techniques
- **Animations Flutter** - Transitions fluides
- **Navigation par routes** - 32 routes thématiques
- **Glassmorphism UI** - Effets visuels modernes
- **Responsive design** - Adaptation multi-écrans
- **Hot reload** - Développement rapide

## 🚀 Installation et lancement

### Prérequis
- Flutter SDK (≥ 3.0.0)
- Dart SDK
- Android Studio / VS Code
- Node.js (pour le backend)
- PostgreSQL

### ⚠️ Note importante sur les fichiers vidéo
Les fichiers vidéo volumineux (>100MB) ne sont pas inclus dans ce repository GitHub en raison des limitations de taille. Pour obtenir les vidéos complètes :
- Contactez [@Ilyesse-soc](https://github.com/Ilyesse-soc)
- Ou utilisez vos propres vidéos en les plaçant dans `assets/videos/mp4/`

### Installation Flutter
```bash
# Cloner le projet
git clone https://github.com/Ilyesse-soc/3ilmnafi3v7.git
cd 3ilmnafi3v7

# Installer les dépendances
flutter pub get

# Lancer l'application
flutter run
```

### Installation Backend
```bash
# Aller dans le dossier serveur
cd server

# Installer les dépendances
npm install

# Configurer la base de données
# Créer un fichier .env avec vos paramètres PostgreSQL

# Lancer le serveur
npm start
```

## 📁 Structure du projet

```
3ilmnafi3v7/
├── lib/
│   ├── main.dart                 # Point d'entrée
│   ├── screens/
│   │   ├── home_screen.dart      # Écran d'accueil avec thèmes
│   │   ├── discover_islam_page.dart  # Nouveau parcours éducatif
│   │   ├── lives_series_page.dart    # 3ilmTV
│   │   └── ...
│   ├── widgets/
│   ├── services/
│   └── constants/
├── assets/
│   └── images/                   # Images et icônes
├── server/                       # Backend Node.js
├── android/                      # Configuration Android
├── windows/                      # Configuration Windows
└── README.md
```

## 🎯 Roadmap v7

### ✅ Terminé
- [x] Nouveau composant "Découvrir l'Islam"
- [x] Navigation améliorée avec 5 onglets
- [x] Design moderne avec animations
- [x] 32 thèmes islamiques fonctionnels
- [x] Backend API structuré

### 🔄 En cours
- [ ] Système d'amitié complet
- [ ] Authentification JWT
- [ ] Upload de vidéos optimisé
- [ ] Notifications push

### 🔮 Prévu v8
- [ ] Mode hors ligne
- [ ] Synchronisation multi-appareils  
- [ ] Qibla et horaires de prière
- [ ] Lecteur audio pour récitations
- [ ] Système de favoris avancé

## 🤝 Contribution

Les contributions sont les bienvenues ! Pour contribuer :

1. Fork le projet
2. Créer une branche feature (`git checkout -b feature/nouvelle-fonctionnalite`)
3. Commit vos changements (`git commit -m 'Ajout nouvelle fonctionnalité'`)
4. Push vers la branche (`git push origin feature/nouvelle-fonctionnalite`)
5. Ouvrir une Pull Request

## 📄 Licence

Ce projet est sous licence MIT - voir le fichier [LICENSE](LICENSE) pour plus de détails.

## 👨‍💻 Auteur

**Ilyesse** - [@Ilyesse-soc](https://github.com/Ilyesse-soc)

## 🙏 Remerciements

- À tous les savants qui propagent le savoir authentique
- À la communauté Flutter pour les outils exceptionnels
- Aux beta testeurs pour leurs retours précieux

---

> *"Celui qui emprunte un chemin à la recherche d'un savoir, Allah lui facilite un chemin vers le Paradis"* - Hadith

**Qu'Allah bénisse ce projet et le rende bénéfique pour la Oummah** 🤲
