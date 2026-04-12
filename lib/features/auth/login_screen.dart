import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mykywa_mobile/services/auth_service.dart';
import 'package:mykywa_mobile/services/seed_service.dart';
import 'package:mykywa_mobile/theme/mykywa_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isGoogleLoading = false;
  bool _obscurePassword = true;
  bool _rememberMe = false;
  String _selectedLanguage = 'Español';

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  static const _kRememberEmailKey = 'remember_email';
  static const _kRememberEnabledKey = 'remember_enabled';

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOutCubic,
    ));
    _fadeController.forward();
    _loadRememberedEmail();
  }

  Future<void> _loadRememberedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool(_kRememberEnabledKey) ?? false;
    final email = prefs.getString(_kRememberEmailKey) ?? '';
    if (enabled && email.isNotEmpty && mounted) {
      setState(() {
        _rememberMe = true;
        _emailController.text = email;
      });
    }
  }

  Future<void> _saveRememberedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    if (_rememberMe) {
      await prefs.setBool(_kRememberEnabledKey, true);
      await prefs.setString(_kRememberEmailKey, _emailController.text.trim());
    } else {
      await prefs.setBool(_kRememberEnabledKey, false);
      await prefs.remove(_kRememberEmailKey);
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background gradient
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.5, 1.0],
                  colors: [
                    MykywaColors.primaryYellow.withValues(alpha: 0.35),
                    MykywaColors.lightYellow.withValues(alpha: 0.5),
                    Colors.white,
                  ],
                ),
              ),
            ),
          ),

          // Decorative circles
          Positioned(
            top: -60,
            right: -40,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: MykywaColors.primaryYellow.withValues(alpha: 0.12),
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            left: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: MykywaColors.accentYellow.withValues(alpha: 0.08),
              ),
            ),
          ),

          // Content
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    children: [
                      const SizedBox(height: 56),

                      // Logo with glow
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: MykywaColors.primaryYellow.withValues(alpha: 0.15),
                          boxShadow: [
                            BoxShadow(
                              color: MykywaColors.primaryYellow.withValues(alpha: 0.2),
                              blurRadius: 30,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.local_fire_department,
                          size: 64,
                          color: MykywaColors.primaryYellow,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'MYKYWA',
                        style: GoogleFonts.poppins(
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                          color: MykywaColors.primaryYellow,
                          letterSpacing: 3,
                        ),
                      ),
                      Text(
                        'Tu Red Agro',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: MykywaColors.greyText,
                          letterSpacing: 1,
                        ),
                      ),

                      const SizedBox(height: 40),

                      // Language Selector
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _LanguageButton(
                            label: 'English',
                            isSelected: _selectedLanguage == 'English',
                            onTap: () => setState(() => _selectedLanguage = 'English'),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Container(
                              width: 4,
                              height: 4,
                              decoration: const BoxDecoration(
                                color: MykywaColors.greyText,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          _LanguageButton(
                            label: 'Español',
                            isSelected: _selectedLanguage == 'Español',
                            onTap: () => setState(() => _selectedLanguage = 'Español'),
                          ),
                        ],
                      ),

                      const SizedBox(height: 40),

                      // Email Field
                      TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        style: GoogleFonts.inter(fontSize: 15),
                        decoration: InputDecoration(
                          labelText: 'Email',
                          prefixIcon: const Icon(Icons.person_outline),
                          border: const UnderlineInputBorder(),
                          focusedBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: MykywaColors.primaryYellow, width: 2),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Password Field
                      TextField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        style: GoogleFonts.inter(fontSize: 15),
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
                            onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                          ),
                          border: const UnderlineInputBorder(),
                          focusedBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: MykywaColors.primaryYellow, width: 2),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Remember Me checkbox
                      Row(
                        children: [
                          SizedBox(
                            height: 24,
                            width: 24,
                            child: Checkbox(
                              value: _rememberMe,
                              onChanged: (v) => setState(() => _rememberMe = v ?? false),
                              activeColor: MykywaColors.primaryYellow,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () => setState(() => _rememberMe = !_rememberMe),
                            child: Text(
                              'Recordarme',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                color: MykywaColors.greyText,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 28),

                      // Login Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _login,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: MykywaColors.primaryYellow,
                            foregroundColor: MykywaColors.white,
                            disabledBackgroundColor: MykywaColors.primaryYellow.withValues(alpha: 0.5),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                            elevation: 3,
                            shadowColor: MykywaColors.primaryYellow.withValues(alpha: 0.4),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 22, height: 22,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                                )
                              : Text('Entrar', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Forgot Password
                      TextButton(
                        onPressed: () {},
                        child: Text(
                          '¿Olvidaste la contraseña?',
                          style: GoogleFonts.inter(color: MykywaColors.greyText, fontSize: 13),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // "O continua con" divider
                      Row(
                        children: [
                          Expanded(child: Divider(color: Colors.grey.shade300)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              'O continúa con',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: MykywaColors.greyText,
                              ),
                            ),
                          ),
                          Expanded(child: Divider(color: Colors.grey.shade300)),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Google Sign-In button
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _isGoogleLoading ? null : _loginWithGoogle,
                          icon: _isGoogleLoading
                              ? const SizedBox(
                                  width: 20, height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: MykywaColors.greyText),
                                )
                              : Image.network(
                                  'https://www.gstatic.com/firebasejs/ui/2.0.0/images/auth/google.svg',
                                  width: 20,
                                  height: 20,
                                  errorBuilder: (ctx, err, trace) =>
                                      const Icon(Icons.g_mobiledata, size: 24, color: MykywaColors.greyText),
                                ),
                          label: Text(
                            'Continuar con Google',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: MykywaColors.darkText,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                            side: BorderSide(color: Colors.grey.shade300),
                            backgroundColor: Colors.white,
                          ),
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Register Link
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('¿No tienes una cuenta? ',
                              style: GoogleFonts.inter(color: MykywaColors.greyText, fontSize: 13)),
                          GestureDetector(
                            onTap: () {},
                            child: Text(
                              'Regístrate aquí',
                              style: GoogleFonts.inter(
                                color: MykywaColors.primaryYellow,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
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

          // Hidden debug seed button top right
          Positioned(
            top: 48,
            right: 16,
            child: GestureDetector(
              onTap: () async {
                final messenger = ScaffoldMessenger.of(context);
                messenger.showSnackBar(
                  const SnackBar(content: Text('Seeding demo data...')),
                );
                try {
                  await SeedService().seedDemoData();
                  if (mounted) {
                    messenger.showSnackBar(
                      const SnackBar(
                        content: Text('Data Seeded Successfully!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text('Seed failed: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              child: const Icon(Icons.bug_report, color: Colors.transparent, size: 40),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _login() async {
    setState(() => _isLoading = true);
    try {
      await AuthService().signInWithEmail(
        _emailController.text.trim(),
        _passwordController.text,
      );
      await _saveRememberedEmail();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loginWithGoogle() async {
    setState(() => _isGoogleLoading = true);
    try {
      final result = await AuthService().signInWithGoogle();
      if (result == null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Inicio de sesión cancelado')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error con Google: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isGoogleLoading = false);
    }
  }
}

class _LanguageButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageButton({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedDefaultTextStyle(
        duration: const Duration(milliseconds: 200),
        style: GoogleFonts.inter(
          color: isSelected ? MykywaColors.darkText : MykywaColors.greyText,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          fontSize: 14,
        ),
        child: Text(label),
      ),
    );
  }
}
