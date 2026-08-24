import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../views/login_screen.dart';
import '../views/signup_screen.dart';
import '../views/loader_screen.dart';
import '../theme/app_colors.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rotationController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(const AssetImage('assets/images/logo.png'), context);
    precacheImage(const AssetImage('assets/images/background.png'), context);
    precacheImage(
        const AssetImage('assets/images/backgroundLight.png'), context);
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundImage = isDark
        ? 'assets/images/background.png'
        : 'assets/images/backgroundLight.png';
    final RadialGradient centerGradient = 
        RadialGradient(
          center: Alignment.center,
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
      body: Stack(
        children: [
          SizedBox.expand(
            child: Container(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(backgroundImage),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),

          // Content on top
          MolecularLoader(
            primaryColor: colors.accent,
          ),
          Container(
            decoration: BoxDecoration(
              gradient: centerGradient,
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      RotationTransition(
                        turns: _rotationController,
                        child: Image.asset(
                          'assets/images/logo.png',
                          width: 200,
                          height: 120,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 50),
                      Text(
                        'Swifty Protein',
                        style: GoogleFonts.inter(
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'MOLECULAR BIOLOGY PLATFORM',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 11,
                          color: colors.textSecondary,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
