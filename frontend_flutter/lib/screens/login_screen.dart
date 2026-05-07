// In e:\life_copilot\frontend_flutter\lib\screens\login_screen.dart
import 'package:flutter/material.dart';
import '../auth_service.dart';

// ─── Theme Constants (mirrors HomeScreen) ────────────────────────────────────
class _AppColors {
  static const bg = Color(0xFF07090F);
  static const surface = Color(0xFF0D1117);
  static const surfaceElevated = Color(0xFF13181F);
  static const border = Color(0xFF1E2730);
  static const accent = Color(0xFF00D4FF);
  static const accentDim = Color(0xFF007A99);
  static const accentGlow = Color(0x2200D4FF);
  static const textPrimary = Color(0xFFEAEEF4);
  static const textSecondary = Color(0xFF6B7A8D);
  static const textMuted = Color(0xFF3A4553);
  static const error = Color(0xFFFF4D6A);
  static const errorGlow = Color(0x22FF4D6A);
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final AuthService _authService = AuthService();
  final _formKey = GlobalKey<FormState>();

  bool _isLogin = true;
  bool _isLoading = false;
  bool _obscurePassword = true;
  String _errorMessage = '';

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnim;
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _fadeAnim = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _fadeController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _toggleMode() {
    _fadeController.reset();
    setState(() {
      _isLogin = !_isLogin;
      _errorMessage = '';
    });
    _fadeController.forward();
  }

  void _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      if (_isLogin) {
        await _authService.signInWithEmailPassword(
          _emailController.text.trim(),
          _passwordController.text,
        );
      } else {
        await _authService.signUpWithEmailPassword(
          _emailController.text.trim(),
          _passwordController.text,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // ─── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _AppColors.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const SizedBox(height: 56),
              _buildBrandSection(),
              const SizedBox(height: 48),
              FadeTransition(
                opacity: _fadeAnim,
                child: _buildCard(),
              ),
              const SizedBox(height: 24),
              _buildToggleRow(),
              const SizedBox(height: 40),
              _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Brand / Hero ───────────────────────────────────────────────────────────
  Widget _buildBrandSection() {
    return Column(
      children: [
        AnimatedBuilder(
          animation: _pulseAnim,
          builder: (_, __) => Stack(
            alignment: Alignment.center,
            children: [
              // Outer glow ring
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _AppColors.accent
                      .withOpacity(_pulseAnim.value * 0.06),
                  border: Border.all(
                    color: _AppColors.accent
                        .withOpacity(_pulseAnim.value * 0.15),
                    width: 1,
                  ),
                ),
              ),
              // Inner ring
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _AppColors.surfaceElevated,
                  border: Border.all(
                    color: _AppColors.accent
                        .withOpacity(_pulseAnim.value * 0.55),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _AppColors.accent
                          .withOpacity(_pulseAnim.value * 0.28),
                      blurRadius: 24,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: const Center(
                  child: Text(
                    "LC",
                    style: TextStyle(
                      color: _AppColors.accent,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          "LIFE COPILOT",
          style: TextStyle(
            color: _AppColors.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: 4,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          "Your personal AI operating system",
          style: TextStyle(
            color: _AppColors.textSecondary,
            fontSize: 13,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }

  // ─── Auth Card ──────────────────────────────────────────────────────────────
  Widget _buildCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 32,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Mode header
            Row(
              children: [
                _buildModeTab("Sign In", _isLogin),
                const SizedBox(width: 4),
                _buildModeTab("Sign Up", !_isLogin),
              ],
            ),
            const SizedBox(height: 24),

            // Email
            _buildLabel("EMAIL ADDRESS"),
            const SizedBox(height: 8),
            _buildTextField(
              controller: _emailController,
              hint: "you@example.com",
              icon: Icons.alternate_email_rounded,
              keyboardType: TextInputType.emailAddress,
              validator: (v) =>
                  v == null || v.isEmpty ? "Please enter your email" : null,
            ),
            const SizedBox(height: 16),

            // Password
            _buildLabel("PASSWORD"),
            const SizedBox(height: 8),
            _buildTextField(
              controller: _passwordController,
              hint: "Enter your password",
              icon: Icons.lock_outline_rounded,
              obscureText: _obscurePassword,
              validator: (v) => v == null || v.length < 6
                  ? "Must be at least 6 characters"
                  : null,
              suffix: GestureDetector(
                onTap: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                child: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: _AppColors.textMuted,
                  size: 18,
                ),
              ),
            ),

            // Error message
            if (_errorMessage.isNotEmpty) ...[
              const SizedBox(height: 16),
              _buildErrorBanner(),
            ],

            const SizedBox(height: 24),

            // Submit button
            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildModeTab(String label, bool active) {
    return GestureDetector(
      onTap: () {
        if ((label == "Sign In") != _isLogin) _toggleMode();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: active ? _AppColors.accentGlow : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active
                ? _AppColors.accent.withOpacity(0.4)
                : Colors.transparent,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? _AppColors.accent : _AppColors.textMuted,
            fontSize: 13,
            fontWeight: active ? FontWeight.w700 : FontWeight.w400,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: _AppColors.textMuted,
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.8,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    String? Function(String?)? validator,
    Widget? suffix,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      style: const TextStyle(
        color: _AppColors.textPrimary,
        fontSize: 14,
      ),
      cursorColor: _AppColors.accent,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: _AppColors.textMuted, fontSize: 14),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 14, right: 10),
          child: Icon(icon, color: _AppColors.textMuted, size: 18),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        suffixIcon: suffix != null
            ? Padding(
                padding: const EdgeInsets.only(right: 14),
                child: suffix,
              )
            : null,
        suffixIconConstraints:
            const BoxConstraints(minWidth: 0, minHeight: 0),
        filled: true,
        fillColor: _AppColors.surfaceElevated,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              BorderSide(color: _AppColors.accent.withOpacity(0.6), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: _AppColors.error, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: _AppColors.error, width: 1.5),
        ),
        errorStyle: const TextStyle(
          color: _AppColors.error,
          fontSize: 11,
        ),
      ),
    );
  }

  Widget _buildErrorBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: _AppColors.errorGlow,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _AppColors.error.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded,
              color: _AppColors.error, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _errorMessage,
              style: const TextStyle(
                color: _AppColors.error,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return AnimatedBuilder(
      animation: _pulseAnim,
      builder: (_, __) => GestureDetector(
        onTap: _isLoading ? null : _submitForm,
        child: Container(
          width: double.infinity,
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: _isLoading
                  ? [_AppColors.textMuted, _AppColors.textMuted]
                  : [_AppColors.accent, _AppColors.accentDim],
            ),
            boxShadow: _isLoading
                ? []
                : [
                    BoxShadow(
                      color: _AppColors.accent
                          .withOpacity(_pulseAnim.value * 0.4),
                      blurRadius: 20,
                      spreadRadius: 1,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Center(
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _isLogin ? "Sign In" : "Create Account",
                        style: const TextStyle(
                          color: _AppColors.bg,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward_rounded,
                          color: _AppColors.bg, size: 18),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  // ─── Toggle Row ─────────────────────────────────────────────────────────────
  Widget _buildToggleRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          _isLogin ? "Don't have an account?" : "Already have an account?",
          style: const TextStyle(
            color: _AppColors.textSecondary,
            fontSize: 13,
          ),
        ),
        const SizedBox(width: 6),
        GestureDetector(
          onTap: _toggleMode,
          child: Text(
            _isLogin ? "Sign Up" : "Sign In",
            style: const TextStyle(
              color: _AppColors.accent,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.underline,
              decorationColor: _AppColors.accentDim,
            ),
          ),
        ),
      ],
    );
  }

  // ─── Footer ─────────────────────────────────────────────────────────────────
  Widget _buildFooter() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (i) {
            return AnimatedBuilder(
              animation: _pulseAnim,
              builder: (_, __) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == 1 ? 20 : 6,
                height: 4,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2),
                  color: i == 1
                      ? _AppColors.accent
                          .withOpacity(_pulseAnim.value * 0.8)
                      : _AppColors.border,
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 16),
        const Text(
          "Secured with end-to-end encryption",
          style: TextStyle(
            color: _AppColors.textMuted,
            fontSize: 11,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }
}