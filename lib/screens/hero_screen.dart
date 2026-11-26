// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/screens/hero_screen.dart - Home tab: logo, title and the BOOK GAMES button.
import 'package:material_ui/material_ui.dart';

import '../theme.dart';

class HeroScreen extends StatefulWidget {
  final VoidCallback onBookGames;
  const HeroScreen({super.key, required this.onBookGames});

  @override
  State<HeroScreen> createState() => _HeroScreenState();
}

class _HeroScreenState extends State<HeroScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _c,
            builder: (_, child) => Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.gold.withValues(
                      alpha: 0.15 + 0.25 * _c.value,
                    ),
                    blurRadius: 40 + 30 * _c.value,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: child,
            ),
            child: const Icon(
              Icons.sports_esports,
              size: 96,
              color: AppTheme.gold,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'EL-MASRY STORE',
            style: TextStyle(
              fontSize: 28,
              letterSpacing: 4,
              fontWeight: FontWeight.w900,
              color: AppTheme.gold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Reserve the games. Feel the power.',
            style: TextStyle(color: Colors.grey.shade400),
          ),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: widget.onBookGames,
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.gold,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 16),
            ),
            child: const Text(
              'BOOK GAMES',
              style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2),
            ),
          ),
        ],
      ),
    );
  }
}
