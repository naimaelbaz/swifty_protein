import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'signup_screen.dart';
import 'search_screen.dart';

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
    return Scaffold(
        backgroundColor: const Color(0xFF030609),
        body: Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.topCenter,
              radius: 1.2,
              colors: [
                Color.fromARGB(255, 20, 33, 62),
                Color(0x00000000),
              ],
              stops: [0.0, 1.0],
            ),
          ),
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
                    ),
                  ),
                  Text('Swifty Protein · RCSB PDB',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: Color(0xFF7A93B5),
                        fontWeight: FontWeight.w400,
                      )),
                  const SizedBox(height: 32),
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
                                  width: 1), // teal on focus instead of purple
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
                  const SizedBox(height: 32),
                  if (_errorMessage != null)
                    Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        String email = _emailController.text;
                        String password = _passwordController.text;
                        try {
                          UserCredential userCredential = await FirebaseAuth
                              .instance
                              .signInWithEmailAndPassword(
                            email: email,
                            password: password,
                          );

                          // Login succeeded — navigate to the search screen
                          if (!mounted) return;
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const SearchScreen()),
                          );
                        } on FirebaseAuthException catch (e) {
                          setState(() {
                            _errorMessage = e.message;
                          });
                        }
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF00C8B1),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12))),
                      child: Text(
                        'Login',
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
                      const Text("Don't have an account?"),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const SignupScreen()),
                          );
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF00C8B1),
                          overlayColor: Colors.transparent,
                        ),
                        child: Text('Sign up',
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
        ));
  }
}
