import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../constants.dart';

// Modèle pour une notification
class NotificationModel {
  final String id;
  final String userId;
  final String type;
  final String title;
  final String message;
  final bool isRead;
  final String createdAt;
  final String? fromUsername;

  NotificationModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.message,
    required this.isRead,
    required this.createdAt,
    this.fromUsername,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      type: json['type'] ?? '',
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      isRead: json['is_read'] ?? false,
      createdAt: json['created_at'] ?? '',
      fromUsername: json['from_username'],
    );
  }
}

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({Key? key}) : super(key: key);

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  List<NotificationModel> notifications = [];
  bool isLoading = true;
  String? userId;

  @override
  void initState() {
    super.initState();
    _initializeAndLoadNotifications();
  }

  Future<void> _initializeAndLoadNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    userId = prefs.getString("loggedID");
    
    if (userId != null) {
      await _loadNotifications();
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _loadNotifications() async {
    if (userId == null) return;
    
    try {
      final response = await http.get(
        Uri.parse('https://3ilmnafi3.digilocx.fr/api/notifications/$userId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          final List notificationsList = data['data'] ?? [];
          setState(() {
            notifications = notificationsList
                .map((json) => NotificationModel.fromJson(json))
                .toList();
            isLoading = false;
          });
        }
      } else {
        print('❌ Erreur chargement notifications: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Exception notifications: $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _markAsRead(String notificationId) async {
    if (userId == null) return;
    
    try {
      final response = await http.put(
        Uri.parse('https://3ilmnafi3.digilocx.fr/api/notifications/$notificationId/read'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'userId': userId}),
      );

      if (response.statusCode == 200) {
        // Recharger les notifications
        await _loadNotifications();
      }
    } catch (e) {
      print('❌ Erreur marquage lu: $e');
    }
  }

  Future<void> _deleteNotification(String notificationId) async {
    if (userId == null) return;
    
    try {
      final response = await http.delete(
        Uri.parse('https://3ilmnafi3.digilocx.fr/api/notifications/$notificationId'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'userId': userId}),
      );

      if (response.statusCode == 200) {
        // Recharger les notifications
        await _loadNotifications();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Notification supprimée'))
        );
      }
    } catch (e) {
      print('❌ Erreur suppression: $e');
    }
  }

  Future<void> _markAllAsRead() async {
    if (userId == null) return;
    
    try {
      final response = await http.post(
        Uri.parse('https://3ilmnafi3.digilocx.fr/api/notifications/mark-all-read'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'userId': userId}),
      );

      if (response.statusCode == 200) {
        // Recharger les notifications
        await _loadNotifications();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Toutes les notifications marquées comme lues'))
        );
      }
    } catch (e) {
      print('❌ Erreur marquage toutes: $e');
    }
  }

  Icon _getNotificationIcon(String type) {
    switch (type) {
      case 'follow':
        return const Icon(Icons.person_add, color: Colors.blue);
      case 'like':
        return const Icon(Icons.favorite, color: Colors.red);
      case 'comment':
        return const Icon(Icons.comment, color: Colors.green);
      default:
        return const Icon(Icons.notifications, color: Colors.grey);
    }
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      final diff = now.difference(date);
      
      if (diff.inDays > 0) {
        return '${diff.inDays} jour${diff.inDays > 1 ? 's' : ''}';
      } else if (diff.inHours > 0) {
        return '${diff.inHours} heure${diff.inHours > 1 ? 's' : ''}';
      } else if (diff.inMinutes > 0) {
        return '${diff.inMinutes} minute${diff.inMinutes > 1 ? 's' : ''}';
      } else {
        return 'À l\'instant';
      }
    } catch (e) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications', style: TextStyle(color: Colors.white)),
        backgroundColor: green,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: notifications.any((n) => !n.isRead) ? [
          IconButton(
            icon: const Icon(Icons.mark_email_read),
            onPressed: _markAllAsRead,
            tooltip: 'Tout marquer comme lu',
          ),
        ] : null,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              green.withOpacity(0.1),
              Colors.white,
            ],
          ),
        ),
        child: isLoading
            ? Center(child: CircularProgressIndicator(color: green))
            : userId == null
                ? const Center(
                    child: Text(
                      'Veuillez vous connecter pour voir vos notifications',
                      style: TextStyle(fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                  )
                : notifications.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.notifications_off, size: 64, color: Colors.grey),
                            SizedBox(height: 16),
                            Text(
                              'Aucune notification',
                              style: TextStyle(fontSize: 18, color: Colors.grey),
                            ),
                            Text(
                              'Vos notifications apparaîtront ici',
                              style: TextStyle(fontSize: 14, color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        color: green,
                        onRefresh: _loadNotifications,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: notifications.length,
                          itemBuilder: (context, index) {
                            final notification = notifications[index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: notification.isRead 
                                    ? Colors.white 
                                    : green.withOpacity(0.05),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: notification.isRead 
                                      ? Colors.grey.shade300 
                                      : green.withOpacity(0.3),
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.all(16),
                                leading: Stack(
                                  children: [
                                    _getNotificationIcon(notification.type),
                                    if (!notification.isRead)
                                      Positioned(
                                        right: -2,
                                        top: -2,
                                        child: Container(
                                          width: 12,
                                          height: 12,
                                          decoration: BoxDecoration(
                                            color: Colors.red,
                                            shape: BoxShape.circle,
                                            border: Border.all(color: Colors.white, width: 1),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                title: Text(
                                  notification.title,
                                  style: TextStyle(
                                    fontWeight: notification.isRead ? FontWeight.normal : FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text(
                                      notification.message,
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                    if (notification.fromUsername != null) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        'De: ${notification.fromUsername}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 4),
                                    Text(
                                      _formatDate(notification.createdAt),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[500],
                                      ),
                                    ),
                                  ],
                                ),
                                trailing: PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'read' && !notification.isRead) {
                                      _markAsRead(notification.id);
                                    } else if (value == 'delete') {
                                      _deleteNotification(notification.id);
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    if (!notification.isRead)
                                      const PopupMenuItem(
                                        value: 'read',
                                        child: Row(
                                          children: [
                                            Icon(Icons.mark_email_read, size: 16),
                                            SizedBox(width: 8),
                                            Text('Marquer comme lu'),
                                          ],
                                        ),
                                      ),
                                    const PopupMenuItem(
                                      value: 'delete',
                                      child: Row(
                                        children: [
                                          Icon(Icons.delete, size: 16, color: Colors.red),
                                          SizedBox(width: 8),
                                          Text('Supprimer', style: TextStyle(color: Colors.red)),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                onTap: () {
                                  if (!notification.isRead) {
                                    _markAsRead(notification.id);
                                  }
                                },
                              ),
                            );
                          },
                        ),
                      ),
      ),
    );
  }
}