import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'signup_screen.dart';
import 'login_screen.dart';

class FingerprintScreen extends StatelessWidget {
  const FingerprintScreen({super.key});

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
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Swifty Protein · RCSB PDB',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: const Color(0xFF7A93B5),
                ),
              ),

              const SizedBox(height: 80),

              // Tappable fingerprint button
              GestureDetector(
                onTap: () {
                  // TODO: call local_auth biometric authenticate() here
                },
                child: Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    color: const Color(0x1F00C8B1),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF00C8B1),
                      width: 1.5,
                    ),
                  ),
                  child: const Icon(
                    Icons.fingerprint,
                    size: 57,
                    color: Color(0xFF00C8B1),
                  ),
                ),
              ),

              const SizedBox(height: 24),
              Text(
                'Touch to authenticate',
                style: GoogleFonts.inter(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Use your fingerprint to sign in',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: const Color(0xFF7A93B5),
                ),
              ),

              const SizedBox(height: 40),

              Row(
                children: [
                  Expanded(child: Divider(color: Color(0xFF1E2D46))),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      'OR',
                      style: TextStyle(color: Color(0xFF1E2D46), fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ),
                  Expanded(child: Divider(color: Color(0xFF1E2D46))),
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
                    side: BorderSide(color: Color(0xFF1E2D46)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child:  Text('Sign in with password', 
                  style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Color(0xFF7A93B5),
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
                    style: TextStyle(color: Color(0xFF364D6A)),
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
                      foregroundColor: const Color(0xFF00C8B1),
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