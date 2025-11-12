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

// Middleware d'authentification simulé (remplacer par votre vraie auth)
function requireAuth(req, res, next) {
  // Pour l'instant, on utilise userId du body/query, mais en production
  // il faudrait extraire depuis le token JWT/session
  const userId = req.body?.userId || req.query?.userId || req.headers['x-user-id'];
  
  if (!userId) {
    return res.status(401).json({
      ok: false,
      error: 'Authentication required',
      message: 'userId requis'
    });
  }
  
  req.userId = userId;
  next();
}

// ==========================================
// 🔥 ROUTES PROFILE LIKE/UNLIKE - API RESTFUL
// ==========================================

// POST /api/profiles/:id/like → like idempotent
router.post('/:id/like', requireAuth, async (req, res) => {
  try {
    const profileId = req.params.id;
    const userId = req.userId;

    console.log(`[LIKE] Tentative de like du profil ${profileId} par l'utilisateur ${userId}`);

    const profileData = getProfileLikeData(profileId);
    
    // ✅ IDEMPOTENT : Si déjà liké, on retourne le statut actuel
    if (profileData.likedBy.has(userId)) {
      console.log(`[LIKE] ℹ️ Utilisateur ${userId} a déjà liké le profil ${profileId} (idempotent)`);
      return res.status(201).json({
        ok: true,
        profileId: profileId,
        liked: true,
        likesCount: profileData.count
      });
    }

    // ✅ SYSTÈME INCRÉMENTAL : +1 pour chaque nouveau like
    profileData.count += 1;
    profileData.likedBy.add(userId);

    console.log(`[LIKE] ✅ Profil ${profileId} liké avec succès! Nouveau compteur: ${profileData.count}`);

    res.status(201).json({
      ok: true,
      profileId: profileId,
      liked: true,
      likesCount: profileData.count
    });

  } catch (error) {
    console.error('[LIKE] ❌ Erreur:', error);
    res.status(500).json({
      ok: false,
      error: 'Internal server error',
      message: 'Erreur interne du serveur'
    });
  }
});

// DELETE /api/profiles/:id/like → unlike idempotent
router.delete('/:id/like', requireAuth, async (req, res) => {
  try {
    const profileId = req.params.id;
    const userId = req.userId;

    console.log(`[UNLIKE] Tentative d'unlike du profil ${profileId} par l'utilisateur ${userId}`);

    const profileData = getProfileLikeData(profileId);
    
    // ✅ IDEMPOTENT : Si pas encore liké, on retourne le statut actuel
    if (!profileData.likedBy.has(userId)) {
      console.log(`[UNLIKE] ℹ️ Utilisateur ${userId} n'a pas liké le profil ${profileId} (idempotent)`);
      return res.status(200).json({
        ok: true,
        profileId: profileId,
        liked: false,
        likesCount: profileData.count
      });
    }

    // ✅ SYSTÈME INCRÉMENTAL : -1 pour chaque unlike (mais ne descend pas en dessous de 0)
    if (profileData.count > 0) {
      profileData.count -= 1;
    }
    profileData.likedBy.delete(userId);

    console.log(`[UNLIKE] ✅ Profil ${profileId} unliké avec succès! Nouveau compteur: ${profileData.count}`);

    res.status(200).json({
      ok: true,
      profileId: profileId,
      liked: false,
      likesCount: profileData.count
    });

  } catch (error) {
    console.error('[UNLIKE] ❌ Erreur:', error);
    res.status(500).json({
      ok: false,
      error: 'Internal server error',
      message: 'Erreur interne du serveur'
    });
  }
});

// GET /api/profiles/:id/likes → récupérer les statistiques d'un profil
router.get('/:id/likes', async (req, res) => {
  try {
    const profileId = req.params.id;
    const userId = req.query.userId; // optionnel pour GET

    console.log(`[GET_LIKES] Récupération des likes pour le profil ${profileId}`);

    const profileData = getProfileLikeData(profileId);
    const isLiked = userId ? profileData.likedBy.has(userId) : false;

    res.status(200).json({
      ok: true,
      profileId: profileId,
      liked: isLiked,
      likesCount: profileData.count,
      totalUsers: profileData.likedBy.size
    });

  } catch (error) {
    console.error('[GET_LIKES] ❌ Erreur:', error);
    res.status(500).json({
      ok: false,
      error: 'Internal server error',
      message: 'Erreur interne du serveur'
    });
  }
});

// Route de test (garder pour vérification)
router.get('/test', (req, res) => {
  res.json({ 
    ok: true, 
    message: 'Route profileRoute fonctionne!',
    timestamp: new Date().toISOString(),
    endpoints: [
      'POST /api/profiles/:id/like',
      'DELETE /api/profiles/:id/like', 
      'GET /api/profiles/:id/likes',
      'GET /api/profiles/test'
    ]
  });
});

module.exports = router;