import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../constants/viewer_constants.dart';
import 'interaction_mode_dialog.dart';
import '../../theme/app_colors.dart';

class ViewerAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String ligandId;
  final String currentMode;
  final ValueChanged<String> onModeSelected;
  final VoidCallback? onFavoriteTap;
  final bool isFavorite;
  final VoidCallback? onShareTap;

  const ViewerAppBar({
    super.key,
    required this.ligandId,
    required this.currentMode,
    required this.onModeSelected,
    this.onFavoriteTap,
    required this.isFavorite,
    this.onShareTap,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final isInfoMode = currentMode == ViewerInteractionMode.infoMode;
    final modeColor = isInfoMode ? const Color(0xFF4B8EF5) : const Color(0xFFF97316);

    return AppBar(
      backgroundColor: colors.background3d,
      leading: Container(
        height: 40,
        width: 40,
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: colors.proteinAccent.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(11),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => Navigator.of(context).pop(),
          child: const Padding(
            padding: EdgeInsets.all(6),
            child: Icon(Icons.arrow_back_ios_rounded, size: 18),
          ),
        ),
      ),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            ligandId,
            style: GoogleFonts.inter(
              color: colors.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
          Row(
            children: [
              _AppBarIconButton(
                icon: isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
                iconColor: isFavorite ? Color(0xFFEF9F27) : colors.secondary,
                iconSize: 24,
                onTap: onFavoriteTap,
              ),
              const SizedBox(width: 8),
              _AppBarIconButton(
                icon: Icons.share_outlined,
                iconColor: colors.proteinAccent,
                iconSize: 21,
                onTap: onShareTap,
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => InteractionModeDialog.show(
                  context: context,
                  currentMode: currentMode,
                  onModeSelected: onModeSelected,
                ),
                child: Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: modeColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(color: modeColor.withValues(alpha: 0.55)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isInfoMode ? Icons.info_outline : Icons.straighten,
                        size: 18,
                        color: modeColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isInfoMode ? 'Info' : 'Measure',
                        style: GoogleFonts.inter(
                          color: modeColor,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: modeColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AppBarIconButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final double iconSize;
  final VoidCallback? onTap;

  const _AppBarIconButton({
    required this.icon,
    required this.iconColor,
    required this.iconSize,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 40,
        width: 40,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: colors.proteinAccent.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(icon, color: iconColor, size: iconSize),
      ),
    );
  }
}
