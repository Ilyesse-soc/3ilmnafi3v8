// lib/services/friends_service.dart

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'notification_service.dart';

class FriendsService {
  static const String baseUrl = 'https://3ilmnafi3.digilocx.fr/api';

  /// Envoyer une demande d'ami
  static Future<bool> sendFriendRequest(String targetUsername) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userID = prefs.getString('userID');
      final userName = prefs.getString('userName');
      
      if (userID == null || userName == null) {
        debugPrint('❌ Utilisateur non connecté');
        return false;
      }

      final response = await http.post(
        Uri.parse('$baseUrl/friends/send-request'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'senderID': userID,
          'senderUsername': userName,
          'targetUsername': targetUsername,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          // Notification pour l'envoyeur
          await NotificationService.showFriendRequestNotification(targetUsername);
          debugPrint('✅ Demande d\'ami envoyée à $targetUsername');
          return true;
        }
      }
      
      debugPrint('❌ Erreur envoi demande d\'ami: ${response.body}');
      return false;
    } catch (e) {
      debugPrint('❌ Erreur sendFriendRequest: $e');
      return false;
    }
  }

  /// Accepter une demande d'ami
  static Future<bool> acceptFriendRequest(String senderID, String senderUsername) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userID = prefs.getString('userID');
      final userName = prefs.getString('userName');
      
      if (userID == null || userName == null) {
        debugPrint('❌ Utilisateur non connecté');
        return false;
      }

      final response = await http.post(
        Uri.parse('$baseUrl/friends/accept-request'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'accepterID': userID,
          'accepterUsername': userName,
          'senderID': senderID,
          'senderUsername': senderUsername,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          debugPrint('✅ Demande d\'ami acceptée de $senderUsername');
          return true;
        }
      }
      
      debugPrint('❌ Erreur acceptation demande d\'ami: ${response.body}');
      return false;
    } catch (e) {
      debugPrint('❌ Erreur acceptFriendRequest: $e');
      return false;
    }
  }

  /// Refuser une demande d'ami
  static Future<bool> rejectFriendRequest(String senderID) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userID = prefs.getString('userID');
      
      if (userID == null) {
        debugPrint('❌ Utilisateur non connecté');
        return false;
      }

      final response = await http.post(
        Uri.parse('$baseUrl/friends/reject-request'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'rejecterID': userID,
          'senderID': senderID,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          debugPrint('✅ Demande d\'ami refusée');
          return true;
        }
      }
      
      debugPrint('❌ Erreur refus demande d\'ami: ${response.body}');
      return false;
    } catch (e) {
      debugPrint('❌ Erreur rejectFriendRequest: $e');
      return false;
    }
  }

  /// Récupérer la liste des demandes d'amis en attente
  static Future<List<Map<String, dynamic>>> getPendingFriendRequests() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userID = prefs.getString('userID');
      
      if (userID == null) {
        debugPrint('❌ Utilisateur non connecté');
        return [];
      }

      final response = await http.get(
        Uri.parse('$baseUrl/friends/pending-requests/$userID'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return List<Map<String, dynamic>>.from(data['requests'] ?? []);
        }
      }
      
      debugPrint('❌ Erreur récupération demandes: ${response.body}');
      return [];
    } catch (e) {
      debugPrint('❌ Erreur getPendingFriendRequests: $e');
      return [];
    }
  }

  /// Récupérer la liste des amis
  static Future<List<Map<String, dynamic>>> getFriendsList() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userID = prefs.getString('userID');
      
      if (userID == null) {
        debugPrint('❌ Utilisateur non connecté');
        return [];
      }

      final response = await http.get(
        Uri.parse('$baseUrl/friends/list/$userID'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return List<Map<String, dynamic>>.from(data['friends'] ?? []);
        }
      }
      
      debugPrint('❌ Erreur récupération liste amis: ${response.body}');
      return [];
    } catch (e) {
      debugPrint('❌ Erreur getFriendsList: $e');
      return [];
    }
  }

  /// Vérifier si deux utilisateurs sont amis
  static Future<bool> areUsersFriends(String userID1, String userID2) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/friends/are-friends/$userID1/$userID2'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['areFriends'] == true;
      }
      
      return false;
    } catch (e) {
      debugPrint('❌ Erreur areUsersFriends: $e');
      return false;
    }
  }

  /// Supprimer un ami
  static Future<bool> removeFriend(String friendID) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userID = prefs.getString('userID');
      
      if (userID == null) {
        debugPrint('❌ Utilisateur non connecté');
        return false;
      }

      final response = await http.delete(
        Uri.parse('$baseUrl/friends/remove'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'userID': userID,
          'friendID': friendID,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          debugPrint('✅ Ami supprimé');
          return true;
        }
      }
      
      debugPrint('❌ Erreur suppression ami: ${response.body}');
      return false;
    } catch (e) {
      debugPrint('❌ Erreur removeFriend: $e');
      return false;
    }
  }

  /// Notifier les amis quand l'utilisateur publie une nouvelle vidéo
  static Future<void> notifyFriendsOfNewVideo(String videoTitle) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userID = prefs.getString('userID');
      final userName = prefs.getString('userName');
      
      if (userID == null || userName == null) {
        debugPrint('❌ Utilisateur non connecté');
        return;
      }

      final friends = await getFriendsList();
      for (final friend in friends) {
        // Envoyer notification push pour chaque ami
        // Note: Dans une vraie app, ceci serait géré côté serveur
        debugPrint('📱 Notification envoyée à l\'ami ${friend['username']} pour la vidéo: $videoTitle');
      }
      
      // Simulation d'une notification locale pour tester
      if (friends.isNotEmpty) {
        await NotificationService.showFriendNewVideoNotification(
          userName,
          videoTitle,
        );
      }

      // Enregistrer la notification sur le serveur pour historique
      final response = await http.post(
        Uri.parse('$baseUrl/friends/notify-video'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'publisherID': userID,
          'publisherUsername': userName,
          'videoTitle': videoTitle,
          'timestamp': DateTime.now().toIso8601String(),
        }),
      );

      if (response.statusCode == 200) {
        debugPrint('✅ Amis notifiés de la nouvelle vidéo');
      } else {
        debugPrint('❌ Erreur notification amis: ${response.body}');
      }
    } catch (e) {
      debugPrint('❌ Erreur notifyFriendsOfNewVideo: $e');
    }
  }
}