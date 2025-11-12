const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
const multer = require('multer');
const path = require('path');
const fs = require('fs');

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(cors());
app.use(express.json({ limit: '50mb' }));
app.use(express.urlencoded({ extended: true, limit: '50mb' }));

// Servir les fichiers statiques (uploads)
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

// Connexion MongoDB
mongoose.connect('mongodb://localhost:27017/3ilmnafi3', {
  useNewUrlParser: true,
  useUnifiedTopology: true,
});

// Schémas MongoDB
const userSchema = new mongoose.Schema({
  username: { type: String, required: true },
  email: { type: String, required: true, unique: true },
  password: { type: String, required: true },
  name: String,
  profilePic: String,
  image: String,
  bio: String,
  isActive: { type: Boolean, default: true },
  
  // Nouveaux champs pour le système de likes profil
  likesCount: { type: Number, default: 0 },
  likedBy: [{ type: String }], // IDs des utilisateurs qui ont liké ce profil
  
}, { timestamps: true });

const videoSchema = new mongoose.Schema({
  title: { type: String, required: true },
  description: String,
  url: String,
  videoUrl: String,
  imageUrl: String,
  uploader: {
    id: { type: String, required: true },
    username: String,
    image: String
  },
  themeId: String,
  subcategories: [String],
  themes: [{ name: String, id: String }],
  reference: String,
  likesCount: { type: Number, default: 0 },
  likesUsers: [String],
  isValid: { type: Boolean, default: false },
  
  // Champs pour le profil du créateur (dénormalisés pour performance)
  authorId: String,
  authorName: String,
  authorAvatar: String,
  
}, { timestamps: true });

const themeSchema = new mongoose.Schema({
  name: { type: String, required: true },
  description: String,
  color: String,
  icon: String,
  subcategories: [String],
  isActive: { type: Boolean, default: true },
}, { timestamps: true });

// Modèles
const User = mongoose.model('User', userSchema);
const Video = mongoose.model('Video', videoSchema);
const Theme = mongoose.model('Theme', themeSchema);

// Configuration multer pour upload
const storage = multer.diskStorage({
  destination: function (req, file, cb) {
    const uploadDir = 'uploads/';
    if (!fs.existsSync(uploadDir)) {
      fs.mkdirSync(uploadDir, { recursive: true });
    }
    cb(null, uploadDir);
  },
  filename: function (req, file, cb) {
    const uniqueName = Date.now() + '-' + Math.round(Math.random() * 1E9) + path.extname(file.originalname);
    cb(null, uniqueName);
  }
});

const upload = multer({ 
  storage: storage,
  limits: { fileSize: 100 * 1024 * 1024 } // 100MB limit
});

// ==========================================
// NOUVELLES API POUR LE SYSTÈME DE LIKES PROFIL
// ==========================================

// 1. LIKER UN PROFIL
app.post('/api/profiles/:profileId/like', async (req, res) => {
  try {
    const { profileId } = req.params;
    const { userId } = req.body;

    console.log(`🚀 Tentative de like profil ${profileId} par ${userId}`);

    if (!profileId || !userId) {
      return res.status(400).json({ 
        success: false,
        error: 'ProfileId et userId requis' 
      });
    }

    // Vérifier que le profil existe
    const profile = await User.findById(profileId);
    if (!profile) {
      return res.status(404).json({ 
        success: false,
        error: 'Profil introuvable' 
      });
    }

    // Vérifier si l'utilisateur a déjà liké ce profil
    if (profile.likedBy && profile.likedBy.includes(userId)) {
      return res.status(400).json({ 
        success: false,
        error: 'Profil déjà liké par cet utilisateur' 
      });
    }

    // Ajouter le like
    const updatedProfile = await User.findByIdAndUpdate(
      profileId, 
      {
        $push: { likedBy: userId },
        $inc: { likesCount: 1 }
      },
      { new: true }
    );

    console.log(`✅ Profil ${profileId} liké par ${userId}. Nouveau total: ${updatedProfile.likesCount}`);
    
    res.json({
      success: true,
      likesCount: updatedProfile.likesCount || 0,
      isLiked: true,
      message: `Vous aimez maintenant ${updatedProfile.username || 'ce profil'}`
    });

  } catch (error) {
    console.error('❌ Erreur lors du like du profil:', error);
    res.status(500).json({ 
      success: false,
      error: 'Erreur serveur lors du like' 
    });
  }
});

// 2. UNLIKER UN PROFIL
app.post('/api/profiles/:profileId/unlike', async (req, res) => {
  try {
    const { profileId } = req.params;
    const { userId } = req.body;

    console.log(`🚀 Tentative d'unlike profil ${profileId} par ${userId}`);

    if (!profileId || !userId) {
      return res.status(400).json({ 
        success: false,
        error: 'ProfileId et userId requis' 
      });
    }

    // Vérifier que le profil existe
    const profile = await User.findById(profileId);
    if (!profile) {
      return res.status(404).json({ 
        success: false,
        error: 'Profil introuvable' 
      });
    }

    // Vérifier si l'utilisateur a liké ce profil
    if (!profile.likedBy || !profile.likedBy.includes(userId)) {
      return res.status(400).json({ 
        success: false,
        error: 'Profil pas encore liké par cet utilisateur' 
      });
    }

    // Retirer le like
    const updatedProfile = await User.findByIdAndUpdate(
      profileId, 
      {
        $pull: { likedBy: userId },
        $inc: { likesCount: -1 }
      },
      { new: true }
    );

    // S'assurer que likesCount ne devient pas négatif
    if (updatedProfile.likesCount < 0) {
      await User.findByIdAndUpdate(profileId, { likesCount: 0 });
      updatedProfile.likesCount = 0;
    }

    console.log(`✅ Profil ${profileId} unliké par ${userId}. Nouveau total: ${updatedProfile.likesCount}`);
    
    res.json({
      success: true,
      likesCount: updatedProfile.likesCount || 0,
      isLiked: false,
      message: `Vous n'aimez plus ${updatedProfile.username || 'ce profil'}`
    });

  } catch (error) {
    console.error('❌ Erreur lors de l\'unlike du profil:', error);
    res.status(500).json({ 
      success: false,
      error: 'Erreur serveur lors de l\'unlike' 
    });
  }
});

// 3. RÉCUPÉRER LES INFOS DE LIKE D'UN PROFIL
app.get('/api/profiles/:profileId/likes', async (req, res) => {
  try {
    const { profileId } = req.params;
    const { userId } = req.query;

    if (!profileId) {
      return res.status(400).json({ 
        success: false,
        error: 'ProfileId requis' 
      });
    }

    // Récupérer le profil
    const profile = await User.findById(profileId);
    if (!profile) {
      return res.status(404).json({ 
        success: false,
        error: 'Profil introuvable' 
      });
    }

    const likesCount = profile.likesCount || 0;
    const isLikedByUser = userId && profile.likedBy ? profile.likedBy.includes(userId) : false;

    res.json({
      success: true,
      likesCount,
      isLikedByUser,
      profileName: profile.username || profile.name
    });

  } catch (error) {
    console.error('❌ Erreur lors de la récupération des likes du profil:', error);
    res.status(500).json({ 
      success: false,
      error: 'Erreur serveur' 
    });
  }
});

// 4. RÉCUPÉRER LES PROFILS LES PLUS LIKÉS
app.get('/api/profiles/top-liked', async (req, res) => {
  try {
    const { limit = 10 } = req.query;

    const topProfiles = await User.find({ isActive: true })
      .sort({ likesCount: -1 })
      .limit(parseInt(limit))
      .select('_id username name profilePic image likesCount bio');

    res.json({
      success: true,
      profiles: topProfiles
    });

  } catch (error) {
    console.error('❌ Erreur lors de la récupération des top profils:', error);
    res.status(500).json({ 
      success: false,
      error: 'Erreur serveur' 
    });
  }
});

// ==========================================
// API VIDÉOS MODIFIÉES POUR INCLURE LES INFOS PROFIL
// ==========================================

// 5. RÉCUPÉRER LES VIDÉOS D'UN THÈME AVEC INFOS PROFIL
app.get('/api/videos/isvalid/theme/:themeId', async (req, res) => {
  try {
    const { themeId } = req.params;
    const { includeAuthorInfo, userId } = req.query;

    console.log(`🔍 Récupération vidéos thème ${themeId}, includeAuthorInfo=${includeAuthorInfo}, userId=${userId}`);

    // Requête de base pour les vidéos
    const videos = await Video.find({ 
      themeId: themeId, 
      isValid: true 
    }).sort({ createdAt: -1 });

    let enrichedVideos = videos.map(v => v.toObject());

    // Si includeAuthorInfo=true, enrichir avec les infos des profils
    if (includeAuthorInfo === 'true') {
      console.log(`📊 Enrichissement de ${videos.length} vidéos avec les infos profils`);
      
      enrichedVideos = await Promise.all(videos.map(async (video) => {
        let authorInfo = {
          _id: video.uploader?.id || video.authorId || '',
          name: video.uploader?.username || video.authorName || 'Auteur inconnu',
          avatar: video.uploader?.image || video.authorAvatar || null,
          likesCount: 0,
        };

        // Récupérer les vraies infos du profil depuis la DB
        const authorId = video.uploader?.id || video.authorId;
        if (authorId) {
          try {
            const author = await User.findById(authorId);
            if (author) {
              authorInfo = {
                _id: author._id.toString(),
                name: author.username || author.name || 'Auteur inconnu',
                avatar: author.profilePic || author.image || null,
                likesCount: author.likesCount || 0,
              };
            }
          } catch (err) {
            console.warn(`⚠️ Impossible de récupérer l'auteur ${authorId}:`, err.message);
          }
        }

        // Vérifier si l'utilisateur actuel like ce profil
        let isAuthorLikedByCurrentUser = false;
        if (userId && authorInfo._id) {
          try {
            const author = await User.findById(authorInfo._id);
            isAuthorLikedByCurrentUser = author?.likedBy?.includes(userId) || false;
          } catch (err) {
            // Ignorer l'erreur silencieusement
          }
        }

        return {
          ...video.toObject(),
          author: authorInfo,
          authorId: authorInfo._id,
          authorName: authorInfo.name,
          authorAvatar: authorInfo.avatar,
          authorLikesCount: authorInfo.likesCount,
          isAuthorLikedByCurrentUser
        };
      }));

      console.log(`✅ ${enrichedVideos.length} vidéos enrichies avec succès`);
    }

    res.json({
      success: true,
      videos: enrichedVideos,
      total: enrichedVideos.length,
      themeId
    });

  } catch (error) {
    console.error('❌ Erreur lors de la récupération des vidéos:', error);
    res.status(500).json({ 
      success: false,
      error: 'Erreur serveur lors de la récupération des vidéos' 
    });
  }
});

// 6. RÉCUPÉRER LES VIDÉOS D'UNE SOUS-CATÉGORIE AVEC INFOS PROFIL
app.get('/api/videos/isvalid/theme/:themeId/subcategory/:subcategoryName', async (req, res) => {
  try {
    const { themeId, subcategoryName } = req.params;
    const { includeAuthorInfo, userId } = req.query;

    console.log(`🔍 Récupération vidéos sous-catégorie ${subcategoryName} du thème ${themeId}`);

    // Requête pour les vidéos de la sous-catégorie
    const videos = await Video.find({ 
      themeId: themeId, 
      subcategories: subcategoryName,
      isValid: true 
    }).sort({ createdAt: -1 });

    let enrichedVideos = videos.map(v => v.toObject());

    // Si includeAuthorInfo=true, enrichir avec les infos des profils
    if (includeAuthorInfo === 'true') {
      enrichedVideos = await Promise.all(videos.map(async (video) => {
        let authorInfo = {
          _id: video.uploader?.id || video.authorId || '',
          name: video.uploader?.username || video.authorName || 'Auteur inconnu',
          avatar: video.uploader?.image || video.authorAvatar || null,
          likesCount: 0,
        };

        // Récupérer les vraies infos du profil
        const authorId = video.uploader?.id || video.authorId;
        if (authorId) {
          try {
            const author = await User.findById(authorId);
            if (author) {
              authorInfo = {
                _id: author._id.toString(),
                name: author.username || author.name || 'Auteur inconnu',
                avatar: author.profilePic || author.image || null,
                likesCount: author.likesCount || 0,
              };
            }
          } catch (err) {
            console.warn(`⚠️ Impossible de récupérer l'auteur ${authorId}`);
          }
        }

        // Vérifier si l'utilisateur actuel like ce profil
        let isAuthorLikedByCurrentUser = false;
        if (userId && authorInfo._id) {
          try {
            const author = await User.findById(authorInfo._id);
            isAuthorLikedByCurrentUser = author?.likedBy?.includes(userId) || false;
          } catch (err) {
            // Ignorer
          }
        }

        return {
          ...video.toObject(),
          author: authorInfo,
          authorId: authorInfo._id,
          authorName: authorInfo.name,
          authorAvatar: authorInfo.avatar,
          authorLikesCount: authorInfo.likesCount,
          isAuthorLikedByCurrentUser
        };
      }));
    }

    res.json({
      success: true,
      videos: enrichedVideos,
      total: enrichedVideos.length,
      themeId,
      subcategory: subcategoryName
    });

  } catch (error) {
    console.error('❌ Erreur lors de la récupération des vidéos de sous-catégorie:', error);
    res.status(500).json({ 
      success: false,
      error: 'Erreur serveur' 
    });
  }
});

// ==========================================
// API EXISTANTES (UTILISATEURS, VIDÉOS, etc.)
// ==========================================

// Authentification utilisateur
app.post('/api/auth/login', async (req, res) => {
  try {
    const { email, password } = req.body;
    
    const user = await User.findOne({ email, password });
    if (!user) {
      return res.status(401).json({ 
        success: false, 
        message: 'Identifiants invalides' 
      });
    }

    res.json({
      success: true,
      user: {
        id: user._id,
        username: user.username,
        email: user.email,
        name: user.name,
        profilePic: user.profilePic,
        likesCount: user.likesCount || 0
      },
      message: 'Connexion réussie'
    });
  } catch (error) {
    console.error('❌ Erreur login:', error);
    res.status(500).json({ success: false, message: 'Erreur serveur' });
  }
});

// Inscription utilisateur
app.post('/api/auth/register', async (req, res) => {
  try {
    const { username, email, password, name } = req.body;
    
    const existingUser = await User.findOne({ email });
    if (existingUser) {
      return res.status(400).json({ 
        success: false, 
        message: 'Email déjà utilisé' 
      });
    }

    const newUser = new User({
      username,
      email,
      password,
      name,
      likesCount: 0,
      likedBy: []
    });

    await newUser.save();

    res.json({
      success: true,
      user: {
        id: newUser._id,
        username: newUser.username,
        email: newUser.email,
        name: newUser.name,
        likesCount: 0
      },
      message: 'Inscription réussie'
    });
  } catch (error) {
    console.error('❌ Erreur inscription:', error);
    res.status(500).json({ success: false, message: 'Erreur serveur' });
  }
});

// Upload de fichier
app.post('/api/upload', upload.single('file'), (req, res) => {
  try {
    if (!req.file) {
      return res.status(400).json({ 
        success: false, 
        message: 'Aucun fichier uploadé' 
      });
    }

    res.json({
      success: true,
      filename: req.file.filename,
      originalName: req.file.originalname,
      size: req.file.size,
      url: `/uploads/${req.file.filename}`
    });
  } catch (error) {
    console.error('❌ Erreur upload:', error);
    res.status(500).json({ success: false, message: 'Erreur upload' });
  }
});

// Récupérer toutes les vidéos validées
app.get('/api/videos/isvalid', async (req, res) => {
  try {
    const { includeAuthorInfo, userId } = req.query;
    
    const videos = await Video.find({ isValid: true }).sort({ createdAt: -1 });
    
    let result = videos.map(v => v.toObject());
    
    // Enrichir avec les infos profil si demandé
    if (includeAuthorInfo === 'true') {
      result = await Promise.all(videos.map(async (video) => {
        const authorId = video.uploader?.id || video.authorId;
        let authorInfo = {
          _id: authorId || '',
          name: video.uploader?.username || 'Auteur inconnu',
          avatar: video.uploader?.image || null,
          likesCount: 0,
        };

        if (authorId) {
          try {
            const author = await User.findById(authorId);
            if (author) {
              authorInfo = {
                _id: author._id.toString(),
                name: author.username || author.name || 'Auteur inconnu',
                avatar: author.profilePic || author.image || null,
                likesCount: author.likesCount || 0,
              };
            }
          } catch (err) {
            // Ignorer
          }
        }

        let isAuthorLikedByCurrentUser = false;
        if (userId && authorInfo._id) {
          try {
            const author = await User.findById(authorInfo._id);
            isAuthorLikedByCurrentUser = author?.likedBy?.includes(userId) || false;
          } catch (err) {
            // Ignorer
          }
        }

        return {
          ...video.toObject(),
          author: authorInfo,
          authorId: authorInfo._id,
          authorName: authorInfo.name,
          authorAvatar: authorInfo.avatar,
          authorLikesCount: authorInfo.likesCount,
          isAuthorLikedByCurrentUser
        };
      }));
    }

    res.json({
      success: true,
      videos: result,
      total: result.length
    });
  } catch (error) {
    console.error('❌ Erreur récupération vidéos:', error);
    res.status(500).json({ success: false, message: 'Erreur serveur' });
  }
});

// Ajouter une nouvelle vidéo
app.post('/api/videos', async (req, res) => {
  try {
    const videoData = req.body;
    
    // S'assurer que l'authorId est défini
    if (videoData.uploader?.id && !videoData.authorId) {
      videoData.authorId = videoData.uploader.id;
    }
    if (videoData.uploader?.username && !videoData.authorName) {
      videoData.authorName = videoData.uploader.username;
    }
    
    const newVideo = new Video(videoData);
    await newVideo.save();

    res.json({
      success: true,
      video: newVideo,
      message: 'Vidéo ajoutée avec succès'
    });
  } catch (error) {
    console.error('❌ Erreur ajout vidéo:', error);
    res.status(500).json({ success: false, message: 'Erreur serveur' });
  }
});

// Récupérer un utilisateur par ID
app.get('/api/users/:userId', async (req, res) => {
  try {
    const { userId } = req.params;
    const user = await User.findById(userId).select('-password');
    
    if (!user) {
      return res.status(404).json({ 
        success: false, 
        message: 'Utilisateur introuvable' 
      });
    }

    res.json({
      success: true,
      user: {
        ...user.toObject(),
        likesCount: user.likesCount || 0
      }
    });
  } catch (error) {
    console.error('❌ Erreur récupération utilisateur:', error);
    res.status(500).json({ success: false, message: 'Erreur serveur' });
  }
});

// Route de test
app.get('/api/test', (req, res) => {
  res.json({ 
    success: true, 
    message: 'Serveur 3ilm Nafi3 avec système de likes profil fonctionnel !',
    timestamp: new Date().toISOString(),
    features: [
      'Likes sur profils utilisateurs',
      'API enrichies avec infos profil',
      'Gestion des compteurs de likes',
      'Système complet de gestion vidéos'
    ]
  });
});

// Middleware de gestion d'erreurs
app.use((err, req, res, next) => {
  console.error('❌ Erreur serveur:', err);
  res.status(500).json({ 
    success: false, 
    message: 'Erreur interne du serveur' 
  });
});

// Route 404
app.use('*', (req, res) => {
  res.status(404).json({ 
    success: false, 
    message: 'Route non trouvée' 
  });
});

// Démarrage du serveur
app.listen(PORT, () => {
  console.log(`🚀 Serveur 3ilm Nafi3 démarré sur le port ${PORT}`);
  console.log(`📱 API Profile Likes disponible sur http://localhost:${PORT}/api`);
  console.log(`🔥 Nouvelles fonctionnalités:`);
  console.log(`   • POST /api/profiles/:id/like - Liker un profil`);
  console.log(`   • POST /api/profiles/:id/unlike - Unliker un profil`);
  console.log(`   • GET /api/profiles/:id/likes - Info likes profil`);
  console.log(`   • GET /api/profiles/top-liked - Top profils likés`);
  console.log(`   • GET /api/videos/isvalid/theme/:id?includeAuthorInfo=true - Vidéos avec infos profil`);
});

// Gestion propre de l'arrêt
process.on('SIGTERM', () => {
  console.log('🛑 Arrêt du serveur...');
  mongoose.connection.close();
  process.exit(0);
});

module.exports = app;