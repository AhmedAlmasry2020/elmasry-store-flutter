// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/widgets/trailer_player.dart - plays the official Steam trailer (HLS).
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

import '../models/game.dart';
import '../theme.dart';
import 'net_image.dart';

/// Shows the wallpaper with a "Watch the official trailer" button. Tapping it
/// plays the trailer inline. If the player fails (or the game only has a
/// YouTube trailer) it falls back to opening the trailer in YouTube / Steam.
class TrailerPlayer extends StatefulWidget {
  final Game game;
  const TrailerPlayer({super.key, required this.game});

  @override
  State<TrailerPlayer> createState() => _TrailerPlayerState();
}

class _TrailerPlayerState extends State<TrailerPlayer> {
  VideoPlayerController? _controller;
  bool _started = false;
  bool _failed = false;

  Uri get _externalUri => widget.game.trailerYouTube.isNotEmpty
      ? Uri.parse('https://www.youtube.com/watch?v=${widget.game.trailerYouTube}')
      : Uri.parse(widget.game.store);

  Future<void> _start() async {
    final game = widget.game;
    if (game.trailer.isEmpty) {
      await launchUrl(_externalUri, mode: LaunchMode.externalApplication);
      return;
    }
    setState(() {
      _started = true;
      _failed = false;
    });
    final c = VideoPlayerController.networkUrl(
      Uri.parse(game.trailer),
      formatHint: VideoFormat.hls,
    );
    _controller = c;
    try {
      await c.initialize();
      await c.setVolume(0.6);
      await c.play();
      if (mounted) setState(() {});
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    final c = _controller;
    final ready = c != null && c.value.isInitialized && !_failed;
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(color: Colors.black),
            if (ready)
              GestureDetector(
                onTap: () => setState(
                    () => c.value.isPlaying ? c.pause() : c.play()),
                child: Center(
                  child: AspectRatio(
                    aspectRatio: c.value.aspectRatio,
                    child: VideoPlayer(c),
                  ),
                ),
              )
            else ...[
              NetImage(
                  game.wallpaper.isNotEmpty ? game.wallpaper : game.poster,
                  fallbackUrl: game.poster),
              Container(color: Colors.black38),
              Center(
                child: _started && !_failed
                    ? const CircularProgressIndicator(color: AppTheme.gold)
                    : FilledButton.icon(
                        onPressed: _start,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.gold,
                          foregroundColor: Colors.black,
                        ),
                        icon: const Icon(Icons.play_arrow),
                        label: Text(_failed
                            ? 'Could not play here. Open trailer'
                            : game.trailer.isEmpty
                                ? 'Watch the trailer on YouTube'
                                : 'Watch the official trailer'),
                      ),
              ),
            ],
            if (_failed)
              Positioned(
                bottom: 8,
                right: 8,
                child: TextButton(
                  onPressed: () => launchUrl(_externalUri,
                      mode: LaunchMode.externalApplication),
                  child: const Text('Open on Steam / YouTube'),
                ),
              ),
            if (ready)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: VideoProgressIndicator(c,
                    allowScrubbing: true,
                    colors: const VideoProgressColors(
                        playedColor: AppTheme.gold)),
              ),
          ],
        ),
      ),
    );
  }
}
