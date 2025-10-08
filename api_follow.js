// 👥 API FOLLOW - Suivre un utilisateur
// Fichier: follow.js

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

// POST /api/follow - Suivre un utilisateur
async function followUser(req, res) {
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
    console.log(`👥 [FOLLOW] Utilisateur ${from} veut suivre ${to_username}`);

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

    // 🚫 VÉRIFIER QU'IL NE SE SUIT PAS LUI-MÊME
    if (from === targetUserId) {
      await connection.end();
      return res.status(400).json({
        success: false,
        message: 'Vous ne pouvez pas vous suivre vous-même'
      });
    }

    // 📝 INSÉRER LA RELATION DE SUIVI (IGNORE SI DÉJÀ EXISTE)
    const [insertResult] = await connection.execute(
      `INSERT IGNORE INTO follows (from_user_id, to_user_id) VALUES (?, ?)`,
      [from, targetUserId]
    );

    await connection.end();

    // ✅ VÉRIFIER SI L'INSERTION A EU LIEU
    if (insertResult.affectedRows > 0) {
      console.log(`✅ [FOLLOW] ${from} suit maintenant ${to_username} (ID: ${targetUserId})`);
      
      res.status(201).json({
        success: true,
        message: `Vous suivez maintenant ${to_username}`,
        data: {
          from_user_id: from,
          to_user_id: targetUserId,
          to_username: to_username
        }
      });
    } else {
      console.log(`⚠️  [FOLLOW] ${from} suit déjà ${to_username}`);
      
      res.json({
        success: true,
        message: `Vous suivez déjà ${to_username}`
      });
    }

  } catch (error) {
    console.error('❌ [FOLLOW] Erreur:', error);
    
    if (connection) {
      await connection.end();
    }
    
    res.status(500).json({
      success: false,
      message: 'Erreur serveur lors du suivi',
      error: process.env.NODE_ENV === 'development' ? error.message : undefined
    });
  }
}

// 📊 FONCTION BONUS: Récupérer la liste des utilisateurs suivis
async function getFollowing(req, res) {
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

    // 📋 RÉCUPÉRER LA LISTE DES UTILISATEURS SUIVIS
    const [following] = await connection.execute(`
      SELECT u.id, u.username, f.created_at as followed_since
      FROM follows f
      JOIN users u ON f.to_user_id = u.id
      WHERE f.from_user_id = ?
      ORDER BY f.created_at DESC
    `, [userId]);

    await connection.end();

    res.json({
      success: true,
      data: following,
      count: following.length
    });

  } catch (error) {
    console.error('❌ [GET_FOLLOWING] Erreur:', error);
    
    if (connection) {
      await connection.end();
    }
    
    res.status(500).json({
      success: false,
      message: 'Erreur serveur'
    });
  }
}

// 📊 FONCTION BONUS: Récupérer la liste des followers
async function getFollowers(req, res) {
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

    // 📋 RÉCUPÉRER LA LISTE DES FOLLOWERS
    const [followers] = await connection.execute(`
      SELECT u.id, u.username, f.created_at as following_since
      FROM follows f
      JOIN users u ON f.from_user_id = u.id
      WHERE f.to_user_id = ?
      ORDER BY f.created_at DESC
    `, [userId]);

    await connection.end();

    res.json({
      success: true,
      data: followers,
      count: followers.length
    });

  } catch (error) {
    console.error('❌ [GET_FOLLOWERS] Erreur:', error);
    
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
  followUser,
  getFollowing,
  getFollowers
};

