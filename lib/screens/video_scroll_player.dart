import 'dart:async';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../models/video.dart';
import '../widgets/robust_network_image.dart';

class VideoScrollPlayer extends StatefulWidget {
  final List<Video> videos;
  final int initialIndex;

  const VideoScrollPlayer({
    Key? key,
    required this.videos,
    this.initialIndex = 0,
  }) : super(key: key);

  @override
  _VideoScrollPlayerState createState() => _VideoScrollPlayerState();
}

class _VideoScrollPlayerState extends State<VideoScrollPlayer> {
  late PageController _pageController;
  late int _currentIndex;
  final Map<int, VideoPlayerController> _controllers = {};
  Timer? _progressTimer;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: _currentIndex);
    _initializeCurrentVideo();
    _startProgressTimer();
  }

  @override
  void dispose() {
    _progressTimer?.cancel();
    _pageController.dispose();
    _controllers.forEach((key, controller) {
      controller.pause();
      controller.dispose();
    });
    super.dispose();
  }

  void _initializeCurrentVideo() {
    final video = widget.videos[_currentIndex];
    if (video.videoUrl == null || video.videoUrl!.isEmpty) return;

    final videoUrl = video.videoUrl!.split("/").last;
    final controller = VideoPlayerController.network(
      "https://3ilmnafi3.digilocx.fr/uploads/$videoUrl",
    );

    _controllers[_currentIndex] = controller;

    controller.initialize().then((_) {
      if (mounted) {
        setState(() {});
        controller.play();
      }
    });
  }

  void _onPageChanged(int index) {
    _controllers[_currentIndex]?.pause();
    
    setState(() {
      _currentIndex = index;
    });

    if (!_controllers.containsKey(index)) {
      final video = widget.videos[index];
      if (video.videoUrl != null && video.videoUrl!.isNotEmpty) {
        final videoUrl = video.videoUrl!.split("/").last;
        final controller = VideoPlayerController.network(
          "https://3ilmnafi3.digilocx.fr/uploads/$videoUrl",
        );
        _controllers[index] = controller;
        controller.initialize().then((_) {
          if (mounted && _currentIndex == index) {
            setState(() {});
            controller.play();
          }
        });
      }
    } else {
      _controllers[index]?.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: PageView.builder(
        controller: _pageController,
        scrollDirection: Axis.vertical,
        onPageChanged: _onPageChanged,
        itemCount: widget.videos.length,
        itemBuilder: (context, index) {
          final video = widget.videos[index];
          final controller = _controllers[index];

          return GestureDetector(
            onTap: () {
              if (controller != null && controller.value.isInitialized) {
                if (controller.value.isPlaying) {
                  controller.pause();
                } else {
                  controller.play();
                }
              }
            },
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (controller != null && controller.value.isInitialized)
                  Center(
                    child: AspectRatio(
                      aspectRatio: controller.value.aspectRatio,
                      child: VideoPlayer(controller),
                    ),
                  )
                else
                  RobustNetworkImage(
                    imageUrl: video.imageUrl,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                  ),

                if (controller != null && !controller.value.isInitialized)
                  const Center(child: CircularProgressIndicator(color: Colors.white)),

                Positioned(
                  top: 50,
                  left: 16,
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: Colors.orange),
                  ),
                ),

                if (controller != null && controller.value.isInitialized)
                  Positioned(
                    bottom: 30,
                    left: 16,
                    right: 16,
                    child: Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Temps actuel / Temps total
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _formatDuration(controller.value.position),
                                style: TextStyle(color: Colors.white, fontSize: 12),
                              ),
                              Text(
                                _formatDuration(controller.value.duration),
                                style: TextStyle(color: Colors.white, fontSize: 12),
                              ),
                            ],
                          ),
                          SizedBox(height: 4),
                          // Barre de progression interactive
                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              activeTrackColor: Colors.orange,
                              inactiveTrackColor: Colors.white.withOpacity(0.3),
                              thumbColor: Colors.orange,
                              thumbShape: RoundSliderThumbShape(enabledThumbRadius: 6),
                              overlayShape: RoundSliderOverlayShape(overlayRadius: 12),
                              trackHeight: 3,
                            ),
                            child: Slider(
                              min: 0,
                              max: controller.value.duration.inMilliseconds.toDouble(),
                              value: controller.value.position.inMilliseconds.toDouble().clamp(
                                0, 
                                controller.value.duration.inMilliseconds.toDouble()
                              ),
                              onChanged: (value) {
                                final position = Duration(milliseconds: value.round());
                                controller.seekTo(position);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _startProgressTimer() {
    _progressTimer = Timer.periodic(Duration(milliseconds: 100), (timer) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}