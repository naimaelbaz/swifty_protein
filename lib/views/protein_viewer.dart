import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../models/ligand.dart';
import '../services/cif_parser.dart';

class ProteinViewer extends StatefulWidget {
  final String ligandId;
  const ProteinViewer({super.key, required this.ligandId});

  @override
  State<ProteinViewer> createState() => _ProteinViewerState();
}

class _ProteinViewerState extends State<ProteinViewer> {
  late final WebViewController _controller;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF121212))
      ..enableZoom(false)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) => Future.delayed(const Duration(milliseconds: 500), _loadLigand),
          onWebResourceError: (e) => setState(() {
            _error = 'WebView error';
            _loading = false;
          }),
        ),
      );
    _loadViewer();
  }

  Future<void> _loadViewer() async {
    try {
      final html = await rootBundle.loadString('assets/viewer.html');
      await _controller.loadHtmlString(html);
    } catch (e) {
      setState(() {
        _error = 'Failed to load viewer';
        _loading = false;
      });
    }
  }

  Future<void> _loadLigand() async {
    try {
      final ligand = await CifParser.parse(widget.ligandId);
      await _controller.runJavaScript('''
        window.renderLigand(${ligand.toRawJson()});
      ''');
      if (mounted) setState(() => _loading = false);
    } catch (e) {
      setState(() {
        _error = 'Failed to load ligand';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_loading) _buildLoading(),
          if (_error != null) _buildError(),
        ],
      ),
    );
  }

  Widget _buildLoading() => const Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircularProgressIndicator(color: Colors.blue),
        SizedBox(height: 16),
        Text('Loading molecule...', style: TextStyle(color: Colors.white70)),
      ],
    ),
  );

  Widget _buildError() => Center(
    child: Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.red.shade900,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 48),
          const SizedBox(height: 12),
          Text(_error!, textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 14)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              setState(() { _error = null; _loading = true; });
              _loadViewer();
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    ),
  );
}