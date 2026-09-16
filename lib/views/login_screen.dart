import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'signup_screen.dart';
import 'menu_component.dart';
import '../theme/app_colors.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/lifecycle_guard.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String? _errorMessage;
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final RadialGradient centerGradient = RadialGradient(
      center: Alignment.topCenter,
      radius: 1.0,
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
        child: SingleChildScrollView(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  const SizedBox(height: 60),
                  Image.asset(
                    'assets/images/atom_logo.png',
                    width: 100,
                    height: 90,
                    fit: BoxFit.contain,
                  ),
                  Text(
                    'Welcome Back',
                    style: GoogleFonts.inter(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                  Text(
                    'Swifty Protein · RCSB PDB',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 32),
                  if (_errorMessage != null)
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 800,
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: colors.errorMsg
                                  .withValues(alpha: colors.transparent),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: colors.errorMsg),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.error, color: colors.errorMsg),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _errorMessage!,
                                    style: TextStyle(color: colors.errorMsg),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 800,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'USERNAME',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color: colors.textSecondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _usernameController,
                          cursorColor: colors.accent,
                          cursorHeight: 15,
                          cursorRadius: const Radius.circular(5),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: colors.fillColor,
                            hintText: 'username',
                            hintStyle: GoogleFonts.inter(
                              color: colors.secondary,
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: colors.border),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: colors.accent,
                                width: 1,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 800,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PASSWORD',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color: colors.textSecondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _passwordController,
                          obscureText: true,
                          cursorColor: colors.accent,
                          cursorHeight: 15,
                          cursorRadius: const Radius.circular(5),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: colors.fillColor,
                            hintText: 'Enter password',
                            hintStyle: GoogleFonts.inter(
                              color: colors.secondary,
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: colors.border),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: colors.accent,
                                width: 1,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 800,
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          String username = _usernameController.text.trim();
                          String password = _passwordController.text.trim();

                          setState(() {
                            _errorMessage = null;
                          });

                          if (username.isEmpty || password.isEmpty) {
                            setState(() {
                              _errorMessage =
                                  'Please enter both username and password.';
                            });
                            return;
                          }

                          final String internalEmail =
                              '${username.toLowerCase()}@swiftyprotein.com';

                          try {
                            await FirebaseAuth.instance
                                .signInWithEmailAndPassword(
                              email: internalEmail,
                              password: password,
                            );

                            if (!mounted) return;
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.setBool('has_logged_in_before', true);

                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const LifecycleGuard(
                                  child: NavigationScreen(),
                                ),
                              ),
                            );
                          } on FirebaseAuthException catch (e) {
                            setState(() {
                              switch (e.code) {
                                case 'user-not-found':
                                case 'wrong-password':
                                case 'invalid-credential':
                                  _errorMessage =
                                      'Incorrect username or password.';
                                  break;
                                default:
                                  _errorMessage = e.message ??
                                      'An authentication error occurred.';
                              }
                            });
                          } catch (e) {
                            setState(() {
                              _errorMessage =
                                  'An unexpected error occurred. Please try again.';
                            });
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.accent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Login',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          "Don't have an account?",
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: colors.textSecondary,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const SignupScreen(),
                              ),
                            );
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: colors.accent,
                            overlayColor: Colors.transparent,
                          ),
                          child: Text(
                            'Sign up',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: colors.accent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
