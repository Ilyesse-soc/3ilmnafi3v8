// lib/screens/friends_page.dart

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../services/friends_service.dart';
import '../widgets/robust_network_image.dart';

class FriendsPage extends StatefulWidget {
  @override
  _FriendsPageState createState() => _FriendsPageState();
}

class _FriendsPageState extends State<FriendsPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Map<String, dynamic>> _friends = [];
  List<Map<String, dynamic>> _pendingRequests = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    try {
      final friends = await FriendsService.getFriendsList();
      final pending = await FriendsService.getPendingFriendRequests();
      
      setState(() {
        _friends = friends;
        _pendingRequests = pending;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Erreur chargement données amis: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _sendFriendRequest() async {
    final username = _searchController.text.trim();
    if (username.isEmpty) {
      _showMessage('Veuillez entrer un nom d\'utilisateur');
      return;
    }

    setState(() => _isLoading = true);
    final success = await FriendsService.sendFriendRequest(username);
    setState(() => _isLoading = false);

    if (success) {
      _searchController.clear();
      _showMessage('Demande d\'ami envoyée à $username !');
    } else {
      _showMessage('Erreur lors de l\'envoi de la demande');
    }
  }

  Future<void> _acceptFriendRequest(Map<String, dynamic> request) async {
    setState(() => _isLoading = true);
    final success = await FriendsService.acceptFriendRequest(
      request['senderID'], 
      request['senderUsername']
    );
    
    if (success) {
      _showMessage('Demande d\'ami acceptée !');
      _loadData(); // Recharger les données
    } else {
      setState(() => _isLoading = false);
      _showMessage('Erreur lors de l\'acceptation');
    }
  }

  Future<void> _rejectFriendRequest(Map<String, dynamic> request) async {
    setState(() => _isLoading = true);
    final success = await FriendsService.rejectFriendRequest(request['senderID']);
    
    if (success) {
      _showMessage('Demande d\'ami refusée');
      _loadData(); // Recharger les données
    } else {
      setState(() => _isLoading = false);
      _showMessage('Erreur lors du refus');
    }
  }

  Future<void> _removeFriend(Map<String, dynamic> friend) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Supprimer ami'),
        content: Text('Voulez-vous vraiment supprimer ${friend['username']} de vos amis ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => _isLoading = true);
      final success = await FriendsService.removeFriend(friend['id']);
      
      if (success) {
        _showMessage('Ami supprimé');
        _loadData();
      } else {
        setState(() => _isLoading = false);
        _showMessage('Erreur lors de la suppression');
      }
    }
  }

  // Fonction pour se désabonner d'un utilisateur (issue de profile_screen.dart)
  Future<Map<String, dynamic>> unfollowUserApi(String targetUsername) async {
    final prefs = await SharedPreferences.getInstance();
    final userID = prefs.getString("loggedID");
    if (userID == null || userID.isEmpty) {
      return {'success': false, 'message': 'Veuillez vous connecter.'};
    }
    
    // Nettoyer le nom d'utilisateur pour éviter d'envoyer le mot de passe
    final cleanUserID = userID.split(';')[0].replaceAll(RegExp(r'/'), '');
    
    final url = Uri.parse('https://3ilmnafi3.digilocx.fr/api/unfollow');
    try {
      final res = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'from': cleanUserID, 'to_username': targetUsername}),
      );
      final body = res.body.isNotEmpty ? res.body : '${res.statusCode}';
      if (res.statusCode == 200 || res.statusCode == 201) {
        return {'success': true, 'message': body};
      }
      return {'success': false, 'message': body};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<void> _unfollowFriend(Map<String, dynamic> friend) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Se désabonner'),
        content: Text('Voulez-vous vous désabonner de ${friend['username']} ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Se désabonner', style: TextStyle(color: Colors.orange)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => _isLoading = true);
      final result = await unfollowUserApi(friend['username']);
      
      setState(() => _isLoading = false);
      
      if (result['success'] == true) {
        _showMessage('Vous êtes désabonné de ${friend['username']}');
        _loadData(); // Recharger les données
      } else {
        _showMessage('Erreur: ${result['message']}');
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text('Amis', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.orange,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Colors.orange,
          tabs: [
            Tab(
              icon: Icon(Icons.people),
              text: 'Mes amis (${_friends.length})',
            ),
            Tab(
              icon: Icon(Icons.notifications),
              text: 'Demandes (${_pendingRequests.length})',
            ),
            Tab(
              icon: Icon(Icons.person_add),
              text: 'Ajouter',
            ),
          ],
        ),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: Colors.orange))
          : TabBarView(
              controller: _tabController,
              children: [
                _buildFriendsTab(),
                _buildPendingRequestsTab(),
                _buildAddFriendTab(),
              ],
            ),
    );
  }

  Widget _buildFriendsTab() {
    if (_friends.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Aucun ami pour le moment',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
            SizedBox(height: 8),
            Text(
              'Ajoutez des amis pour voir leurs nouvelles vidéos !',
              style: TextStyle(color: Colors.grey[500]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: _friends.length,
      itemBuilder: (context, index) {
        final friend = _friends[index];
        return _buildFriendCard(friend);
      },
    );
  }

  Widget _buildFriendCard(Map<String, dynamic> friend) {
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: EdgeInsets.all(16),
        leading: ClipOval(
          child: RobustNetworkImage(
            imageUrl: friend['image'] ?? '',
            width: 50,
            height: 50,
            fit: BoxFit.cover,
          ),
        ),
        title: Text(
          friend['username'] ?? 'Utilisateur',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          'Ami depuis ${friend['friendsSince'] ?? 'récemment'}',
          style: TextStyle(color: Colors.grey[600]),
        ),
        trailing: PopupMenuButton(
          icon: Icon(Icons.more_vert),
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'unfollow',
              child: Row(
                children: [
                  Icon(Icons.person_off, color: Colors.orange),
                  SizedBox(width: 8),
                  Text('Se désabonner'),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'remove',
              child: Row(
                children: [
                  Icon(Icons.person_remove, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Supprimer'),
                ],
              ),
            ),
          ],
          onSelected: (value) {
            if (value == 'unfollow') {
              _unfollowFriend(friend);
            } else if (value == 'remove') {
              _removeFriend(friend);
            }
          },
        ),
        onTap: () {
          // Naviguer vers le profil de l'ami
          // Navigator.push(context, MaterialPageRoute(builder: (_) => UserProfilePage(userId: friend['id'])));
        },
      ),
    );
  }

  Widget _buildPendingRequestsTab() {
    if (_pendingRequests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.notifications_none, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Aucune demande en attente',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: _pendingRequests.length,
      itemBuilder: (context, index) {
        final request = _pendingRequests[index];
        return _buildRequestCard(request);
      },
    );
  }

  Widget _buildRequestCard(Map<String, dynamic> request) {
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                ClipOval(
                  child: RobustNetworkImage(
                    imageUrl: request['senderImage'] ?? '',
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request['senderUsername'] ?? 'Utilisateur',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Demande d\'ami reçue',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                      Text(
                        'il y a ${request['timeAgo'] ?? 'récemment'}',
                        style: TextStyle(color: Colors.grey[500], fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _acceptFriendRequest(request),
                    icon: Icon(Icons.check),
                    label: Text('Accepter'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _rejectFriendRequest(request),
                    icon: Icon(Icons.close),
                    label: Text('Refuser'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: BorderSide(color: Colors.red),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddFriendTab() {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Ajouter un ami',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 16),
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      labelText: 'Nom d\'utilisateur',
                      hintText: 'Entrez le nom d\'utilisateur',
                      prefixIcon: Icon(Icons.person_search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Colors.orange),
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _sendFriendRequest,
                    icon: Icon(Icons.person_add),
                    label: Text('Envoyer demande d\'ami'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 24),
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue[200]!),
            ),
            child: Column(
              children: [
                Icon(Icons.info_outline, color: Colors.blue[600], size: 32),
                SizedBox(height: 8),
                Text(
                  'Comment ça marche ?',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[800],
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  '• Ajoutez des amis en recherchant leur nom d\'utilisateur\n'
                  '• Recevez des notifications quand ils publient de nouvelles vidéos\n'
                  '• Gérez vos demandes d\'amis reçues',
                  style: TextStyle(color: Colors.blue[700]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}