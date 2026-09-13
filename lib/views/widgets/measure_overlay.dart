import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../constants/viewer_constants.dart';
import '../../theme/app_colors.dart';

class MeasureOverlay extends StatelessWidget {
  final Map<String, dynamic>? lastMeasurement;
  final String? measureStepAtom;
  final VoidCallback onClear;

  const MeasureOverlay({
    super.key,
    required this.lastMeasurement,
    required this.measureStepAtom,
    required this.onClear,
  });

  String _getElementName(String? element) {
    if (element == null) return '';
    return kAtomElementNames[element] ?? element;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final hasMeasurement = lastMeasurement != null;
    final hasStepAtom = measureStepAtom != null;

    final String titleText;
    final String subtitleText;

    if (hasMeasurement) {
      final distance = lastMeasurement!['distance'];
      final atom1Id = lastMeasurement!['atom1Id'];
      final atom1Elem = _getElementName(lastMeasurement!['atom1']);
      final atom2Id = lastMeasurement!['atom2Id'];
      final atom2Elem = _getElementName(lastMeasurement!['atom2']);

      titleText = 'Distance: $distance Å';
      subtitleText = '$atom1Id ($atom1Elem) ⟷ $atom2Id ($atom2Elem)';
    } else if (hasStepAtom) {
      titleText = 'Atom $measureStepAtom selected';
      subtitleText = 'Now tap the second atom to calculate distance';
    } else {
      titleText = 'Measure Mode Active';
      subtitleText = 'Tap two atoms to measure distance between them';
    }

    return Positioned(
      top: 16,
      left: 16,
      right: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: colors.surface.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFFF97316).withValues(alpha: 0.4),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF97316).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.straighten,
                    color: Color(0xFFF97316),
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        titleText,
                        style: GoogleFonts.inter(
                          color: const Color(0xFFF97316),
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        subtitleText,
                        style: GoogleFonts.inter(
                          color: const Color(0xFF8A9DB8),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                if (hasMeasurement || hasStepAtom)
                  GestureDetector(
                    onTap: onClear,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colors.proteinAccent.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Clear',
                        style: GoogleFonts.inter(
                          color: colors.textPrimary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
