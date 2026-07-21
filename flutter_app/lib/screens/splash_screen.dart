import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/services/token_storage.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // Background shader animation
  late final AnimationController _bgCtrl;

  // Staggered content animations
  late final AnimationController _contentCtrl;
  late final List<Animation<double>> _fadeAnims;
  late final List<Animation<Offset>> _slideAnims;

  // Spinner
  late final AnimationController _spinnerCtrl;

  // Particles
  late final AnimationController _particleCtrl;
  final List<_ParticleData> _particles = [];
  final math.Random _rng = math.Random();

  static const _navy = Color(0xFF00246F);
  static const _navyDark = Color(0xFF001A5A);
  static const _blue = Color(0xFF1E3B8A);

  @override
  void initState() {
    super.initState();
    _generateParticles();
    _setupAnimations();
    _startSequence();
  }

  void _generateParticles() {
    for (int i = 0; i < 15; i++) {
      _particles.add(_ParticleData(
        startX: _rng.nextDouble(),
        startY: _rng.nextDouble(),
        size: _rng.nextDouble() * 4 + 2,
        speed: _rng.nextDouble() * 0.4 + 0.3,
        driftX: (_rng.nextDouble() - 0.5) * 0.15,
        phase: _rng.nextDouble(),
      ));
    }
  }

  void _setupAnimations() {
    // Animated background gradient
    _bgCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();

    // Particle drift
    _particleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();

    // Spinner
    _spinnerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    // Staggered content: 4 items each fading up with delay
    _contentCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    // Delays (from HTML): 0.2s, 0.4s, 0.6s, 0.8s out of total 1.8s
    final delays = [0.11, 0.22, 0.33, 0.44];
    final itemDuration = 0.56; // ~1s each within 1.8s

    _fadeAnims = delays.map((delay) {
      return CurvedAnimation(
        parent: _contentCtrl,
        curve: Interval(delay, (delay + itemDuration).clamp(0.0, 1.0),
            curve: Curves.easeOut),
      ).drive(Tween<double>(begin: 0.0, end: 1.0));
    }).toList();

    _slideAnims = delays.map((delay) {
      return CurvedAnimation(
        parent: _contentCtrl,
        curve: Interval(delay, (delay + itemDuration).clamp(0.0, 1.0),
            curve: Curves.easeOut),
      ).drive(Tween<Offset>(
        begin: const Offset(0, 0.4),
        end: Offset.zero,
      ));
    }).toList();
  }

  Future<void> _startSequence() async {
    await Future.delayed(const Duration(milliseconds: 200));
    if (!mounted) return;
    _contentCtrl.forward();

    // Navigate after 5 seconds total
    await Future.delayed(const Duration(milliseconds: 5000));
    if (!mounted) return;
    _navigate();
  }

  Future<void> _navigate() async {
    final hasToken = await TokenStorage.hasValidToken();
    if (!mounted) return;
    if (hasToken) {
      context.go('/dashboard');
    } else {
      context.go('/welcome');
    }
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    _contentCtrl.dispose();
    _spinnerCtrl.dispose();
    _particleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: _navy,
      body: Stack(
        children: [
          // ── 1. Animated gradient background (matches WebGL shader) ────────────
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _bgCtrl,
              builder: (context, _) {
                final t = _bgCtrl.value;
                final noise = math.sin(t * 2 * math.pi * 0.5) * 0.06;
                return Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        const Color(0xFF1E3B8A).withOpacity(0.9 + noise),
                        _navy,
                        _navyDark,
                      ],
                      stops: const [0.0, 0.55, 1.0],
                    ),
                  ),
                );
              },
            ),
          ),

          // Radial glow in centre (matches shader ambient glow)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 0.8,
                  colors: [
                    const Color(0x331A4BCC),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // ── 2. Overlay gradient (from-primary/20 to-primary/40) ───────────────
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    _navy.withOpacity(0.20),
                    Colors.transparent,
                    _navy.withOpacity(0.40),
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),

          // ── 3. Floating particles ─────────────────────────────────────────────
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _particleCtrl,
              builder: (context, _) {
                return CustomPaint(
                  painter: _ParticlePainter(
                    particles: _particles,
                    progress: _particleCtrl.value,
                    screenSize: size,
                  ),
                );
              },
            ),
          ),

          // ── 4. Main content ───────────────────────────────────────────────────
          Positioned.fill(
            child: SafeArea(
              child: SizedBox.expand(
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(height: 16),

                    // Centre content (logo + text + spinner)
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Logo icon (frosted glass rounded square)
                          _FadeSlide(
                            fade: _fadeAnims[0],
                            slide: _slideAnims[0],
                            child: _LogoIcon(),
                          ),
                          const SizedBox(height: 28),

                          // BaroPulse title
                          _FadeSlide(
                            fade: _fadeAnims[1],
                            slide: _slideAnims[1],
                            child: const Text(
                              'BaroPulse',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 34,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.5,
                                height: 1.2,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Tagline
                          _FadeSlide(
                            fade: _fadeAnims[1],
                            slide: _slideAnims[1],
                            child: Text(
                              'Learn. Practice. Achieve.',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.78),
                                fontSize: 14,
                                fontWeight: FontWeight.w300,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                          const SizedBox(height: 48),

                          // Spinner
                          _FadeSlide(
                            fade: _fadeAnims[2],
                            slide: _slideAnims[2],
                            child: SizedBox(
                              width: 48,
                              height: 48,
                              child: AnimatedBuilder(
                                animation: _spinnerCtrl,
                                builder: (context, _) {
                                  return CustomPaint(
                                    painter: _SpinnerPainter(
                                      progress: _spinnerCtrl.value,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Bottom branding
                    _FadeSlide(
                      fade: _fadeAnims[3],
                      slide: _slideAnims[3],
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 48),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'v1.0.0',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.40),
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.0,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.verified_user_outlined,
                                  color: Colors.white.withOpacity(0.60),
                                  size: 14,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Secured by EduLearn',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.60),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

        ],
      ),
    );
  }
}

// ── Logo Icon Widget ──────────────────────────────────────────────────────────
class _LogoIcon extends StatefulWidget {
  @override
  State<_LogoIcon> createState() => _LogoIconState();
}

class _LogoIconState extends State<_LogoIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _pulse = CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut)
        .drive(Tween(begin: 0.03, end: 0.10));
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) {
        return Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.10),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: Colors.white.withOpacity(0.20), width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 24,
                spreadRadius: 0,
                offset: const Offset(0, 8),
              ),
              // Inner glow pulse
              BoxShadow(
                color: Colors.white.withOpacity(_pulse.value),
                blurRadius: 0,
                spreadRadius: -1,
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Inner white glow (animates like animate-pulse)
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(32),
                  color: Colors.white.withOpacity(_pulse.value * 0.6),
                ),
              ),
              // Insights icon
              const Icon(
                Icons.insights_rounded,
                color: Colors.white,
                size: 56,
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Fade + Slide helper ───────────────────────────────────────────────────────
class _FadeSlide extends StatelessWidget {
  final Animation<double> fade;
  final Animation<Offset> slide;
  final Widget child;

  const _FadeSlide({
    required this.fade,
    required this.slide,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([fade, slide]),
      builder: (context, _) {
        return Opacity(
          opacity: fade.value,
          child: FractionalTranslation(
            translation: slide.value,
            child: child,
          ),
        );
      },
    );
  }
}

// ── Spinner painter (matches HTML SVG spinner) ────────────────────────────────
class _SpinnerPainter extends CustomPainter {
  final double progress;

  const _SpinnerPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;

    // Background track
    final trackPaint = Paint()
      ..color = Colors.white.withOpacity(0.25)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, trackPaint);

    // Animated arc: dashoffset animates 251.2 → 62.8 → 251.2 over 2s
    // rotation: 0 → 360 over 1s
    final dashProgress =
        (math.sin(progress * 2 * math.pi) + 1) / 2; // 0→1→0
    final sweepFraction = 0.25 + dashProgress * 0.60; // ~90°→216° sweep

    final arcPaint = Paint()
      ..color = Colors.white.withOpacity(0.90)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final startAngle = progress * 2 * math.pi - math.pi / 2;
    final sweepAngle = sweepFraction * 2 * math.pi;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(_SpinnerPainter old) => old.progress != progress;
}

// ── Particle data + painter ───────────────────────────────────────────────────
class _ParticleData {
  final double startX;
  final double startY;
  final double size;
  final double speed;
  final double driftX;
  final double phase;

  const _ParticleData({
    required this.startX,
    required this.startY,
    required this.size,
    required this.speed,
    required this.driftX,
    required this.phase,
  });
}

class _ParticlePainter extends CustomPainter {
  final List<_ParticleData> particles;
  final double progress;
  final Size screenSize;

  const _ParticlePainter({
    required this.particles,
    required this.progress,
    required this.screenSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final t = ((progress * p.speed + p.phase) % 1.0);
      // Particles rise upward and fade out
      final y = (p.startY - t * 0.9) * size.height;
      final x = p.startX * size.width + p.driftX * size.width * t;
      final opacity = (t < 0.2
              ? t / 0.2
              : t > 0.7
                  ? (1.0 - t) / 0.3
                  : 1.0) *
          0.20;

      if (opacity <= 0) continue;

      final paint = Paint()
        ..color = Colors.white.withOpacity(opacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1);

      canvas.drawCircle(Offset(x, y), p.size / 2, paint);
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter old) => old.progress != progress;
}
