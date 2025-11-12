class UserService {
  static String? _currentUserId;
  
  static String? get currentUserId => _currentUserId;
  
  static void setCurrentUserId(String? userId) {
    _currentUserId = userId?.trim();
    print('Current user ID set to: $_currentUserId');
  }
  
  static bool get isLoggedIn => _currentUserId?.isNotEmpty == true;
  
  // Méthode pour initialiser un utilisateur de démo
  static void initializeDemoUser() {
    if (_currentUserId == null || _currentUserId!.isEmpty) {
      _currentUserId = 'demo_user_${DateTime.now().millisecondsSinceEpoch}';
      print('Demo user initialized: $_currentUserId');
    }
  }
  
  // Méthode pour s'assurer qu'il y a toujours un userId
  static String get safeUserId {
    if (_currentUserId == null || _currentUserId!.isEmpty) {
      initializeDemoUser();
    }
    return _currentUserId ?? 'anonymous_user';
  }
  
  // Méthode pour réinitialiser l'utilisateur
  static void logout() {
    _currentUserId = null;
    print('User logged out');
  }
  
  // Méthode pour vérifier si un utilisateur spécifique est connecté
  static bool isCurrentUser(String? userId) {
    if (userId == null || userId.isEmpty) return false;
    return _currentUserId == userId;
  }
}