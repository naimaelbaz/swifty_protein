import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'login_screen.dart';
import 'menu_component.dart';
import '../theme/app_colors.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/lifecycle_guard.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  String? _errorMessage;
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  bool _isPasswordSecure(String password) {
    // Requires at least 6 characters, containing both letters and numbers
    final hasLetter = password.contains(RegExp(r'[a-zA-Z]'));
    final hasDigits = password.contains(RegExp(r'[0-9]'));
    return password.length >= 6 && hasLetter && hasDigits;
  }

  bool _isValidUsername(String username) {
    // Allows alphanumeric characters and underscores, min length 3
    final validCharacters = RegExp(r'^[a-zA-Z0-9_]{3,20}$');
    return validCharacters.hasMatch(username);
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
                    'Create Account',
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
                    child:Column(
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
                            hintText: 'Enter a username',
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
                            hintText: 'Enter a password',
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
                          'CONFIRM PASSWORD',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color: colors.textSecondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _confirmPasswordController,
                          obscureText: true,
                          cursorColor: colors.accent,
                          cursorHeight: 15,
                          cursorRadius: const Radius.circular(5),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: colors.fillColor,
                            hintText: 'Confirm password',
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
                          String confirmPassword =
                              _confirmPasswordController.text.trim();

                          setState(() {
                            _errorMessage = null;
                          });

                          if (username.isEmpty ||
                              password.isEmpty ||
                              confirmPassword.isEmpty) {
                            setState(() {
                              _errorMessage = 'Please fill in all fields.';
                            });
                            return;
                          }

                          if (!_isValidUsername(username)) {
                            setState(() {
                              _errorMessage =
                                  'Username must be 3-20 characters long and contain only letters, numbers, or underscores.';
                            });
                            return;
                          }

                          if (!_isPasswordSecure(password)) {
                            setState(() {
                              _errorMessage =
                                  'Password must be at least 6 characters and contain both letters and numbers.';
                            });
                            return;
                          }

                          if (password != confirmPassword) {
                            setState(() {
                              _errorMessage = 'Passwords do not match.';
                            });
                            return;
                          }

                          final String internalEmail =
                              '${username.toLowerCase()}@swiftyprotein.com';

                          try {
                            UserCredential userCredential = await FirebaseAuth
                                .instance
                                .createUserWithEmailAndPassword(
                              email: internalEmail,
                              password: password,
                            );

                            // Store display name in Firebase user profile
                            await userCredential.user
                                ?.updateDisplayName(username);

                            if (!mounted) return;
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.setBool('has_logged_in_before', true);
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const LifecycleGuard(
                                    child: NavigationScreen()),
                              ),
                            );
                          } on FirebaseAuthException catch (e) {
                            setState(() {
                              switch (e.code) {
                                case 'email-already-in-use':
                                  _errorMessage =
                                      'This username is already taken. Please choose another.';
                                  break;
                                case 'weak-password':
                                  _errorMessage =
                                      'The password provided is too weak.';
                                  break;
                                default:
                                  _errorMessage = e.message ??
                                      'An error occurred during sign up.';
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
                          'Create Account',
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
                          "Already have an account?",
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
                                builder: (context) => const LoginScreen(),
                              ),
                            );
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: colors.accent,
                            overlayColor: Colors.transparent,
                          ),
                          child: Text(
                            'Login',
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
