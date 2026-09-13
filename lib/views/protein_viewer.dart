import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../constants/viewer_constants.dart';
import '../controllers/protein_viewer_controller.dart';
import 'widgets/atom_info_card.dart';
import 'widgets/measure_overlay.dart';
import 'widgets/style_selector_bar.dart';
import 'widgets/viewer_app_bar.dart';
import 'widgets/viewer_state_overlay.dart';
import '../theme/app_colors.dart';

import '../services/share_export_service.dart';
import 'widgets/ligand_share_sheet.dart';
import '../services/favorites_service.dart';

class ProteinViewer extends StatefulWidget {
  final String ligandId;

  const ProteinViewer({super.key, required this.ligandId});

  @override
  State<ProteinViewer> createState() => _ProteinViewerState();
}

class _ProteinViewerState extends State<ProteinViewer> {
  late final ProteinViewerController _controller;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _controller = ProteinViewerController(ligandId: widget.ligandId);
    _loadFavoriteStatus();
  }

  Future<void> _loadFavoriteStatus() async {
    final isFav = await FavoritesService.isFavorite(widget.ligandId);
    if (mounted) {
      setState(() => _isFavorite = isFav);
    }
  }

  Future<void> _toggleFavorite() async {
    await FavoritesService.toggleFavorite(widget.ligandId);
    if (mounted) {
      setState(() => _isFavorite = !_isFavorite);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;

    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final isInfoMode =
            _controller.selectedMode == ViewerInteractionMode.infoMode;
        final isMeasureMode =
            _controller.selectedMode == ViewerInteractionMode.measureMode;

        return Scaffold(
          backgroundColor: colors.background3d,
          appBar: ViewerAppBar(
            ligandId: widget.ligandId,
            currentMode: _controller.selectedMode,
            onModeSelected: _controller.setInteractionMode,
            onShareTap: () {
              LigandShareSheet.show(
                context,
                widget.ligandId,
                (selectedFormat) async {
                  await LigandShareService.shareSingleFormat(
                    
                    ligandId: widget.ligandId,
                    format: selectedFormat,
                    captureImage: _controller.captureViewerImage,
                  );
                },
              );
            },
            isFavorite: _isFavorite,
            onFavoriteTap: _toggleFavorite,
          ),
          body: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: _controller.clearSelectedAtom,
            child: Stack(
              children: [
                WebViewWidget(controller: _controller.webViewController),
                if (_controller.isLoading) const ViewerLoadingOverlay(),
                if (_controller.errorMessage != null)
                  ViewerErrorOverlay(
                    errorMessage: _controller.errorMessage!,
                    onRetry: _controller.retry,
                  ),
                if (isInfoMode && _controller.selectedAtom != null)
                  AtomInfoCard(atom: _controller.selectedAtom!),
                if (isMeasureMode)
                  MeasureOverlay(
                    lastMeasurement: _controller.lastMeasurement,
                    measureStepAtom: _controller.measureStepAtom,
                    onClear: _controller.clearMeasurements,
                  ),
                StyleSelectorBar(
                  selectedStyle: _controller.selectedStyle,
                  onStyleSelected: _controller.setRenderStyle,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
