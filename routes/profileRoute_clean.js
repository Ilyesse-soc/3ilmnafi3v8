const express = require('express');
const router = express.Router();

// 💾 STOCKAGE TEMPORAIRE EN MÉMOIRE POUR LES LIKES
// En production, utilisez une vraie base de données
const profileLikes = new Map(); // profileId -> { count: number, likedBy: Set<userId> }

function getProfileLikeData(profileId) {
  if (!profileLikes.has(profileId)) {
    profileLikes.set(profileId, {
      count: 0, // ✅ COMPTEUR INCRÉMENTAL (commence à 0)
      likedBy: new Set()
    });
  }
  return profileLikes.get(profileId);
}

// ==========================================
// 🔥 ROUTES PROFILE LIKE/UNLIKE
// ==========================================

// Route POST pour liker un profil
router.post('/:profileId/like', async (req, res) => {
  try {
    const { profileId } = req.params;
    const { userId } = req.body;

    if (!userId) {
      return res.status(400).json({
        success: false,
        message: 'userId requis'
      });
    }

    console.log(`[LIKE] Tentative de like du profil ${profileId} par l'utilisateur ${userId}`);

    const profileData = getProfileLikeData(profileId);
    
    // Vérifier si l'utilisateur a déjà liké
    if (profileData.likedBy.has(userId)) {
      console.log(`[LIKE] ⚠️ Utilisateur ${userId} a déjà liké le profil ${profileId}`);
      return res.status(409).json({
        success: false,
        message: 'Vous avez déjà liké ce profil',
        currentCount: profileData.count
      });
    }

    // ✅ SYSTÈME INCRÉMENTAL : +1 pour chaque nouveau like
    profileData.count += 1;
    profileData.likedBy.add(userId);

    console.log(`[LIKE] ✅ Profil ${profileId} liké avec succès! Nouveau compteur: ${profileData.count}`);

    res.status(200).json({
      success: true,
      message: 'Profil liké avec succès',
      likeCount: profileData.count,
      isLiked: true
    });

  } catch (error) {
    console.error('[LIKE] ❌ Erreur:', error);
    res.status(500).json({
      success: false,
      message: 'Erreur interne du serveur'
    });
  }
});

// Route POST pour unliker un profil
router.post('/:profileId/unlike', async (req, res) => {
  try {
    const { profileId } = req.params;
    const { userId } = req.body;

    if (!userId) {
      return res.status(400).json({
        success: false,
        message: 'userId requis'
      });
    }

    console.log(`[UNLIKE] Tentative d'unlike du profil ${profileId} par l'utilisateur ${userId}`);

    const profileData = getProfileLikeData(profileId);
    
    // Vérifier si l'utilisateur a liké avant
    if (!profileData.likedBy.has(userId)) {
      console.log(`[UNLIKE] ⚠️ Utilisateur ${userId} n'a pas liké le profil ${profileId}`);
      return res.status(409).json({
        success: false,
        message: 'Vous n\'avez pas encore liké ce profil',
        currentCount: profileData.count
      });
    }

    // ✅ SYSTÈME INCRÉMENTAL : -1 pour chaque unlike (mais ne descend pas en dessous de 0)
    if (profileData.count > 0) {
      profileData.count -= 1;
    }
    profileData.likedBy.delete(userId);

    console.log(`[UNLIKE] ✅ Profil ${profileId} unliké avec succès! Nouveau compteur: ${profileData.count}`);

    res.status(200).json({
      success: true,
      message: 'Like retiré avec succès',
      likeCount: profileData.count,
      isLiked: false
    });

  } catch (error) {
    console.error('[UNLIKE] ❌ Erreur:', error);
    res.status(500).json({
      success: false,
      message: 'Erreur interne du serveur'
    });
  }
});

// Route GET pour récupérer les statistiques d'un profil
router.get('/:profileId/likes', async (req, res) => {
  try {
    const { profileId } = req.params;
    const { userId } = req.query;

    console.log(`[GET_LIKES] Récupération des likes pour le profil ${profileId}`);

    const profileData = getProfileLikeData(profileId);
    const isLiked = userId ? profileData.likedBy.has(userId) : false;

    res.status(200).json({
      success: true,
      profileId: profileId,
      likeCount: profileData.count,
      isLiked: isLiked,
      totalUsers: profileData.likedBy.size
    });

  } catch (error) {
    console.error('[GET_LIKES] ❌ Erreur:', error);
    res.status(500).json({
      success: false,
      message: 'Erreur interne du serveur'
    });
  }
});

// Route de test (garder pour vérification)
router.get('/test', (req, res) => {
  res.json({ 
    success: true, 
    message: 'Route profileRoute fonctionne!',
    timestamp: new Date().toISOString()
  });
});

module.exports = router;