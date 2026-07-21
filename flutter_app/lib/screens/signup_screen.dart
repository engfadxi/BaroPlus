import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/providers/auth_provider.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _termsAccepted = false;
  bool _showSuccessOverlay = false;

  late final AnimationController _animCtrl;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  // Colors based on tailwind config
  static const Color _primary = Color(0xFF00246f);
  static const Color _surface = Color(0xFFfaf8ff);
  static const Color _surfaceContainerLowest = Color(0xFFffffff);
  static const Color _surfaceContainer = Color(0xFFeeedf4);
  static const Color _outline = Color(0xFF757682);
  static const Color _outlineVariant = Color(0xFFc5c6d3);
  static const Color _onSurfaceVariant = Color(0xFF444651);
  static const Color _error = Color(0xFFba1a1a);
  static const Color _secondary = Color(0xFF2d676d);
  static const Color _primaryFixedDim = Color(0xFFb5c4ff);

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut),
    );
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut));

    _animCtrl.forward();
    _passwordController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_termsAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please accept the Terms & Conditions')),
      );
      return;
    }

    final ok = await ref.read(authProvider.notifier).register(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          passwordConfirm: _confirmController.text,
          firstName: _firstNameController.text.trim(),
          lastName: _lastNameController.text.trim(),
          phoneNumber: _phoneController.text.trim().isEmpty
              ? null
              : _phoneController.text.trim(),
        );

    if (ok && mounted) {
      setState(() => _showSuccessOverlay = true);
      await Future.delayed(const Duration(milliseconds: 2500));
      if (mounted) context.go('/dashboard');
    }
  }

  String get _passwordStrength {
    final len = _passwordController.text.length;
    if (len == 0) return 'NONE';
    if (len < 6) return 'WEAK';
    if (len < 10) return 'MEDIUM';
    return 'STRONG';
  }

  Color get _strengthColor {
    switch (_passwordStrength) {
      case 'WEAK':
        return _error;
      case 'MEDIUM':
        return _secondary;
      case 'STRONG':
        return _primaryFixedDim;
      default:
        return _surfaceContainer;
    }
  }

  double get _strengthWidth {
    switch (_passwordStrength) {
      case 'WEAK':
        return 0.25;
      case 'MEDIUM':
        return 0.60;
      case 'STRONG':
        return 1.0;
      default:
        return 0.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: _surface,
      body: Stack(
        children: [
          // ── Main Content ────────────────────────────────────────────────────────
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 448),
                child: Column(
                  children: [
                    // Header
                    Container(
                      height: 64,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_back, color: _primary),
                            onPressed: () => context.go('/login'),
                          ),
                          const Text(
                            'BaroPlus',
                            style: TextStyle(
                              fontFamily: 'Lexend',
                              color: _primary,
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(width: 48), // Spacer
                        ],
                      ),
                    ),

                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 16),
                        child: FadeTransition(
                          opacity: _fadeAnim,
                          child: SlideTransition(
                            position: _slideAnim,
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const Text(
                                    'Create Your Account',
                                    style: TextStyle(
                                      fontFamily: 'Lexend',
                                      color: _primary,
                                      fontSize: 30,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Join our community of learners.',
                                    style: TextStyle(
                                      fontFamily: 'Lexend',
                                      color: _onSurfaceVariant,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 32),

                                  // Fields
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildInputBlock(
                                          label: 'FIRST NAME',
                                          icon: Icons.person_outline,
                                          hint: 'First name',
                                          controller: _firstNameController,
                                          validator: (v) =>
                                              v == null || v.isEmpty
                                                  ? 'Required'
                                                  : null,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: _buildInputBlock(
                                          label: 'LAST NAME',
                                          icon: Icons.person_outline,
                                          hint: 'Last name',
                                          controller: _lastNameController,
                                          validator: (v) =>
                                              v == null || v.isEmpty
                                                  ? 'Required'
                                                  : null,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  _buildInputBlock(
                                    label: 'EMAIL ADDRESS',
                                    icon: Icons.mail_outline,
                                    hint: 'example@baroplus.com',
                                    controller: _emailController,
                                    keyboardType: TextInputType.emailAddress,
                                    validator: (v) =>
                                        v == null || !v.contains('@')
                                            ? 'Invalid email'
                                            : null,
                                  ),
                                  const SizedBox(height: 16),
                                  _buildInputBlock(
                                    label: 'PHONE NUMBER',
                                    icon: Icons.call_outlined,
                                    hint: '+252 63 434 5678',
                                    controller: _phoneController,
                                    keyboardType: TextInputType.phone,
                                  ),
                                  const SizedBox(height: 16),
                                  _buildPasswordBlock(),
                                  const SizedBox(height: 16),
                                  _buildInputBlock(
                                    label: 'CONFIRM PASSWORD',
                                    icon: Icons.verified_user_outlined,
                                    hint: 'Repeat password',
                                    controller: _confirmController,
                                    obscureText: _obscureConfirm,
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _obscureConfirm
                                            ? Icons.visibility
                                            : Icons.visibility_off,
                                        color: _outline,
                                      ),
                                      onPressed: () => setState(() =>
                                          _obscureConfirm = !_obscureConfirm),
                                    ),
                                    validator: (v) =>
                                        v != _passwordController.text
                                            ? 'Passwords do not match'
                                            : null,
                                  ),

                                  const SizedBox(height: 16),
                                  // Checkbox
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: Checkbox(
                                          value: _termsAccepted,
                                          onChanged: (v) => setState(() =>
                                              _termsAccepted = v ?? false),
                                          activeColor: _primary,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const Expanded(
                                        child: Text(
                                          'By checking this, I agree to the Terms & Conditions and acknowledge the Privacy Policy.',
                                          style: TextStyle(
                                            fontFamily: 'Lexend',
                                            color: _onSurfaceVariant,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 32),
                                  // Submit button
                                  ElevatedButton(
                                    onPressed: authState.isLoading
                                        ? null
                                        : _handleRegister,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: _primary,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 16),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      elevation: 10,
                                      shadowColor: _primary.withOpacity(0.2),
                                    ),
                                    child: authState.isLoading
                                        ? const SizedBox(
                                            width: 24,
                                            height: 24,
                                            child: CircularProgressIndicator(
                                                color: Colors.white,
                                                strokeWidth: 2))
                                        : const Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                'Create Account',
                                                style: TextStyle(
                                                  fontFamily: 'Lexend',
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              SizedBox(width: 8),
                                              Icon(Icons.arrow_forward),
                                            ],
                                          ),
                                  ),

                                  const SizedBox(height: 16),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Text(
                                        'Already have an account?',
                                        style: TextStyle(
                                          fontFamily: 'Lexend',
                                          color: _onSurfaceVariant,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      GestureDetector(
                                        onTap: () => context.go('/login'),
                                        child: const Text(
                                          'Login',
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
                                  const SizedBox(height: 32),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Success Overlay ───────────────────────────────────────────────────
          if (_showSuccessOverlay)
            Positioned.fill(
              child: Container(
                color: _primary,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 500),
                  builder: (context, val, child) {
                    return Opacity(
                      opacity: val,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              TweenAnimationBuilder<double>(
                                tween: Tween(begin: 1.0, end: 1.5),
                                duration: const Duration(milliseconds: 1000),
                                curve: Curves.easeInOut,
                                builder: (context, scale, child) {
                                  return Transform.scale(
                                    scale: scale,
                                    child: Opacity(
                                      opacity: 1.5 - scale,
                                      child: Container(
                                        width: 96,
                                        height: 96,
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.2),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                              Container(
                                width: 96,
                                height: 96,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.check_circle,
                                  color: _primary,
                                  size: 48,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'Welcome to the Pulse!',
                            style: TextStyle(
                              fontFamily: 'Lexend',
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Preparing your personalized dashboard...',
                            style: TextStyle(
                              fontFamily: 'Lexend',
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPasswordBlock() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildInputBlock(
          label: 'PASSWORD',
          icon: Icons.lock_outline,
          hint: 'Minimum 8 characters',
          controller: _passwordController,
          obscureText: _obscurePassword,
          suffixIcon: IconButton(
            icon: Icon(
              _obscurePassword ? Icons.visibility : Icons.visibility_off,
              color: _outline,
            ),
            onPressed: () =>
                setState(() => _obscurePassword = !_obscurePassword),
          ),
          validator: (v) =>
              v == null || v.length < 8 ? 'Min 8 characters required' : null,
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Security Level',
              style: TextStyle(
                fontFamily: 'Lexend',
                fontSize: 12,
                color: _onSurfaceVariant,
              ),
            ),
            Text(
              _passwordStrength,
              style: TextStyle(
                fontFamily: 'Lexend',
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: _passwordStrength == 'NONE' ? _outline : _strengthColor,
                letterSpacing: 1.0,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Container(
          height: 6,
          decoration: BoxDecoration(
            color: _surfaceContainer,
            borderRadius: BorderRadius.circular(3),
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: _passwordStrength == 'NONE'
                  ? 0
                  : MediaQuery.of(context).size.width * _strengthWidth,
              decoration: BoxDecoration(
                color: _strengthColor,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInputBlock({
    required String label,
    required IconData icon,
    required String hint,
    required TextEditingController controller,
    bool obscureText = false,
    Widget? suffixIcon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6, left: 4),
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
          validator: validator,
          style: const TextStyle(fontFamily: 'Lexend', fontSize: 14),
          decoration: InputDecoration(
            filled: true,
            fillColor: _surfaceContainerLowest,
            prefixIcon: Icon(icon, color: _outline),
            suffixIcon: suffixIcon,
            hintText: hint,
            hintStyle: TextStyle(
                fontFamily: 'Lexend',
                color: _outline.withOpacity(0.6),
                fontSize: 14),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _error),
            ),
          ),
        ),
      ],
    );
  }
}
