import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../../app/theme/fw_colors.dart';

/// Muted, looping field video under the Forest photo scrim, for the brand
/// surfaces only (A00 splash, A01 sign-in, A02 sign-up header). Shows the
/// poster frame while loading, if the video cannot play, and when the user
/// has turned on reduce motion. Fills its parent.
class FwFieldVideoBackground extends StatefulWidget {
  const FwFieldVideoBackground({super.key, required this.semanticLabel});

  static const videoAsset = 'assets/brand/sign_in_loop.mp4';
  static const posterAsset = 'assets/brand/sign_in_loop_poster.jpg';

  /// Describes the scene for screen readers (pass an ARB string).
  final String semanticLabel;

  @override
  State<FwFieldVideoBackground> createState() => _FwFieldVideoBackgroundState();
}

class _FwFieldVideoBackgroundState extends State<FwFieldVideoBackground> {
  VideoPlayerController? _controller;
  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _stopVideo();
    } else if (_controller == null) {
      _startVideo();
    }
  }

  Future<void> _startVideo() async {
    final controller = VideoPlayerController.asset(
      FwFieldVideoBackground.videoAsset,
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );
    _controller = controller;
    try {
      await controller.initialize();
      await controller.setVolume(0);
      await controller.setLooping(true);
      await controller.play();
      if (mounted && _controller == controller) {
        setState(() => _ready = true);
      }
    } catch (_) {
      // The video is decoration only: keep the poster frame.
      if (_controller == controller) _controller = null;
      await controller.dispose().catchError((_) {});
    }
  }

  void _stopVideo() {
    final controller = _controller;
    _controller = null;
    _ready = false;
    controller?.dispose().catchError((_) {});
  }

  @override
  void dispose() {
    _stopVideo();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Stack(
      fit: StackFit.expand,
      children: [
        Semantics(
          label: widget.semanticLabel,
          image: true,
          child: Image.asset(
            FwFieldVideoBackground.posterAsset,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => const ColoredBox(color: FwColors.forest),
          ),
        ),
        if (_ready && controller != null)
          ExcludeSemantics(
            child: ClipRect(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: controller.value.size.width,
                  height: controller.value.size.height,
                  child: VideoPlayer(controller),
                ),
              ),
            ),
          ),
        const ColoredBox(color: FwColors.photoScrim),
      ],
    );
  }
}
