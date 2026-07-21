import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with TickerProviderStateMixin {
  late final AnimationController _animCtrl;
  late final List<Animation<double>> _fadeAnims;
  late final List<Animation<Offset>> _slideAnims;

  late final AnimationController _floatCtrl;
  late final Animation<double> _floatAnim;

  // Colors based on the provided Tailwind config
  static const _primary = Color(0xFF00246F);
  static const _secondary = Color(0xFF2D676D);
  static const _primaryContainer = Color(0xFF1E3B8A);
  static const _surface = Color(0xFFFAF8FF);
  static const _surfaceContainerLow = Color(0xFFF4F3FA);
  static const _onSurface = Color(0xFF1A1B21);
  static const _outlineVariant = Color(0xFFC5C6D3);
  static const _outline = Color(0xFF757682);

  @override
  void initState() {
    super.initState();

    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    // Staggered fade and slide up
    final delays = [0.0, 0.2, 0.4];
    final itemDuration = 0.57; // ~0.8s total animation per item

    _fadeAnims = delays.map((delay) {
      return CurvedAnimation(
        parent: _animCtrl,
        curve: Interval(delay, (delay + itemDuration).clamp(0.0, 1.0),
            curve: Curves.easeOut),
      ).drive(Tween<double>(begin: 0.0, end: 1.0));
    }).toList();

    _slideAnims = delays.map((delay) {
      return CurvedAnimation(
        parent: _animCtrl,
        curve: Interval(delay, (delay + itemDuration).clamp(0.0, 1.0),
            curve: Curves.easeOut),
      ).drive(Tween<Offset>(
        begin: const Offset(0, 0.1), // small 20px slide up
        end: Offset.zero,
      ));
    }).toList();

    // Floating animation
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();

    _floatAnim = Tween<double>(begin: 0.0, end: 2 * math.pi).animate(_floatCtrl);

    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _floatCtrl.dispose();
    super.dispose();
  }

  void _navigateToLogin({bool register = false}) {
    if (register) {
      context.go('/signup');
    } else {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _surface,
      body: Stack(
        children: [
          // ── Decorative Background Glows ──────────────────────────────────────────
          Positioned(
            top: -80,
            left: -80,
            child: _BentoGlow(),
          ),
          Positioned(
            top: MediaQuery.of(context).size.height / 2,
            right: -80,
            child: _BentoGlow(),
          ),

          // ── Main Content ────────────────────────────────────────────────────────
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: IntrinsicHeight(
                      child: Column(
                        children: [
                          // Top Header
                          Padding(
                            padding: const EdgeInsets.only(top: 32, bottom: 16),
                            child: RichText(
                              text: const TextSpan(
                                style: TextStyle(
                                  fontFamily: 'Lexend',
                                  fontSize: 24,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.5,
                                ),
                                children: [
                                  TextSpan(
                                    text: 'Scholar',
                                    style: TextStyle(color: _primary),
                                  ),
                                  TextSpan(
                                    text: 'Pulse',
                                    style: TextStyle(color: _secondary),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // Illustration Section
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 16),
                              child: _FadeSlide(
                                fade: _fadeAnims[0],
                                slide: _slideAnims[0],
                                child: Center(
                                  child: _IllustrationCard(floatAnim: _floatAnim),
                                ),
                              ),
                            ),
                          ),

                          // Text Content Section
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: _FadeSlide(
                              fade: _fadeAnims[1],
                              slide: _slideAnims[1],
                              child: Column(
                                children: [
                                  const Text(
                                    'Your Smart Learning Journey Starts Here',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: 'Lexend',
                                      color: _primaryContainer,
                                      fontSize: 30,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Revise smarter, practice with past exams, take AI-powered smart exams, and discover your ideal university and career path.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: 'Lexend',
                                      color: _onSurface.withOpacity(0.9),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Action Section
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 0, 24, 48),
                            child: _FadeSlide(
                              fade: _fadeAnims[2],
                              slide: _slideAnims[2],
                              child: Column(
                                children: [
                                  // Primary CTA
                                  ElevatedButton(
                                    onPressed: () => _navigateToLogin(register: true),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: _primary,
                                      foregroundColor: Colors.white,
                                      minimumSize: const Size(double.infinity, 56),
                                      elevation: 4,
                                      shadowColor: _primary.withOpacity(0.3),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: const Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'Get Started',
                                          style: TextStyle(
                                            fontFamily: 'Lexend',
                                            fontSize: 18,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: -0.4,
                                          ),
                                        ),
                                        SizedBox(width: 12),
                                        Icon(Icons.arrow_forward, size: 20),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 16),

                                  // Secondary CTA
                                  OutlinedButton(
                                    onPressed: () => _navigateToLogin(register: false),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: _primary,
                                      side: const BorderSide(color: _outlineVariant),
                                      minimumSize: const Size(double.infinity, 56),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: const Text(
                                      'I Already Have an Account',
                                      style: TextStyle(
                                        fontFamily: 'Lexend',
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 24),

                                  // Footer Links
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'Terms of Service',
                                        style: TextStyle(
                                          fontFamily: 'Lexend',
                                          color: _outline,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const Padding(
                                        padding: EdgeInsets.symmetric(horizontal: 8),
                                        child: CircleAvatar(
                                            radius: 2,
                                            backgroundColor: _outlineVariant),
                                      ),
                                      Text(
                                        'Privacy Policy',
                                        style: TextStyle(
                                          fontFamily: 'Lexend',
                                          color: _outline,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '© 2024 BAROPLUS ACADEMIC',
                                    style: TextStyle(
                                      fontFamily: 'Lexend',
                                      color: _outline.withOpacity(0.5),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.0,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── Helpers ───────────────────────────────────────────────────────────────────

class _BentoGlow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      height: 300,
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          colors: [
            Color(0x141E3B8A), // rgba(30, 59, 138, 0.08) roughly
            Color(0x00FAF8FF), // rgba(250, 248, 255, 0)
          ],
          stops: [0.0, 0.7],
        ),
      ),
    );
  }
}

class _IllustrationCard extends StatelessWidget {
  final Animation<double> floatAnim;

  const _IllustrationCard({required this.floatAnim});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 400),
      // aspect ratio 1:1 using AspectRatio widget inside
      child: AspectRatio(
        aspectRatio: 1,
        child: Stack(
          children: [
            // Container with border & shadow
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF4F3FA),
                borderRadius: BorderRadius.circular(40),
                border: Border.all(color: const Color(0xFFC5C6D3).withOpacity(0.3)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: AnimatedBuilder(
                animation: floatAnim,
                builder: (context, child) {
                  // float animation: sin wave from -10 to 0 (scaled for center)
                  final yOffset = math.sin(floatAnim.value) * -5.0 - 5.0;
                  return Transform.translate(
                    offset: Offset(0, yOffset),
                    child: Transform.scale(
                      scale: 1.05,
                      child: Image.network(
                        'https://lh3.googleusercontent.com/aida-public/AB6AXuDkXqBxs5duUoDK_E4jZZGcI_rf7nc38qtU4CDwjk8KtFPzztjoN6aYuhG1SbYS2-_Ot_WlEKkMDy6k5sbKNDACxGIA4Yozkw5HJWgaBZtM14l21nHSqucWy2uogS4Rs4AiBVZ2sktMobu8hleKjuaaDKnVKskXyZljaaZ3VA0oQwvOL49LG8mdnI9BGuy6gg2IOt_7xA7d_v0Ou-eP67LQKfopBhKwx3IUGdtQ63fjQCgLCoYNnwB3fQ',
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                },
              ),
            ),
            
            // AI Powered Badge
            Positioned(
              top: 24,
              right: 24,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFC5C6D3).withOpacity(0.2)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.auto_awesome, color: Color(0xFF00246F), size: 20),
                    SizedBox(width: 8),
                    Text(
                      'AI POWERED',
                      style: TextStyle(
                        fontFamily: 'Lexend',
                        color: Color(0xFF00246F),
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Exam Ready Badge
            Positioned(
              bottom: 32,
              left: 24,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF2D676D).withOpacity(0.9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFC5C6D3).withOpacity(0.2)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.verified, color: Colors.white, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'EXAM READY',
                      style: TextStyle(
                        fontFamily: 'Lexend',
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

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
