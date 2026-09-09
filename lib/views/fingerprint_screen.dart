import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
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
        decoration: BoxDecoration(
          gradient: centerGradient,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 40),

                Image.asset(
                  'assets/images/logo.png',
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

                const SizedBox(height: 80),

                // Tappable fingerprint button
                GestureDetector(
                  onTap: () async {
                    final success = await BiometricService.authenticate();
                    if (success) {
                      if (!mounted) return;
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute( builder: (context) => const LifecycleGuard(child: NavigationScreen()),),
                      );
                    } else {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Authentication failed. Please try again.')),
                      );
                    }
                  },
                  child: Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      color: colors.accent.withValues(alpha: colors.transparent),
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
                  'Use fingerprint or Face ID',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: colors.textSecondary,
                  ),
                ),

                const SizedBox(height: 40),

                Row(
                  children: [
                    Expanded(child: Divider(color: colors.border)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        'OR',
                        style: TextStyle(
                            color: colors.border,
                            fontSize: 13,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                    Expanded(child: Divider(color: colors.border)),
                  ],
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const LoginScreen()),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      side: BorderSide(color: colors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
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

                const Spacer(),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'New to Swifty Protein? ',
                      style: TextStyle(color: colors.secondary),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const SignupScreen()),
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
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}