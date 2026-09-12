import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_colors.dart';

class ViewerLoadingOverlay extends StatelessWidget {
  final String message;

  const ViewerLoadingOverlay({
    super.key,
    this.message = 'Loading molecule...',
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>();

    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
        decoration: BoxDecoration(
          color: (colors?.surface ?? const Color(0xFF0F1526)).withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: colors?.border ?? const Color(0xFF1E2D46),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
              color: colors?.accent ?? const Color(0xFF00C8B1),
              strokeWidth: 3,
            ),
            const SizedBox(height: 14),
            Text(
              message,
              style: GoogleFonts.inter(
                color: colors?.textSecondary ?? Colors.white70,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ViewerErrorOverlay extends StatelessWidget {
  final String errorMessage;
  final VoidCallback onRetry;

  const ViewerErrorOverlay({
    super.key,
    required this.errorMessage,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>();
    final isNetworkError = errorMessage.toLowerCase().contains('internet') ||
        errorMessage.toLowerCase().contains('network') ||
        errorMessage.toLowerCase().contains('connection');

    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        margin: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: colors?.surface ?? const Color(0xFF0F1526),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: colors?.border ?? const Color(0xFF1E2D46),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: (colors?.errorMsg ?? const Color(0xFFFF4668)).withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isNetworkError ? Icons.wifi_off_rounded : Icons.error_outline_rounded,
                color: colors?.errorMsg ?? const Color(0xFFFF4668),
                size: 28,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isNetworkError ? 'No Internet Connection' : 'Unable to Load Molecule',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                color: colors?.textPrimary ?? Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                color: colors?.textSecondary ?? const Color(0xFF7A93B5),
                fontSize: 12.5,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors?.accent ?? const Color(0xFF00C8B1),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
