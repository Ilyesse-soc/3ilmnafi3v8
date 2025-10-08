// 👥 API UNFOLLOW - Ne plus suivre un utilisateur
// Fichier: unfollow.js

const express = require('express');
const mysql = require('mysql2/promise'); // ou ton driver de BD préféré

// Configuration de la base de données
const dbConfig = {
  host: 'localhost',
  user: 'your_username',
  password: 'your_password',
  database: '3ilmnafi3_db'
};

/**
 * 📋 TABLE NÉCESSAIRE DANS LA BASE DE DONNÉES :
 * 
 * CREATE TABLE IF NOT EXISTS follows (
 *   id INT AUTO_INCREMENT PRIMARY KEY,
 *   from_user_id VARCHAR(36) NOT NULL,
 *   to_user_id VARCHAR(36) NOT NULL,
 *   created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 *   UNIQUE KEY unique_follow (from_user_id, to_user_id),
 *   INDEX idx_from_user (from_user_id),
 *   INDEX idx_to_user (to_user_id)
 * );
 */

// POST /api/unfollow - Ne plus suivre un utilisateur
async function unfollowUser(req, res) {
  let connection;
  
  try {
    const { from, to_username } = req.body;
    
    // 🔍 VALIDATION DES PARAMÈTRES
    if (!from || !to_username) {
      return res.status(400).json({
        success: false,
        message: 'Paramètres manquants: from (ID utilisateur) et to_username requis'
      });
    }

    // 📱 LOG POUR DEBUG
    console.log(`👥 [UNFOLLOW] Utilisateur ${from} veut ne plus suivre ${to_username}`);

    // 🔌 CONNEXION À LA BASE DE DONNÉES
    connection = await mysql.createConnection(dbConfig);

    // 🔍 VÉRIFIER QUE L'UTILISATEUR CIBLE EXISTE
    const [targetUsers] = await connection.execute(
      'SELECT id FROM users WHERE username LIKE ? LIMIT 1',
      [`%${to_username}%`]
    );

    if (targetUsers.length === 0) {
      await connection.end();
      return res.status(404).json({
        success: false,
        message: `Utilisateur '${to_username}' introuvable`
      });
    }

    const targetUserId = targetUsers[0].id;

    // 🗑️ SUPPRIMER LA RELATION DE SUIVI
    const [deleteResult] = await connection.execute(
      'DELETE FROM follows WHERE from_user_id = ? AND to_user_id = ?',
      [from, targetUserId]
    );

    await connection.end();

    // ✅ VÉRIFIER SI LA SUPPRESSION A EU LIEU
    if (deleteResult.affectedRows > 0) {
      console.log(`✅ [UNFOLLOW] ${from} ne suit plus ${to_username} (ID: ${targetUserId})`);
      
      res.json({
        success: true,
        message: `Vous ne suivez plus ${to_username}`,
        data: {
          from_user_id: from,
          to_user_id: targetUserId,
          to_username: to_username,
          unfollowed: true
        }
      });
    } else {
      console.log(`⚠️  [UNFOLLOW] ${from} ne suivait pas ${to_username}`);
      
      res.json({
        success: true,
        message: `Vous ne suiviez pas ${to_username}`,
        data: {
          from_user_id: from,
          to_username: to_username,
          unfollowed: false
        }
      });
    }

  } catch (error) {
    console.error('❌ [UNFOLLOW] Erreur:', error);
    
    if (connection) {
      await connection.end();
    }
    
    res.status(500).json({
      success: false,
      message: 'Erreur serveur lors du désabonnement',
      error: process.env.NODE_ENV === 'development' ? error.message : undefined
    });
  }
}

// 🔍 FONCTION BONUS: Vérifier si un utilisateur en suit un autre
async function checkIfFollowing(req, res) {
  let connection;
  
  try {
    const { fromUserId, toUserId } = req.params;
    
    if (!fromUserId || !toUserId) {
      return res.status(400).json({
        success: false,
        message: 'IDs utilisateurs requis'
      });
    }

    connection = await mysql.createConnection(dbConfig);

    // 🔍 VÉRIFIER LA RELATION DE SUIVI
    const [followCheck] = await connection.execute(
      'SELECT id, created_at FROM follows WHERE from_user_id = ? AND to_user_id = ?',
      [fromUserId, toUserId]
    );

    await connection.end();

    const isFollowing = followCheck.length > 0;

    res.json({
      success: true,
      isFollowing: isFollowing,
      data: isFollowing ? {
        follow_id: followCheck[0].id,
        following_since: followCheck[0].created_at
      } : null
    });

  } catch (error) {
    console.error('❌ [CHECK_FOLLOWING] Erreur:', error);
    
    if (connection) {
      await connection.end();
    }
    
    res.status(500).json({
      success: false,
      message: 'Erreur serveur'
    });
  }
}

// 📊 FONCTION BONUS: Statistiques de suivi pour un utilisateur
async function getFollowStats(req, res) {
  let connection;
  
  try {
    const { userId } = req.params;
    
    if (!userId) {
      return res.status(400).json({
        success: false,
        message: 'ID utilisateur requis'
      });
    }

    connection = await mysql.createConnection(dbConfig);

    // 📊 COMPTER LES FOLLOWERS ET FOLLOWING
    const [stats] = await connection.execute(`
      SELECT 
        (SELECT COUNT(*) FROM follows WHERE to_user_id = ?) as followers_count,
        (SELECT COUNT(*) FROM follows WHERE from_user_id = ?) as following_count
    `, [userId, userId]);

    await connection.end();

    res.json({
      success: true,
      data: {
        user_id: userId,
        followers: stats[0].followers_count || 0,
        following: stats[0].following_count || 0
      }
    });

  } catch (error) {
    console.error('❌ [FOLLOW_STATS] Erreur:', error);
    
    if (connection) {
      await connection.end();
    }
    
    res.status(500).json({
      success: false,
      message: 'Erreur serveur'
    });
  }
}

module.exports = {
  unfollowUser,
  checkIfFollowing,
  getFollowStats
};

// 🚀 UTILISATION DANS EXPRESS:
/*
const { unfollowUser, checkIfFollowing, getFollowStats } = require('./unfollow');

app.post('/api/unfollow', unfollowUser);
app.get('/api/follow/check/:fromUserId/:toUserId', checkIfFollowing);
app.get('/api/users/:userId/follow-stats', getFollowStats);
*/