import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../constants/viewer_constants.dart';

class InteractionModeDialog extends StatefulWidget {
  final String currentMode;
  final ValueChanged<String> onModeSelected;

  const InteractionModeDialog({
    super.key,
    required this.currentMode,
    required this.onModeSelected,
  });

  static Future<void> show({
    required BuildContext context,
    required String currentMode,
    required ValueChanged<String> onModeSelected,
  }) {
    return showDialog<void>(
      context: context,
      builder: (context) => InteractionModeDialog(
        currentMode: currentMode,
        onModeSelected: onModeSelected,
      ),
    );
  }

  @override
  State<InteractionModeDialog> createState() => _InteractionModeDialogState();
}

class _InteractionModeDialogState extends State<InteractionModeDialog> {
  late String _tempMode;

  @override
  void initState() {
    super.initState();
    _tempMode = widget.currentMode;
  }

  void _selectMode(String mode) {
    setState(() => _tempMode = mode);
    widget.onModeSelected(mode);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF0E1829),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(11),
        side: BorderSide(
          color: const Color(0xFF1E2D46).withValues(alpha: 0.90),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Interaction Mode',
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Select how you interact with the model',
                      style: GoogleFonts.inter(
                        color: const Color(0xFF5A7090),
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    height: 26,
                    width: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFFFF).withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.close,
                      color: Color(0xFF5A7090),
                      size: 14,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _ModeOptionTile(
              title: 'Info Mode',
              subtitle: 'Tap atoms to inspect element data',
              icon: Icons.info_outline,
              accentColor: const Color(0xFF4B8EF5),
              isSelected: _tempMode == ViewerInteractionMode.infoMode,
              onTap: () => _selectMode(ViewerInteractionMode.infoMode),
            ),
            const SizedBox(height: 10),
            _ModeOptionTile(
              title: 'Measure Mode',
              subtitle: 'Tap two atoms for bond distance',
              icon: Icons.straighten,
              accentColor: const Color(0xFFF97316),
              isSelected: _tempMode == ViewerInteractionMode.measureMode,
              onTap: () => _selectMode(ViewerInteractionMode.measureMode),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeOptionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final bool isSelected;
  final VoidCallback onTap;

  const _ModeOptionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected
              ? accentColor.withValues(alpha: 0.09)
              : const Color(0xFFFFFFFF).withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: isSelected
                ? accentColor.withValues(alpha: 0.37)
                : Colors.white.withValues(alpha: 0.07),
          ),
        ),
        child: Row(
          children: [
            Container(
              height: 36,
              width: 36,
              padding: const EdgeInsets.all(8),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected
                    ? accentColor.withValues(alpha: 0.13)
                    : const Color(0xFFFFFFFF).withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected
                      ? accentColor.withValues(alpha: 0.31)
                      : Colors.white.withValues(alpha: 0.07),
                ),
              ),
              child: Icon(
                icon,
                color: isSelected ? accentColor : const Color(0xFF5A7090),
                size: 20,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      color: isSelected ? Colors.white : const Color(0xFF6A8098),
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(
                      color: const Color(0xFF5A7090),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? accentColor : Colors.white.withValues(alpha: 0.2),
                  width: 2,
                ),
              ),
              padding: const EdgeInsets.all(3),
              child: isSelected
                  ? Container(
                      decoration: BoxDecoration(
                        color: accentColor,
                        shape: BoxShape.circle,
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
