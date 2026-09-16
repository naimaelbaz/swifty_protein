import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'signup_screen.dart';
import 'login_screen.dart';
import '../theme/app_colors.dart';
import '../services/biometric_service.dart';
import 'menu_component.dart';
import '../services/lifecycle_guard.dart';

class FingerprintScreen extends StatefulWidget {
  const FingerprintScreen({super.key});

  @override
  State<FingerprintScreen> createState() => _FingerprintScreenState();
}

class _FingerprintScreenState extends State<FingerprintScreen> {
  bool _isChecking = true;
  bool _biometricAvailable = false;
  bool _hasAccount = false;

  @override
  void initState() {
    super.initState();
    _checkStatus();
  }

  Future<void> _checkStatus() async {
    final available = await BiometricService.isBiometricAvailable();
    final prefs = await SharedPreferences.getInstance();
    final hasLoggedInBefore = prefs.getBool('has_logged_in_before') ?? false;

    if (mounted) {
      setState(() {
        _biometricAvailable = available;
        _hasAccount = hasLoggedInBefore;
        _isChecking = false;
      });
    }
  }

  void _showAlert(String title, String message) {
    final colors = Theme.of(context).extension<AppColors>()!;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: colors.surface,
        surfaceTintColor:
            Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colors.border.withValues(alpha: 0.3)),
        ),
        title: Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: colors.textPrimary,
          ),
        ),
        content: Text(
          message,
          style: GoogleFonts.inter(
            fontSize: 14,
            color: colors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'OK',
              style: GoogleFonts.inter(
                color: colors.accent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleFingerprintTap() async {
    if (!_biometricAvailable) {
      return;
    }

    if (!_hasAccount) {
      _showAlert(
        'No Account Found',
        'Please create an account using your email and password first.',
      );
      return;
    }

    final success = await BiometricService.authenticate();
    if (success) {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const LifecycleGuard(child: NavigationScreen()),
        ),
      );
    } else {
      if (!mounted) return;
      _showAlert(
        'Authentication Failed',
        'Authentication failed. Please try again.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final RadialGradient centerGradient = RadialGradient(
      center: Alignment.topCenter,
      radius: 1.8,
      colors: [
        isDark
            ? const Color.fromARGB(255, 33, 56, 104)
            : const Color.fromARGB(255, 165, 219, 232),
        (isDark ? const Color(0xFF0D1629) : const Color(0xFFE4EEF9))
            .withValues(alpha: 0.0),
      ],
      stops: const [0.0, 1.0],
    );

    return Scaffold(
      backgroundColor: colors.background,
      body: Container(
        decoration: BoxDecoration(gradient: centerGradient),
        child: SafeArea(
          child: _isChecking
              ? const Center(child: CircularProgressIndicator())
              : LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints
                              .maxHeight,
                        ),
                        child: IntrinsicHeight(
                          child: Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                const SizedBox(height: 20),
                                Image.asset(
                                  'assets/images/atom_logo.png',
                                  width: 120,
                                  height: 120,
                                ),
                                Text(
                                  'Welcome back',
                                  style: GoogleFonts.inter(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w700,
                                    color: colors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Swifty Protein · RCSB PDB',
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    color: colors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 32),
                                Opacity(
                                  opacity: _biometricAvailable ? 1.0 : 0.4,
                                  child: GestureDetector(
                                    onTap: _biometricAvailable
                                        ? _handleFingerprintTap
                                        : null,
                                    child: Container(
                                      width: 110,
                                      height: 110,
                                      decoration: BoxDecoration(
                                        color: colors.accent.withValues(
                                            alpha: colors.transparent),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: colors.accent,
                                          width: 1.5,
                                        ),
                                      ),
                                      child: Icon(
                                        Icons.fingerprint,
                                        size: 57,
                                        color: colors.accent,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                Text(
                                  'Touch to authenticate',
                                  style: GoogleFonts.inter(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                    color: colors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _biometricAvailable
                                      ? 'Use fingerprint or Face ID'
                                      : 'Biometric authentication not available on this device',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    color: colors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 32),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    minWidth: 240,
                                    maxWidth: 800,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                          child: Divider(color: colors.border)),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12),
                                        child: Text(
                                          'OR',
                                          style: TextStyle(
                                            color: colors.border,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                          child: Divider(color: colors.border)),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 24),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    minWidth: 240,
                                    maxWidth: 800,
                                  ),
                                  child: SizedBox(
                                    width: double.infinity,
                                    height: 56,
                                    child: OutlinedButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) =>
                                                  const LoginScreen()),
                                        );
                                      },
                                      style: OutlinedButton.styleFrom(
                                        backgroundColor: Colors.transparent,
                                        foregroundColor: Colors.white,
                                        side: BorderSide(color: colors.border),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                      child: Text(
                                        'Sign in with password',
                                        style: GoogleFonts.inter(
                                          fontSize: 14,
                                          color: colors.textSecondary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                SizedBox(
                                  width: double.infinity,
                                  child: Wrap(
                                    alignment: WrapAlignment.center,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        'New to Swifty Protein? ',
                                        style:
                                            TextStyle(color: colors.secondary),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                                builder: (context) =>
                                                    const SignupScreen()),
                                          );
                                        },
                                        style: TextButton.styleFrom(
                                          foregroundColor: colors.accent,
                                          padding: EdgeInsets.zero,
                                        ),
                                        child: const Text('Create account'),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
