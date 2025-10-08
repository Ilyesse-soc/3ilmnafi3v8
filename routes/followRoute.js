// Utilitaire pour extraire le vrai username
function extractUsername(usernameField) {
  if (!usernameField) return usernameField;
  if (usernameField.startsWith('/') && usernameField.includes(';')) {
    const parts = usernameField.split('/')[1]?.split(';');
    return parts ? parts[0] : usernameField;
  }
  if (usernameField.includes(';')) {
    const parts = usernameField.split(';');
    return parts[0];
  }
  return usernameField;
}
// Ajout pour la gestion des likes
const mysql = require('mysql2/promise');
const dbConfig = {
  host: 'localhost',
  user: 'your_username',
  password: 'your_password',
  database: '3ilmnafi3_db'
};

const express = require('express');
const router = express.Router();
const https = require('https');
const fs = require('fs');
const path = require('path');

// 📁 Fichier pour sauvegarder les follows
const FOLLOWS_FILE = path.join(__dirname, '../data/follows.json');

// Créer le dossier data s'il n'existe pas
function ensureDataDir() {
  const dataDir = path.join(__dirname, '../data');
  if (!fs.existsSync(dataDir)) {
    fs.mkdirSync(dataDir, { recursive: true });
  }
}

// 🔧 FONCTIONS UTILITAIRES SIMPLES

// Lire les follows depuis le fichier
function loadFollows() {
  try {
    if (fs.existsSync(FOLLOWS_FILE)) {
      const data = fs.readFileSync(FOLLOWS_FILE, 'utf8');
      return JSON.parse(data);
    }
    return [];
  } catch (error) {
    console.error('❌ Erreur lecture follows:', error);
    return [];
  }
}

// Sauvegarder les follows dans le fichier
function saveFollows(followsData) {
  try {
    ensureDataDir();
    fs.writeFileSync(FOLLOWS_FILE, JSON.stringify(followsData, null, 2), 'utf8');
    return true;
  } catch (error) {
    console.error('❌ Erreur sauvegarde follows:', error);
    return false;
  }
}

// Ajouter un follow
function addFollow(fromUserId, toUserId) {
  const follows = loadFollows();
  
  // Vérifier si la relation existe déjà
  const exists = follows.find(f => 
    f.from_user_id === fromUserId && f.to_user_id === toUserId
  );
  
  if (exists) {
    return { success: true, message: 'Relation existante' };
  }
  
  // Ajouter la nouvelle relation
  follows.push({
    from_user_id: fromUserId,
    to_user_id: toUserId,
    created_at: new Date().toISOString()
  });
  
  const saved = saveFollows(follows);
  return { 
    success: saved, 
    message: saved ? 'Follow ajouté' : 'Erreur sauvegarde' 
  };
}

// Supprimer un follow
function removeFollow(fromUserId, toUserId) {
  const follows = loadFollows();
  const initialLength = follows.length;
  
  const updatedFollows = follows.filter(f => 
    !(f.from_user_id === fromUserId && f.to_user_id === toUserId)
  );
  
  const wasRemoved = updatedFollows.length < initialLength;
  
  if (wasRemoved) {
    const saved = saveFollows(updatedFollows);
    return { 
      success: saved, 
      message: saved ? 'Follow supprimé' : 'Erreur sauvegarde',
      removed: true
    };
  }
  
  return { success: true, message: 'Relation inexistante', removed: false };
}

// Extraire le nom d'utilisateur du champ username (tous formats)
function extractUsername(usernameField) {
  if (!usernameField) return usernameField;
  
  // Cas 1: Format "/username;password;level"
  if (usernameField.startsWith('/') && usernameField.includes(';')) {
    const parts = usernameField.split('/')[1]?.split(';');
    return parts ? parts[0] : usernameField;
  }
  
  // Cas 2: Format "username;password;level"
  if (usernameField.includes(';')) {
    const parts = usernameField.split(';');
    return parts[0];
  }
  
  // Cas 3: Username simple
  return usernameField;
}

// Trouver un utilisateur via l'API directement
async function findUserByUsername(targetUsername) {
  return new Promise((resolve) => {
    const options = {
      hostname: '3ilmnafi3.digilocx.fr',
      port: 443,
      path: '/api/users',
      method: 'GET',
      headers: {
        'User-Agent': 'internal-api-call'
      }
    };

    const req = https.request(options, (res) => {
      let data = '';
      res.on('data', chunk => data += chunk);
      res.on('end', () => {
        try {
          if (res.statusCode !== 200) {
            console.log('❌ Erreur API users:', res.statusCode);
            resolve(null);
            return;
          }

          const users = JSON.parse(data);
          const cleanTarget = targetUsername.trim().toLowerCase();
          
          // 🔍 RECHERCHE INTELLIGENTE - trouve même avec variations
          const foundUser = users.find(user => {
            const cleanUsername = extractUsername(user.username);
            const userLower = cleanUsername.toLowerCase();
            
            // Correspondance exacte prioritaire
            if (userLower === cleanTarget) return true;
            
            // Correspondance partielle si le nom recherché contient le username
            if (cleanTarget.includes(userLower) || userLower.includes(cleanTarget)) return true;
            
            // Recherche flexible pour les noms avec espaces/underscores
            const normalizeString = (str) => str.replace(/[_\s\.-]/g, '').toLowerCase();
            if (normalizeString(userLower) === normalizeString(cleanTarget)) return true;
            
            return false;
          });
          
          console.log(`🔍 [DEBUG] Recherche: "${targetUsername}" → ${foundUser ? 'TROUVÉ' : 'NON TROUVÉ'}`);
          if (!foundUser) {
            console.log(`📋 [DEBUG] Users disponibles:`, users.slice(0, 5).map(u => extractUsername(u.username)));
          }
          
          resolve(foundUser);
        } catch (e) {
          console.log('❌ Erreur parsing users:', e.message);
          resolve(null);
        }
      });
    });

    req.on('error', (e) => {
      console.log('❌ Erreur requête users:', e.message);
      resolve(null);
    });

    req.end();
  });
}

// Récupérer tous les utilisateurs pour les suggestions
async function getAllUsers() {
  return new Promise((resolve) => {
    const options = {
      hostname: '3ilmnafi3.digilocx.fr',
      port: 443,
      path: '/api/users',
      method: 'GET',
      headers: {
        'User-Agent': 'internal-api-call-suggestions'
      }
    };

    const req = https.request(options, (res) => {
      let data = '';
      res.on('data', chunk => data += chunk);
      res.on('end', () => {
        try {
          if (res.statusCode !== 200) {
            console.log('❌ Erreur API users suggestions:', res.statusCode);
            resolve(null);
            return;
          }
          
          const users = JSON.parse(data);
          resolve(users);
        } catch (e) {
          console.log('❌ Erreur parsing users suggestions:', e.message);
          resolve(null);
        }
      });
    });

    req.on('error', (e) => {
      console.log('❌ Erreur requête users suggestions:', e.message);
      resolve(null);
    });

    req.end();
  });
}

// ==========================================
// PUT /api/videos/:id - Met à jour le nombre de likes d'une vidéo
router.put('/api/videos/:id', async (req, res) => {
  let connection;
  try {
    const videoId = req.params.id;
    const { likesCount } = req.body;
    if (!videoId || typeof likesCount !== 'number') {
      return res.status(400).json({ success: false, message: 'Paramètres manquants ou invalides' });
    }
    connection = await mysql.createConnection(dbConfig);
    const [result] = await connection.execute(
      'UPDATE videos SET likesCount = ? WHERE id = ?',
      [likesCount, videoId]
    );
    await connection.end();
    if (result.affectedRows > 0) {
      return res.json({ success: true, message: 'Nombre de likes mis à jour', likesCount });
    } else {
      return res.status(404).json({ success: false, message: 'Vidéo non trouvée' });
    }
  } catch (error) {
    if (connection) await connection.end();
    console.error('❌ [LIKE] Erreur:', error);
    return res.status(500).json({ success: false, message: 'Erreur serveur', error: error.message });
  }
});
// 🚀 ROUTES API FOLLOW/UNFOLLOW SIMPLE
// ==========================================

// POST /api/follow (MySQL)
router.post('/follow', async (req, res) => {
  let connection;
  try {
    const { from, to_username } = req.body;
    if (!from || !to_username) {
      return res.status(400).json({ success: false, message: 'Paramètres manquants: from (ID utilisateur) et to_username requis' });
    }
    connection = await mysql.createConnection(dbConfig);
    // Extraction du vrai username pour la recherche
    const cleanTo = extractUsername(to_username);
    const [targetUsers] = await connection.execute('SELECT id FROM users WHERE username LIKE ? LIMIT 1', [`%${cleanTo}%`]);
    if (targetUsers.length === 0) {
      await connection.end();
      return res.status(404).json({ success: false, message: `Utilisateur '${cleanTo}' introuvable` });
    }
    const targetUserId = targetUsers[0].id;
    // Vérifier qu'il ne se suit pas lui-même
    if (from === targetUserId) {
      await connection.end();
      return res.status(400).json({ success: false, message: 'Vous ne pouvez pas vous suivre vous-même' });
    }
    // Insérer la relation de suivi (ignore si déjà existe)
    const [insertResult] = await connection.execute('INSERT IGNORE INTO follows (from_user_id, to_user_id) VALUES (?, ?)', [from, targetUserId]);
    await connection.end();
    if (insertResult.affectedRows > 0) {
      return res.status(201).json({ success: true, message: `Vous suivez maintenant ${cleanTo}`, data: { from_user_id: from, to_user_id: targetUserId, to_username: cleanTo } });
    } else {
      return res.json({ success: true, message: `Vous suivez déjà ${cleanTo}` });
    }
  } catch (error) {
    if (connection) await connection.end();
    console.error('❌ [FOLLOW] Erreur:', error);
    return res.status(500).json({ success: false, message: 'Erreur serveur lors du suivi', error: error.message });
  }
});

// POST /api/unfollow (MySQL)
router.post('/unfollow', async (req, res) => {
  let connection;
  try {
    const { from, to_username } = req.body;
    if (!from || !to_username) {
      return res.status(400).json({ success: false, message: 'Paramètres manquants: from (ID utilisateur) et to_username requis' });
    }
    connection = await mysql.createConnection(dbConfig);
    // Extraction du vrai username pour la recherche
    const cleanTo = extractUsername(to_username);
    const [targetUsers] = await connection.execute('SELECT id FROM users WHERE username LIKE ? LIMIT 1', [`%${cleanTo}%`]);
    if (targetUsers.length === 0) {
      await connection.end();
      return res.status(404).json({ success: false, message: `Utilisateur '${cleanTo}' introuvable` });
    }
    const targetUserId = targetUsers[0].id;
    // Supprimer la relation de suivi
    const [deleteResult] = await connection.execute('DELETE FROM follows WHERE from_user_id = ? AND to_user_id = ?', [from, targetUserId]);
    await connection.end();
    if (deleteResult.affectedRows > 0) {
      return res.json({ success: true, message: `Vous ne suivez plus ${cleanTo}`, data: { from_user_id: from, to_user_id: targetUserId, to_username: cleanTo, unfollowed: true } });
    } else {
      return res.json({ success: true, message: `Vous ne suiviez pas ${cleanTo}`, data: { from_user_id: from, to_username: cleanTo, unfollowed: false } });
    }
  } catch (error) {
    if (connection) await connection.end();
    console.error('❌ [UNFOLLOW] Erreur:', error);
    return res.status(500).json({ success: false, message: 'Erreur serveur lors du désabonnement', error: error.message });
  }
});

// GET /api/suggestions - Suggestions d'utilisateurs pour autocomplétion
router.get('/suggestions', async (req, res) => {
  try {
    const { q = '', limit = 10 } = req.query;
    
    console.log(`🔍 [SUGGESTIONS] Recherche: "${q}"`);
    
    if (q.length < 1) {
      return res.json({
        success: true,
        suggestions: [],
        message: 'Tapez au moins 1 caractère'
      });
    }
    
    // Récupérer tous les utilisateurs
    const users = await getAllUsers();
    
    if (!users) {
      return res.status(500).json({
        success: false,
        message: 'Erreur lors de la récupération des utilisateurs'
      });
    }
    
    const cleanQuery = q.trim().toLowerCase();
    
    // Filtrer et trier les suggestions
    const suggestions = users
      .map(user => {
        const username = extractUsername(user.username);
        return {
          id: user.id,
          username: username,
          original: user.username,
          email: user.email
        };
      })
      .filter(user => {
        const userLower = user.username.toLowerCase();
        return userLower.includes(cleanQuery) || 
               userLower.startsWith(cleanQuery) ||
               user.username.replace(/[_\s\.-]/g, '').toLowerCase().includes(cleanQuery.replace(/[_\s\.-]/g, ''));
      })
      .sort((a, b) => {
        const aUser = a.username.toLowerCase();
        const bUser = b.username.toLowerCase();
        
        // Priorité 1: Commence par la requête
        const aStarts = aUser.startsWith(cleanQuery);
        const bStarts = bUser.startsWith(cleanQuery);
        if (aStarts && !bStarts) return -1;
        if (!aStarts && bStarts) return 1;
        
        // Priorité 2: Plus court = plus pertinent
        return aUser.length - bUser.length;
      })
      .slice(0, parseInt(limit));
    
    console.log(`✅ [SUGGESTIONS] ${suggestions.length} résultats pour "${q}"`);
    
    res.json({
      success: true,
      query: q,
      suggestions: suggestions,
      total: suggestions.length
    });
    
  } catch (error) {
    console.error('❌ [SUGGESTIONS] Erreur:', error);
    res.status(500).json({
      success: false,
      message: 'Erreur serveur'
    });
  }
});

// GET /api/test - Route de test simple
router.get('/test', (req, res) => {
  res.json({
    success: true,
    message: 'API Follow/Unfollow avec SUGGESTIONS fonctionnelle SANS dataManager',
    timestamp: new Date().toISOString(),
    routes: [
      'POST /api/follow',
      'POST /api/unfollow',
      'GET  /api/suggestions?q=nom&limit=10'
    ]
  });
});

module.exports = router;