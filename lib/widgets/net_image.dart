// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/widgets/net_image.dart - network image with loading + error states.
import 'package:material_ui/material_ui.dart';

import '../theme.dart';

class NetImage extends StatelessWidget {
  final String url;
  final BoxFit fit;
  final List<Color>? fallbackColors;

  /// Tried when [url] fails to load (e.g. wallpaper -> poster).
  final String? fallbackUrl;

  const NetImage(this.url,
      {super.key,
      this.fit = BoxFit.cover,
      this.fallbackColors,
      this.fallbackUrl});

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: fallbackColors ??
              [AppTheme.surface, const Color(0xFF2A2A40)],
        ),
      ),
      child: const Center(
        child: Icon(Icons.sports_esports, size: 40, color: Colors.grey),
      ),
    );
    final second = fallbackUrl;
    final onError = (second != null && second.isNotEmpty && second != url)
        ? NetImage(second, fit: fit, fallbackColors: fallbackColors)
        : fallback;
    if (url.isEmpty) return onError;
    return Image.network(
      url,
      fit: fit,
      gaplessPlayback: true,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(
          color: Colors.black26,
          child: const Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: AppTheme.gold),
            ),
          ),
        );
      },
      errorBuilder: (_, _, _) => onError,
    );
  }
}
