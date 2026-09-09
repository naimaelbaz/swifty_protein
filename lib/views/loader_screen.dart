import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:swifty_protain/views/signup_screen.dart';
import '../views/fingerprint_screen.dart';
import '../views/onboarding_screen.dart';
import '../services/lifecycle_guard.dart';

class MolecularLoader extends StatefulWidget {
  final Color primaryColor;

  const MolecularLoader({
    super.key,
    this.primaryColor = const Color(0xFF00C8B1),
  });

  @override
  State<MolecularLoader> createState() => _MolecularLoaderState();
}

class _MolecularLoaderState extends State<MolecularLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _navigateNext();
      }
    });

    _controller.forward();
  }

  Future<void> _navigateNext() async {
    final prefs = await SharedPreferences.getInstance();
    final hasSeenOnboarding = prefs.getBool('has_seen_onboarding') ?? false;
    final hasLoggedInBefore = prefs.getBool('has_logged_in_before') ?? false;


    if (!mounted) return;
    print('-----------------------------------------------------> ${hasLoggedInBefore}');
    Widget destination;
    if (hasSeenOnboarding && hasLoggedInBefore) {
      destination = const FingerprintScreen();
    }
    else if (hasSeenOnboarding && !hasLoggedInBefore){
      destination = const SignupScreen();
    }
    else {
      destination = const OnboardingScreen();
    }
    Navigator.of(context).pushReplacement(
    PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => destination,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
    ),
  );
}

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              height: 3,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                boxShadow: [
                  BoxShadow(
                    color: widget.primaryColor.withOpacity(0.5),
                    blurRadius: 5,
                    spreadRadius: 0.5,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: _controller.value,
                  backgroundColor: const Color(0xFF132238),
                  color: widget.primaryColor,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}