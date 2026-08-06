import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

// Imports required for Flutter Web IFrame support
import 'dart:ui_web' as ui_web;
import 'dart:html' as html;

import '../models/ligand.dart';
import '../services/cif_parser.dart';

class ProteinViewer extends StatefulWidget {
  final String ligandId;
  const ProteinViewer({super.key, required this.ligandId});

  @override
  State<ProteinViewer> createState() => _ProteinViewerState();
}

class _ProteinViewerState extends State<ProteinViewer> {
  WebViewController? _mobileController;
  late final String _viewType;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _viewType = 'iframe-3dmol-${widget.ligandId}';

    if (kIsWeb) {
      _initWebIFrame();
    } else {
      _initMobileWebView();
    }
  }

  // --- WEB INITIALIZATION ---
  void _initWebIFrame() {
    // Register the IFrame element for Chrome/Web platform
    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
      final iframe = html.IFrameElement()
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.border = 'none'
        ..src = 'assets/assets/viewer.html';

      iframe.onLoad.listen((_) async {
        await _fetchAndSendLigandWeb(iframe);
      });

      return iframe;
    });

    setState(() => _isLoading = false);
  }

  Future<void> _fetchAndSendLigandWeb(html.IFrameElement iframe) async {
    try {
      final Ligand ligand = await CifParser.parse(widget.ligandId);
      
      // Send message to IFrame window on Web
      iframe.contentWindow?.postMessage(ligand.toRawJson(), '*');

      if (mounted) setState(() => _isLoading = false);
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Failed to load ligand ${widget.ligandId}';
        });
      }
    }
  }

  // --- MOBILE INITIALIZATION ---
  void _initMobileWebView() {
    _mobileController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadFlutterAsset('assets/viewer.html')
      ..setOnConsoleMessage((message) => debugPrint('JS Console: ${message.message}'))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) => _fetchAndSendLigandMobile(),
        ),
      );
  }

  Future<void> _fetchAndSendLigandMobile() async {
    try {
      final Ligand ligand = await CifParser.parse(widget.ligandId);
      final String safeJsonString = jsonEncode(ligand.toRawJson());
      
      await _mobileController?.runJavaScript('window.renderLigand($safeJsonString);');

      if (mounted) setState(() => _isLoading = false);
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Failed to load ligand ${widget.ligandId}';
        });
      }
    }
  }

  @override
Widget build(BuildContext context) {
  return Scaffold(
    body: Stack(
      children: [
        // Ensure webview fills the full available screen area
        Positioned.fill(
          child: kIsWeb
              ? HtmlElementView(viewType: _viewType)
              : WebViewWidget(controller: _mobileController!),
        ),
        if (_isLoading)
          const Center(child: CircularProgressIndicator()),
        if (_errorMessage != null)
          Center(
            child: Text(
              _errorMessage!,
              style: const TextStyle(color: Colors.red, fontSize: 16),
            ),
          ),
      ],
    ),
  );
}
}