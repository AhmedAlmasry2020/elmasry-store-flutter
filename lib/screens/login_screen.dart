// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/screens/login_screen.dart - Firebase email/password login + sign-up,
// with an animated intro (logo, staggered form, shimmer button, particles).
import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/auth_cubit.dart';
import '../theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _registerMode = false;
  bool _pressed = false;

  // One-shot intro timeline (logo -> title -> fields -> button).
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1700),
  )..forward();

  // Looping controller for the background particles and the button shimmer.
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  )..repeat();

  @override
  void dispose() {
    _intro.dispose();
    _loop.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final cubit = context.read<AuthCubit>();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (_registerMode) {
      await cubit.register(email, password);
    } else {
      await cubit.login(email, password);
    }
  }

  Animation<double> _interval(double begin, double end, Curve curve) =>
      CurvedAnimation(
        parent: _intro,
        curve: Interval(begin, end, curve: curve),
      );

  Widget _slideFade(Animation<double> a, Widget child) => FadeTransition(
    opacity: a,
    child: SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 0.35),
        end: Offset.zero,
      ).animate(a),
      child: child,
    ),
  );

  Widget _switcher(String text, TextStyle style) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 350),
    transitionBuilder: (child, anim) => FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.4),
          end: Offset.zero,
        ).animate(anim),
        child: child,
      ),
    ),
    child: Text(
      text,
      key: ValueKey(text),
      textAlign: TextAlign.center,
      style: style,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit>().state;
    final logo = _interval(0.0, 0.40, Curves.elasticOut);
    final logoFade = _interval(0.0, 0.25, Curves.easeOut);
    final title = _interval(0.20, 0.50, Curves.easeOutCubic);
    final emailAnim = _interval(0.40, 0.70, Curves.easeOutCubic);
    final passAnim = _interval(0.50, 0.80, Curves.easeOutCubic);
    final buttonAnim = _interval(0.62, 0.92, Curves.easeOutCubic);
    final linkAnim = _interval(0.72, 1.0, Curves.easeOutCubic);

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _loop,
              builder: (_, _) =>
                  CustomPaint(painter: _ParticlesPainter(_loop.value)),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        FadeTransition(
                          opacity: logoFade,
                          child: ScaleTransition(
                            scale: Tween<double>(
                              begin: 0.3,
                              end: 1,
                            ).animate(logo),
                            child: AnimatedBuilder(
                              animation: _loop,
                              builder: (_, child) => Transform.translate(
                                offset: Offset(
                                  0,
                                  math.sin(_loop.value * 2 * math.pi * 3) * 4,
                                ),
                                child: child,
                              ),
                              child: const Icon(
                                Icons.sports_esports,
                                size: 72,
                                color: AppTheme.gold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _slideFade(
                          title,
                          const Text(
                            'El-Masry Store',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.gold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        _slideFade(
                          title,
                          _switcher(
                            _registerMode
                                ? 'Join and start collecting free games.'
                                : 'Free games, one place.',
                            TextStyle(color: Colors.grey.shade400),
                          ),
                        ),
                        const SizedBox(height: 32),
                        _slideFade(
                          emailAnim,
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              labelText: 'Email',
                              prefixIcon: Icon(Icons.email_outlined),
                            ),
                            validator: (value) {
                              final v = value?.trim() ?? '';
                              if (!v.contains('@') || !v.contains('.')) {
                                return 'Enter a valid email';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(height: 12),
                        _slideFade(
                          passAnim,
                          TextFormField(
                            controller: _passwordController,
                            obscureText: true,
                            decoration: const InputDecoration(
                              labelText: 'Password',
                              prefixIcon: Icon(Icons.lock_outline),
                            ),
                            validator: (value) =>
                                (value == null || value.length < 6)
                                ? 'At least 6 characters'
                                : null,
                            onFieldSubmitted: (_) => _submit(),
                          ),
                        ),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 250),
                          child: auth.error != null
                              ? Padding(
                                  padding: const EdgeInsets.only(top: 12),
                                  child: Text(
                                    auth.error!,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.redAccent,
                                    ),
                                  ),
                                )
                              : const SizedBox(width: double.infinity),
                        ),
                        const SizedBox(height: 24),
                        _slideFade(buttonAnim, _buildButton(auth.busy)),
                        const SizedBox(height: 12),
                        _slideFade(
                          linkAnim,
                          TextButton(
                            onPressed: auth.busy
                                ? null
                                : () => setState(
                                    () => _registerMode = !_registerMode,
                                  ),
                            child: _switcher(
                              _registerMode
                                  ? 'Already have an account? Log in'
                                  : 'New here? Create an account',
                              const TextStyle(color: AppTheme.gold),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButton(bool busy) {
    return Listener(
      onPointerDown: (_) => setState(() => _pressed = true),
      onPointerUp: (_) => setState(() => _pressed = false),
      onPointerCancel: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed && !busy ? 0.96 : 1,
        duration: const Duration(milliseconds: 120),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              FilledButton(
                onPressed: busy ? null : _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.gold,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: busy
                      ? const SizedBox(
                          key: ValueKey('busy'),
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          _registerMode ? 'Create account' : 'Login',
                          key: ValueKey(_registerMode),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              // Soft light sweep that passes over the button now and then.
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _loop,
                    builder: (_, _) {
                      final t = (_loop.value * 4) % 1.0; // sweep every 3s
                      final x = -1.5 + t * 3.5;
                      return DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment(x - 0.4, 0),
                            end: Alignment(x + 0.4, 0),
                            colors: [
                              Colors.white.withValues(alpha: 0),
                              Colors.white.withValues(alpha: 0.28),
                              Colors.white.withValues(alpha: 0),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Slow gold particles drifting upward behind the form.
class _ParticlesPainter extends CustomPainter {
  _ParticlesPainter(this.t);
  final double t;

  static const _count = 28;

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(7);
    for (var i = 0; i < _count; i++) {
      final baseX = rnd.nextDouble();
      final speed = 0.4 + rnd.nextDouble() * 0.8;
      final radius = 1.2 + rnd.nextDouble() * 2.6;
      final phase = rnd.nextDouble();
      final progress = (t * speed + phase) % 1.0;
      final x =
          baseX * size.width + math.sin((progress + phase) * 2 * math.pi) * 14;
      final y = size.height * (1 - progress);
      final fade = math.sin(progress * math.pi);
      final paint = Paint()
        ..color = AppTheme.gold.withValues(alpha: 0.35 * fade);
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(_ParticlesPainter old) => old.t != t;
}
