import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberMe = false;

  late final AnimationController _animCtrl;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  // Colors based on tailwind config
  static const _primary = Color(0xFF00246F);
  static const _primaryContainer = Color(0xFF1E3B8A);
  static const _onPrimaryContainer = Color(0xFF90A9FF);
  static const _tertiaryContainer = Color(0xFF4F05B8);
  static const _surface = Color(0xFFFAF8FF);
  static const _onSurfaceVariant = Color(0xFF444651);
  static const _surfaceContainerLowest = Color(0xFFFFFFFF);
  static const _outlineVariant = Color(0xFFC5C6D3);
  static const _outline = Color(0xFF757682);
  static const _surfaceContainerLow = Color(0xFFF4F3FA);

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic));
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref.read(authProvider.notifier).login(
          _emailController.text.trim(),
          _passwordController.text,
        );
    if (ok && mounted) context.go('/dashboard');
  }



  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    // Show error snackbar
    ref.listen<AuthState>(authProvider, (prev, next) {
      if (next.errorMessage != null && next.errorMessage != prev?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: _surface,
      body: Stack(
        children: [
          // ── Background Decorative Elements ──────────────────────────────────────
          Positioned(
            top: -96,
            left: -96,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
              child: Container(
                width: 384,
                height: 384,
                decoration: BoxDecoration(
                  color: _primaryContainer.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -96,
            right: -96,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
              child: Container(
                width: 384,
                height: 384,
                decoration: BoxDecoration(
                  color: _tertiaryContainer.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),

          // ── Main Content ────────────────────────────────────────────────────────
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                child: FadeTransition(
                  opacity: _fadeAnim,
                  child: SlideTransition(
                    position: _slideAnim,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 448),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // ── Header ──────────────────────────────────────────────
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: _primary,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Icon(Icons.auto_stories,
                                color: Colors.white, size: 36),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Welcome Back',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: 'Lexend',
                              color: _primary,
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Continue your academic journey and track your progress with BaroPlus.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: 'Lexend',
                              color: _onSurfaceVariant,
                              fontSize: 12,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 32),

                          // ── Form Glass Card ─────────────────────────────────────
                          ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                              child: Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.8),
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(color: const Color(0xFFEEEDF4)),
                                ),
                                child: Form(
                                  key: _formKey,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      ..._buildLoginFields(),

                                      const SizedBox(height: 16),
                                      // Remember & Forgot
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            GestureDetector(
                                              onTap: () => setState(() =>
                                                  _rememberMe = !_rememberMe),
                                              child: Row(
                                                children: [
                                                  Container(
                                                    width: 20,
                                                    height: 20,
                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(6),
                                                      border: Border.all(
                                                        color: _rememberMe
                                                            ? _primary
                                                            : _outlineVariant,
                                                        width: 2,
                                                      ),
                                                      color: _rememberMe
                                                          ? _primary
                                                          : Colors.transparent,
                                                    ),
                                                    child: _rememberMe
                                                        ? const Icon(Icons.check,
                                                            size: 14,
                                                            color: Colors.white)
                                                        : null,
                                                  ),
                                                  const SizedBox(width: 8),
                                                  const Text(
                                                    'Remember me',
                                                    style: TextStyle(
                                                      fontFamily: 'Lexend',
                                                      color: _onSurfaceVariant,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            TextButton(
                                              onPressed: () {},
                                              style: TextButton.styleFrom(
                                                padding: EdgeInsets.zero,
                                                minimumSize: Size.zero,
                                                tapTargetSize: MaterialTapTargetSize
                                                    .shrinkWrap,
                                              ),
                                              child: const Text(
                                                'Forgot Password?',
                                                style: TextStyle(
                                                  fontFamily: 'Lexend',
                                                  color: _primary,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),

                                      const SizedBox(height: 24),

                                      // Submit Button
                                      AnimatedSwitcher(
                                        duration: const Duration(milliseconds: 200),
                                        child: authState.isLoading
                                            ? const Center(
                                                child: CircularProgressIndicator(
                                                    color: _primaryContainer))
                                            : ElevatedButton(
                                                onPressed: _handleLogin,
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: _primaryContainer,
                                                  foregroundColor: Colors.white,
                                                  padding: const EdgeInsets.symmetric(
                                                      vertical: 16),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(12),
                                                  ),
                                                  elevation: 10,
                                                  shadowColor: _primaryContainer
                                                      .withOpacity(0.5),
                                                ),
                                                child: const Text(
                                                  'Login',
                                                  style: TextStyle(
                                                    fontFamily: 'Lexend',
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                      ),
                                      const SizedBox(height: 32),
                                      // Divider
                                        Row(
                                          children: [
                                            const Expanded(
                                                child: Divider(
                                                    color: _outlineVariant)),
                                            Padding(
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 16),
                                              child: Text(
                                                'OR',
                                                style: TextStyle(
                                                  fontFamily: 'Lexend',
                                                  color: _onSurfaceVariant,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w700,
                                                  letterSpacing: 1.0,
                                                ),
                                              ),
                                            ),
                                            const Expanded(
                                                child: Divider(
                                                    color: _outlineVariant)),
                                          ],
                                        ),
                                        const SizedBox(height: 24),

                                        // Social Logins
                                        Row(
                                          children: [
                                            Expanded(
                                                child: _socialBtn(
                                                    'https://lh3.googleusercontent.com/aida-public/AB6AXuCzpihz75QJVw4TWfduqfxLbOwnMa75xMMs41ED34cIkReEVQ5477-_CsxGoobYxgIN-yTdxVxnYMW7O0CyFIjSVHZisGqP12KpRGuiy4WKcI034NX6jF01uT2E-BnL2jP92BuN55uX5fbeO-PVBstUs2DivQIirbKqs_nRZkc2Fq6xfm7MXCVtGnFaVcbEuTw6CNSxScJeNJ7J9SicKZnpTOZ7q268JFhUePDP-Apso2hv2FxvE5DqcA')),
                                            const SizedBox(width: 12),
                                            Expanded(
                                                child: _socialBtn(
                                                    'https://lh3.googleusercontent.com/aida-public/AB6AXuADKubTmmDv0AUSqM55UXpnrXXIJxwzDwMbaxXMzblg4tgAwVsM24KpvTADsPcanL2ZS0497fkGkHTsNu3rJ8RW6PbQ441eqWF6IO9VUUJLDy84LMW0XrWwEQt8EoH1anOmq4DxHaDJTzMSrC4kEcC6QoJ2v18RPisAObShU6tBmOeQdqiCUYTjD67aaPBCV_V96qNVFmeGMm7ntCbnap8x2XHRafWhEZEFPcii6I7kZu1VcJkJ93-BeA')),
                                            const SizedBox(width: 12),
                                            Expanded(
                                                child: _socialBtn(
                                                    'https://lh3.googleusercontent.com/aida-public/AB6AXuCo_XrEQTb1pW5GoyH0SLh1WfBHX-dCamlkQ0W-Q6JK315YZh-4DfLvvfhq2KBVu3KT5cRq9JEKYQRYuDYsd2buQdcs_X6cgtsRPJIaAp7YQl7-v62vsDjbfKS37TAwuSCH-MgDSx6_cU_gEnEhDOFAm3uUClnyWL-eQo7HRDsQPAYMuK9r8dYAlQVL6Ody9tiLuk8yxD9HtC3o8l58D1YTgEINmlbLTLYTrjC2iMWuP2_v6gOgkvXjEg')),
                                          ],
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 32),
                          // ── Footer ──────────────────────────────────────────────
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                "Don't have an account?",
                                style: TextStyle(
                                  fontFamily: 'Lexend',
                                  color: _onSurfaceVariant,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(width: 4),
                              GestureDetector(
                                onTap: () => context.push('/signup'),
                                child: const Text(
                                  'Create Account',
                                  style: TextStyle(
                                    fontFamily: 'Lexend',
                                    color: _primary,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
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

  // ── Helper Widgets ────────────────────────────────────────────────────────────

  List<Widget> _buildLoginFields() {
    return [
      _buildInputBlock(
        label: 'EMAIL ADDRESS',
        icon: Icons.mail_outline,
        hint: 'student@university.edu',
        controller: _emailController,
        keyboardType: TextInputType.emailAddress,
        validator: (v) =>
            v == null || !v.contains('@') ? 'Enter a valid email' : null,
      ),
      const SizedBox(height: 16),
      _buildInputBlock(
        label: 'PASSWORD',
        icon: Icons.lock_outline,
        hint: '••••••••',
        controller: _passwordController,
        obscureText: _obscurePassword,
        validator: (v) => v == null || v.isEmpty ? 'Password required' : null,
        suffix: IconButton(
          icon: Icon(
            _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
            color: _outline,
          ),
          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
        ),
      ),
    ];
  }


  Widget _buildInputBlock({
    required String label,
    required IconData icon,
    required String hint,
    required TextEditingController controller,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    Widget? suffix,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 4, left: 4),
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'Lexend',
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: _onSurfaceVariant,
              letterSpacing: 1.0,
            ),
          ),
        ),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          style: const TextStyle(fontFamily: 'Lexend', fontSize: 14),
          decoration: InputDecoration(
            filled: true,
            fillColor: _surfaceContainerLowest,
            hintText: hint,
            hintStyle: TextStyle(
                fontFamily: 'Lexend', color: _outline, fontSize: 14), // Using _outline as placeholder color
            prefixIcon: Icon(icon, color: _outline),
            suffixIcon: suffix,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _outlineVariant),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _outlineVariant),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _primary, width: 2),
            ),
            errorStyle: const TextStyle(fontFamily: 'Lexend', fontSize: 12),
          ),
          validator: validator,
        ),
      ],
    );
  }

  Widget _socialBtn(String url) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: _surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _outlineVariant),
      ),
      child: Image.network(
        url,
        height: 24,
        fit: BoxFit.contain,
      ),
    );
  }
}

