import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/protein_viewer_controller.dart';
import '../theme/app_colors.dart';

class ProteinComparisonView extends StatefulWidget {
  final String ligandId1;
  final String ligandId2;

  const ProteinComparisonView({
    super.key,
    required this.ligandId1,
    required this.ligandId2,
  });

  @override
  State<ProteinComparisonView> createState() => _ProteinComparisonViewState();
}

class _ProteinComparisonViewState extends State<ProteinComparisonView> {
  late final ProteinViewerController _controller1;
  late final ProteinViewerController _controller2;

  @override
  void initState() {
    super.initState();
    _controller1 = ProteinViewerController(ligandId: widget.ligandId1);
    _controller2 = ProteinViewerController(ligandId: widget.ligandId2);
  }

  @override
  void dispose() {
    _controller1.dispose();
    _controller2.dispose();
    super.dispose();
  }

  Widget _buildLigandPanel({
    required ProteinViewerController controller,
    required String ligandId,
    required Color accentColor,
  }) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return Stack(
          children: [
            // 3D Viewer
            WebViewWidget(controller: controller.webViewController),

            // Loading state
            if (controller.isLoading)
              const Center(
                child: CircularProgressIndicator(color: Color(0xFF4B8EF5)),
              ),

            // Error state
            if (controller.errorMessage != null)
              Center(
                child: Text(
                  controller.errorMessage!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),

            // Ligand ID Badge Overlay
            Positioned(
              top: 12,
              left: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF060B18).withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: accentColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      ligandId,
                      style: GoogleFonts.jetBrainsMono(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;

    return Scaffold(
      backgroundColor: colors.background3d,
      appBar: AppBar(
        backgroundColor: colors.background3d,
        automaticallyImplyLeading: false,
        titleSpacing: 12,
        title: Row(
          children: [
            Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                color: colors.proteinAccent.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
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
            const SizedBox(width: 15),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Structure Comparison',
                  style: GoogleFonts.inter(
                    color: colors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${widget.ligandId1}  vs  ${widget.ligandId2}',
                  style: GoogleFonts.inter(
                    color: const Color(0xFF4B8EF5),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),

      body: Column(
        children: [
          Container(
            height: 1.0,
            margin: const EdgeInsets.symmetric(horizontal: 10),
            color: const Color(0xFF4B8EF5).withValues(alpha: 0.3),
          ),
          // Top Ligand Viewport
          Expanded(
            child: _buildLigandPanel(
              controller: _controller1,
              ligandId: widget.ligandId1,
              accentColor: const Color(0xFF4B8EF5),
            ),
          ),
          // Divider Line
          Container(
            height: 1.0,
            width: double.infinity,
            color: const Color(0xFF4B8EF5).withValues(alpha: 0.3),
          ),
          // Bottom Ligand Viewport
          Expanded(
            child: _buildLigandPanel(
              controller: _controller2,
              ligandId: widget.ligandId2,
              accentColor: const Color(0xFF00C8B1),
            ),
          ),
        ],
      ),
    );
  }
}
