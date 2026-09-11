import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'signup_screen.dart';
// import 'search_screen.dart';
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
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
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
                      'Welcome Back',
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
                                borderSide:
                                    BorderSide(color: colors.border),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:  BorderSide(
                                    color: colors.accent,
                                    width:
                                        1), // teal on focus instead of purple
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
                              borderSide:  BorderSide(
                                  color: colors.accent,
                                  width: 1), // teal on focus instead of purple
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
                          // Trim spaces to avoid unexpected formatting errors
                          String email = _emailController.text.trim();
                          String password = _passwordController.text.trim();

                          // Basic validation before calling Firebase
                          if (email.isEmpty || password.isEmpty) {
                            setState(() {
                              _errorMessage =
                                  'Please enter both email and password.';
                            });
                            return;
                          }

                          try {
                            UserCredential userCredential = await FirebaseAuth
                                .instance
                                .signInWithEmailAndPassword(
                              email: email,
                              password: password,
                            );

                            if (!mounted) return;
                            final prefs = await SharedPreferences.getInstance();
                            // await prefs.setBool('has_logged_in_before', true);
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const LifecycleGuard(child: NavigationScreen()),
                              ),
                            );
                          } on FirebaseAuthException catch (e) {
                            setState(() {
                              switch (e.code) {
                                case 'invalid-email':
                                  _errorMessage =
                                      'The email address is badly formatted.';
                                  break;
                                case 'user-not-found':
                                  _errorMessage =
                                      'No user found for that email.';
                                  break;
                                case 'wrong-password':
                                case 'invalid-credential':
                                  _errorMessage =
                                      'Incorrect password or email.';
                                  break;
                                case 'user-disabled':
                                  _errorMessage =
                                      'This user account has been disabled.';
                                  break;
                                default:
                                  _errorMessage = e.message ??
                                      'An unexpected authentication error occurred.';
                              }
                            });
                          } catch (e) {
                            setState(() {
                              _errorMessage =
                                  'Invalid input or connection issue. Please check your credentials.';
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
                          'Login',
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
                         Text("Don't have an account?", style: GoogleFonts.inter(
                          fontSize: 13,
                          color: colors.textSecondary,
                          fontWeight: FontWeight.w400,
                        )),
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
                            overlayColor: Colors.transparent,
                          ),
                          child: Text('Sign up',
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
        ));
  }
}
