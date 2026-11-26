// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/screens/intro_screen.dart - "CLICK TO ENTER" intro with the store voice.
import 'package:material_ui/material_ui.dart';

import '../services/speech.dart';
import '../theme.dart';

class IntroScreen extends StatefulWidget {
  final VoidCallback onEnter;
  const IntroScreen({super.key, required this.onEnter});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat();
  bool _leaving = false;

  void _enter() {
    if (_leaving) return;
    setState(() => _leaving = true);
    Speech.instance.speak('El-Masry Store', pitch: 0.4, rate: 0.7);
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) widget.onEnter();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: _enter,
        behavior: HitTestBehavior.opaque,
        child: AnimatedOpacity(
          opacity: _leaving ? 0 : 1,
          duration: const Duration(milliseconds: 1400),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 180,
                  height: 180,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      AnimatedBuilder(
                        animation: _c,
                        builder: (_, _) => Container(
                          width: 80 + 100 * _c.value,
                          height: 80 + 100 * _c.value,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppTheme.gold.withValues(
                                alpha: 1 - _c.value,
                              ),
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.sports_esports,
                        size: 72,
                        color: AppTheme.gold,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'EL-MASRY STORE',
                  style: TextStyle(
                    fontSize: 26,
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
                const Text(
                  'CLICK TO ENTER',
                  style: TextStyle(letterSpacing: 3, color: Colors.white70),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
