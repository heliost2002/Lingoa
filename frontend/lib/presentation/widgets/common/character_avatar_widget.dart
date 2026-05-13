import 'package:flutter/material.dart';
import 'package:lingora_frontend/data/models/character_data.dart';
import 'package:lingora_frontend/data/models/avatar_animation_state.dart';
import 'package:video_player/video_player.dart';

class CharacterAvatarWidget extends StatefulWidget {
  final Character character;
  final double? height;
  final bool expandable;
  final AvatarAnimationState state;

  const CharacterAvatarWidget({
    super.key,
    required this.character,
    this.height,
    this.expandable = true,
    this.state = AvatarAnimationState.idle,
  });

  @override
  State<CharacterAvatarWidget> createState() => _CharacterAvatarWidgetState();
}

class _CharacterAvatarWidgetState extends State<CharacterAvatarWidget> {
  VideoPlayerController? _controller;
  bool _isVideoInitialized = false;
  bool _isVideo = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  @override
  void didUpdateWidget(CharacterAvatarWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Handle character change
    if (oldWidget.character.id != widget.character.id) {
      _disposeController();
      _initializeVideo();
    }

    // Handle state change
    if (oldWidget.state != widget.state) {
      _handleStateChange(widget.state);
    }
  }

  Future<void> _initializeVideo() async {
    final videoPath = widget.character.videoPath;

    // Check if it's a video file
    _isVideo = videoPath.endsWith('.mp4') ||
               videoPath.endsWith('.mov') ||
               videoPath.endsWith('.avi');

    if (!_isVideo) {
      setState(() => _isVideoInitialized = false);
      return;
    }

    try {
      _controller = VideoPlayerController.asset(videoPath);
      await _controller!.initialize();
      _controller!.setLooping(true);
      _controller!.play();

      if (mounted) {
        setState(() => _isVideoInitialized = true);
      }
    } catch (e) {
      debugPrint('Video initialization failed for ${widget.character.name}: $e');
      if (mounted) {
        setState(() => _isVideoInitialized = false);
      }
    }
  }

  void _handleStateChange(AvatarAnimationState newState) {
    if (_controller == null || !_isVideoInitialized) return;

    switch (newState) {
      case AvatarAnimationState.idle:
        _controller!.setPlaybackSpeed(1.0);
        _controller!.setLooping(true);
        break;
      case AvatarAnimationState.listening:
        _controller!.setPlaybackSpeed(0.8); // Slower, more attentive
        _controller!.setLooping(true);
        break;
      case AvatarAnimationState.thinking:
        _controller!.setPlaybackSpeed(1.0);
        _controller!.setLooping(true);
        break;
      case AvatarAnimationState.speaking:
        _controller!.setPlaybackSpeed(1.3); // Faster, more energetic
        _controller!.setLooping(true);
        break;
    }
  }

  void _disposeController() {
    _controller?.dispose();
    _controller = null;
    _isVideoInitialized = false;
  }

  void _showFullscreenAvatar() {
    showDialog(
      context: context,
      useSafeArea: false,
      builder: (ctx) => GestureDetector(
        onTap: () => Navigator.pop(ctx),
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.black.withValues(alpha: 0.5),
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () => Navigator.pop(ctx),
            ),
          ),
          backgroundColor: Colors.black,
          body: Center(
            child: InteractiveViewer(
              child: _isVideoInitialized && _controller != null
                  ? AspectRatio(
                      aspectRatio: _controller!.value.aspectRatio,
                      child: VideoPlayer(_controller!),
                    )
                  : Image.asset(
                      widget.character.assetPath,
                      fit: BoxFit.contain,
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Color _getBorderColorForState(ColorScheme cs) {
    switch (widget.state) {
      case AvatarAnimationState.idle:
        return cs.outlineVariant;
      case AvatarAnimationState.listening:
        return Colors.blueAccent;
      case AvatarAnimationState.thinking:
        return Colors.amberAccent;
      case AvatarAnimationState.speaking:
        return Colors.greenAccent;
    }
  }

  Widget _buildStateIndicator(ColorScheme cs) {
    IconData? icon;
    Color? color;

    switch (widget.state) {
      case AvatarAnimationState.listening:
        icon = Icons.mic;
        color = Colors.blueAccent;
        break;
      case AvatarAnimationState.thinking:
        icon = Icons.psychology;
        color = Colors.amberAccent;
        break;
      case AvatarAnimationState.speaking:
        icon = Icons.volume_up;
        color = Colors.greenAccent;
        break;
      default:
        return const SizedBox.shrink();
    }

    return Positioned(
      top: 12,
      left: 12,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.9),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.3),
              blurRadius: 8,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: 20,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final height = widget.height ?? 280;

    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: cs.surfaceContainerLow,
            border: Border.all(
              color: _getBorderColorForState(cs),
              width: 3,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: _isVideoInitialized && _controller != null
                ? VideoPlayer(_controller!)
                : Image.asset(
                    widget.character.assetPath,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Center(
                        child: Icon(
                          Icons.person,
                          size: height * 0.4,
                          color: cs.onSurfaceVariant,
                        ),
                      );
                    },
                  ),
          ),
        ),

        // State indicator icon
        _buildStateIndicator(cs),

        // Fullscreen expand button
        if (widget.expandable)
          Positioned(
            bottom: 12,
            right: 12,
            child: GestureDetector(
              onTap: _showFullscreenAvatar,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: 0.8),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.fullscreen,
                  color: cs.onPrimary,
                  size: 20,
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  void dispose() {
    _disposeController();
    super.dispose();
  }
}

/// Small circular avatar for use in headers/badges
class CharacterAvatarSmall extends StatelessWidget {
  final Character character;
  final double size;

  const CharacterAvatarSmall({
    super.key,
    required this.character,
    this.size = 48,
  });

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
      backgroundImage: AssetImage(character.assetPath),
      onBackgroundImageError: (exception, stackTrace) {},
      child: Icon(Icons.person,
          size: size / 2,
          color: Theme.of(context).colorScheme.onSurfaceVariant),
    );
  }
}
