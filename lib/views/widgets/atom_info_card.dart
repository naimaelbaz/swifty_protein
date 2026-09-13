import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../constants/viewer_constants.dart';
import '../../models/atom.dart';
import '../../theme/app_colors.dart';

class AtomInfoCard extends StatelessWidget {
  final Atom atom;

  const AtomInfoCard({
    super.key,
    required this.atom,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final elementName = kAtomElementNames[atom.element] ?? 'Unknown';

    return Positioned(
      top: 16,
      right: 15,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: colors.surface,
          // color: const Color(0xFF0E1527),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFF4B8EF5).withValues(alpha: 0.40),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              atom.element,
              style: GoogleFonts.jetBrainsMono(
                color: const Color(0xFF4B8EF5),
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
            Text(
              elementName,
              style: GoogleFonts.jetBrainsMono(
                color: const Color(0xFF7A93B5),
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              "x: ${atom.x.toStringAsFixed(3)}",
              style: GoogleFonts.jetBrainsMono(
                color: const Color(0xFF364D6A),
                fontSize: 10,
              ),
            ),
            Text(
              "y: ${atom.y.toStringAsFixed(3)}",
              style: GoogleFonts.jetBrainsMono(
                color: const Color(0xFF364D6A),
                fontSize: 10,
              ),
            ),
            Text(
              "z: ${atom.z.toStringAsFixed(3)}",
              style: GoogleFonts.jetBrainsMono(
                color: const Color(0xFF364D6A),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
