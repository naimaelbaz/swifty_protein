import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'login_screen.dart';
// import 'search_screen.dart';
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
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
     final colors = Theme.of(context).extension<AppColors>()!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final RadialGradient centerGradient = 
        RadialGradient(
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
        decoration:  BoxDecoration(
          gradient: centerGradient
        ),
        child: SingleChildScrollView(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  SizedBox(height: 60),
                  Image.asset(
                    'assets/images/logo.png',
                    width: 100,
                    height: 90,
                    fit: BoxFit.contain,
                  ),
                  Text(
                    'Create Account',
                    style: GoogleFonts.inter(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary
                    ),
                  ),
                  Text('Swifty Protein · RCSB PDB',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w400,
                      )),
                  const SizedBox(height: 32),
                  if (_errorMessage != null)
                    Column(children: [
                      Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: colors.errorMsg.withValues(alpha: colors.transparent),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: colors.errorMsg),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.error, color: colors.errorMsg),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _errorMessage!,
                                style: TextStyle(color: colors.errorMsg),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 16),
                    ]),
                  Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('EMAIL',
                            style: GoogleFonts.inter(
                                fontSize: 11,
                                color: colors.textSecondary,
                                fontWeight: FontWeight.w700)),
                        SizedBox(height: 6),
                        TextField(
                          controller: _emailController,
                          cursorColor: colors.accent,
                          cursorHeight: 15,
                          cursorRadius: Radius.circular(5),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: colors.fillColor,
                            hintText: 'example@gmail.com',
                            hintStyle: GoogleFonts.inter(
                                color: colors.secondary,
                                fontSize: 13,
                                fontWeight: FontWeight.w400),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: colors.border),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide:  BorderSide(
                                  color: colors.accent,
                                  width: 1),
                            ),
                          ),
                        ),
                      ]),
                  const SizedBox(height: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('PASSWORD',
                          style: GoogleFonts.inter(
                              fontSize: 11,
                              color: colors.textSecondary,
                              fontWeight: FontWeight.w700)),
                      SizedBox(height: 6),
                      TextField(
                        controller: _passwordController,
                        obscureText: true,
                        cursorColor: colors.accent,
                        cursorHeight: 15,
                        cursorRadius: Radius.circular(5),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: colors.fillColor,
                          hintText: 'Enter password',
                          hintStyle: GoogleFonts.inter(
                              color: colors.secondary,
                              fontSize: 13,
                              fontWeight: FontWeight.w400),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: colors.border),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                                color: colors.accent,
                                width: 1), // teal on focus instead of purple
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('CONFIRM PASSWORD',
                          style: GoogleFonts.inter(
                              fontSize: 11,
                              color: colors.textSecondary,
                              fontWeight: FontWeight.w700)),
                      SizedBox(height: 6),
                      TextField(
                        controller: _confirmPasswordController,
                        obscureText: true,
                        cursorColor: colors.accent,
                        cursorHeight: 15,
                        cursorRadius: Radius.circular(5),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: colors.fillColor,
                          hintText: 'confirm password',
                          hintStyle: GoogleFonts.inter(
                              color: colors.secondary,
                              fontSize: 13,
                              fontWeight: FontWeight.w400),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: colors.border),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                                color: colors.accent,
                                width: 1),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        String email = _emailController.text.trim();
                        String password = _passwordController.text.trim();
                        String confirmPassword =
                            _confirmPasswordController.text.trim();

                        setState(() {
                          _errorMessage = null;
                        });

                        if (email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
                          setState(() {
                            _errorMessage = 'Please fill in all fields.';
                          });
                          return;
                        }

                        if (password != confirmPassword) {
                          setState(() {
                            _errorMessage = 'Passwords do not match.';
                          });
                          return;
                        }
                        try {
                          UserCredential userCredential = await FirebaseAuth
                              .instance
                              .createUserWithEmailAndPassword(
                            email: email,
                            password: password,
                          );

                          if (!mounted) return;
                          final prefs = await SharedPreferences.getInstance();
                          await prefs.setBool('has_logged_in_before', true);
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const LifecycleGuard(child: NavigationScreen()),
                            ),
                          );
                        } on FirebaseAuthException catch (e) {
                          setState(() {
                            switch (e.code) {
                              case 'email-already-in-use':
                                _errorMessage =
                                    'An account already exists for that email.';
                                break;
                              case 'invalid-email':
                                _errorMessage =
                                    'The email address is not valid.';
                                break;
                              case 'weak-password':
                                _errorMessage =
                                    'The password provided is too weak (min 6 chars).';
                                break;
                              case 'operation-not-allowed':
                                _errorMessage =
                                    'Email/Password accounts are not enabled in Firebase.';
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
                              borderRadius: BorderRadius.circular(12))),
                      child: Text(
                        'Create Account',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                       Text('Already have an account?', 
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w400,
                      )),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const LoginScreen()),
                          );
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: colors.accent,
                          overlayColor: Colors.transparent,
                        ),
                        child: Text('Login',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: colors.accent,
                              fontWeight: FontWeight.w700,
                            )),
                      ),
                    ],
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
