import 'package:flutter/material.dart';
import '../services/like_service.dart';
import '../services/user_service.dart';

class LikeButton extends StatefulWidget {
  final String? videoId;
  final String? userId;
  final int initialLikes;
  final bool initialIsLiked;
  final VoidCallback? onLikeChanged;

  const LikeButton({
    Key? key,
    this.videoId,
    this.userId,
    this.initialLikes = 0,
    this.initialIsLiked = false,
    this.onLikeChanged,
  }) : super(key: key);

  @override
  State<LikeButton> createState() => _LikeButtonState();
}

class _LikeButtonState extends State<LikeButton> {
  late int _likesCount;
  late bool _isLiked;
  bool _isLoading = false;

  // Utilisez toujours un userId sûr
  String get safeVideoId => widget.videoId?.trim() ?? '';
  String get safeUserId => widget.userId?.trim().isNotEmpty == true 
      ? widget.userId!.trim() 
      : UserService.safeUserId;
  
  bool get canInteract => safeVideoId.isNotEmpty && safeUserId.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _likesCount = widget.initialLikes;
    _isLiked = widget.initialIsLiked;
    
    // Assurer qu'il y a un utilisateur
    UserService.initializeDemoUser();
    
    print('LikeButton init - videoId: $safeVideoId, userId: $safeUserId, likes: $_likesCount, isLiked: $_isLiked');
  }

  @override
  void didUpdateWidget(LikeButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialLikes != oldWidget.initialLikes) {
      _likesCount = widget.initialLikes;
    }
    if (widget.initialIsLiked != oldWidget.initialIsLiked) {
      _isLiked = widget.initialIsLiked;
    }
  }

  Future<void> _handleLike() async {
    if (!canInteract) {
      _showError('Impossible d\'interagir avec cette vidéo');
      return;
    }

    if (_isLoading) return;

    setState(() => _isLoading = true);

    try {
      print('Tentative de like/unlike - videoId: $safeVideoId, userId: $safeUserId, isLiked: $_isLiked');

      final Map<String, dynamic> result = _isLiked
          ? await LikeService.unlikeVideo(safeVideoId, safeUserId)
          : await LikeService.likeVideo(safeVideoId, safeUserId);

      if (mounted) {
        setState(() {
          _likesCount = (result['likes'] as num?)?.toInt() ?? _likesCount;
          _isLiked = !_isLiked;
        });

        widget.onLikeChanged?.call();

        _showSuccess(result['message']?.toString() ?? 
                    (_isLiked ? 'Like ajouté' : 'Like retiré'));
      }
    } catch (e) {
      if (mounted) {
        _showError('Erreur: ${e.toString().replaceAll('Exception: ', '')}');
      }
      print('Erreur lors du like: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showSuccess(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: canInteract && !_isLoading ? _handleLike : null,
          icon: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.blue,
                  ),
                )
              : Icon(
                  _isLiked ? Icons.thumb_up : Icons.thumb_up_outlined,
                  color: canInteract
                      ? (_isLiked ? Colors.red : Colors.white)
                      : Colors.grey[400],
                  size: 24,
                ),
          tooltip: canInteract
              ? (_isLiked ? 'Retirer le like' : 'Aimer cette vidéo')
              : 'Impossible d\'interagir',
        ),
        Text(
          _likesCount.toString(),
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}