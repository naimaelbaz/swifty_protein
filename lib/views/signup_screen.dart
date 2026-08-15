import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
// import 'package:firebase_auth/firebase_auth.dart';
import 'login_screen.dart';
import 'search_screen.dart';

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
    return Scaffold(
      backgroundColor: const Color(0xFF030609),
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topCenter,
            radius: 1.8,
            colors: [
              Color.fromARGB(255, 20, 33, 62),
              Color(0x00000000),
            ],
            stops: [0.0, 1.0],
          ),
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
                    ),
                  ),
                  Text('Swifty Protein · RCSB PDB',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: Color(0xFF7A93B5),
                        fontWeight: FontWeight.w400,
                      )),
                  const SizedBox(height: 32),
                  if (_errorMessage != null)
                    Column(children: [
                      Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Color(0x1FFF4668),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Color(0xFFFF4668)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.error, color: Colors.red),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _errorMessage!,
                                style: TextStyle(color: Colors.red),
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
                                color: Color(0xFF7A93B5),
                                fontWeight: FontWeight.w700)),
                        SizedBox(height: 6),
                        TextField(
                          controller: _emailController,
                          cursorColor: const Color(0xFF00C8B1),
                          cursorHeight: 15,
                          cursorRadius: Radius.circular(5),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Color(0xFF1B2438),
                            hintText: 'example@gmail.com',
                            hintStyle: GoogleFonts.inter(
                                color: Color(0xFF364D6A),
                                fontSize: 13,
                                fontWeight: FontWeight.w400),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Color(0xFF1E2D46)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                  color: Color(0xFF00C8B1),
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
                              color: Color(0xFF7A93B5),
                              fontWeight: FontWeight.w700)),
                      SizedBox(height: 6),
                      TextField(
                        controller: _passwordController,
                        obscureText: true,
                        cursorColor: const Color(0xFF00C8B1),
                        cursorHeight: 15,
                        cursorRadius: Radius.circular(5),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Color(0xFF1B2438),
                          hintText: 'Enter password',
                          hintStyle: GoogleFonts.inter(
                              color: Color(0xFF364D6A),
                              fontSize: 13,
                              fontWeight: FontWeight.w400),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Color(0xFF1E2D46)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                                color: Color(0xFF00C8B1),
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
                              color: Color(0xFF7A93B5),
                              fontWeight: FontWeight.w700)),
                      SizedBox(height: 6),
                      TextField(
                        controller: _confirmPasswordController,
                        obscureText: true,
                        cursorColor: const Color(0xFF00C8B1),
                        cursorHeight: 15,
                        cursorRadius: Radius.circular(5),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Color(0xFF1B2438),
                          hintText: 'confirm password',
                          hintStyle: GoogleFonts.inter(
                              color: Color(0xFF364D6A),
                              fontSize: 13,
                              fontWeight: FontWeight.w400),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Color(0xFF1E2D46)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                                color: Color(0xFF00C8B1),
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
                        // String email = _emailController.text.trim();
                        // String password = _passwordController.text.trim();
                        // String confirmPassword =
                        //     _confirmPasswordController.text.trim();

                        // setState(() {
                        //   _errorMessage = null;
                        // });

                        // if (email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
                        //   setState(() {
                        //     _errorMessage = 'Please fill in all fields.';
                        //   });
                        //   return;
                        // }

                        // if (password != confirmPassword) {
                        //   setState(() {
                        //     _errorMessage = 'Passwords do not match.';
                        //   });
                        //   return;
                        // }
                        // try {
                        //   UserCredential userCredential = await FirebaseAuth
                        //       .instance
                        //       .createUserWithEmailAndPassword(
                        //     email: email,
                        //     password: password,
                        //   );

                        //   if (!mounted) return;
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const SearchScreen()),
                          );
                        // } on FirebaseAuthException catch (e) {
                        //   setState(() {
                        //     switch (e.code) {
                        //       case 'email-already-in-use':
                        //         _errorMessage =
                        //             'An account already exists for that email.';
                        //         break;
                        //       case 'invalid-email':
                        //         _errorMessage =
                        //             'The email address is not valid.';
                        //         break;
                        //       case 'weak-password':
                        //         _errorMessage =
                        //             'The password provided is too weak (min 6 chars).';
                        //         break;
                        //       case 'operation-not-allowed':
                        //         _errorMessage =
                        //             'Email/Password accounts are not enabled in Firebase.';
                        //         break;
                        //       default:
                        //         _errorMessage = e.message ??
                        //             'An error occurred during sign up.';
                        //     }
                        //   });
                        // } catch (e) {
                        //   setState(() {
                        //     _errorMessage =
                        //         'An unexpected error occurred. Please try again.';
                        //   });
                        // }
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF00C8B1),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12))),
                      child: Text(
                        'Create Account',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: Color(0xFFFFFFFF),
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
                        color: Color(0xFF7A93B5),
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
                          overlayColor: Colors.transparent,
                        ),
                        child: Text('Login',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: Color(0xFF00C8B1),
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
