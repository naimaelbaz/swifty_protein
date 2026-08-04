// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:webview_flutter/webview_flutter.dart';

// // Imports required for Flutter Web iframe handling
// import 'dart:ui_web' as ui;
// import 'package:web/web.dart' as web;

// class ProteinViewer extends StatefulWidget {
//   const ProteinViewer({super.key});

//   @override
//   State<ProteinViewer> createState() => _ProteinViewerState();
// }

// class _ProteinViewerState extends State<ProteinViewer> {
//   WebViewController? _mobileController;

//   @override
//   void initState() {
//     super.initState();

//     if (kIsWeb) {
//       // Register an HTML iframe for Web/Chrome targets
//       ui.platformViewRegistry.registerViewFactory(
//         '3dmol-iframe',
//         (int viewId) {
//           final iframe = web.HTMLIFrameElement()
//             ..src = 'assets/assets/viewer.html' // Flutter Web assets path
//             ..style.border = 'none'
//             ..style.width = '100%'
//             ..style.height = '100%';
//           return iframe;
//         },
//       );
//     } else {
//       // Initialize webview_flutter for Android / iOS mobile platforms
//       _mobileController = WebViewController()
//         ..setJavaScriptMode(JavaScriptMode.unrestricted)
//         ..loadFlutterAsset("assets/viewer.html");
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Protein Viewer'),
//       ),
//       body: kIsWeb
//           ? const HtmlElementView(viewType: '3dmol-iframe')
//           : WebViewWidget(controller: _mobileController!),
//     );
//   }
// }

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:webview_flutter/webview_flutter.dart';

// Web imports
import 'dart:js_interop';
import 'dart:ui_web' as ui;
import 'package:web/web.dart' as web;

class ProteinViewer extends StatefulWidget {
  final String ligandId; // e.g., "HEM" or "ATP"

  const ProteinViewer({super.key, this.ligandId = "HEM"});

  @override
  State<ProteinViewer> createState() => _ProteinViewerState();
}

class _ProteinViewerState extends State<ProteinViewer> {
  WebViewController? _mobileController;
  web.HTMLIFrameElement? _webIframe;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchAndRenderLigand();
  }

  Future<void> _fetchAndRenderLigand() async {
    try {
      // 1. Use direct 'view' endpoint to avoid HTTP redirects
      final url = Uri.parse(
          'https://files.rcsb.org/ligands/view/${widget.ligandId.toUpperCase()}.cif');

      final response = await http.get(url);

      if (response.statusCode != 200) {
        throw Exception(
            "Ligand ${widget.ligandId} not found (HTTP ${response.statusCode})");
      }

      final cifData = response.body;

      // Validate that we received CIF text and not an HTML response page
      if (cifData.trim().startsWith('<!DOCTYPE') ||
          cifData.trim().startsWith('<html')) {
        throw Exception("Invalid CIF response received from RCSB.");
      }

      // 2. Platform-specific rendering
      if (kIsWeb) {
        ui.platformViewRegistry.registerViewFactory(
          '3dmol-iframe',
          (int viewId) {
            _webIframe = web.HTMLIFrameElement()
              ..src = 'assets/assets/viewer.html'
              ..style.border = 'none'
              ..style.width = '100%'
              ..style.height = '100%';

            // Send raw cifData once iframe loads
            _webIframe?.onLoad.listen((_) {
              _injectCifToWeb(_webIframe!, cifData);
            });

            return _webIframe!;
          },
        );
      } else {
        _mobileController = WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..setNavigationDelegate(
            NavigationDelegate(
              onPageFinished: (_) {
                _mobileController?.runJavaScript(
                  'window.renderCifData(${_escapeJsString(cifData)});',
                );
              },
            ),
          )
          ..loadFlutterAsset("assets/viewer.html");
      }

      setState(() => _isLoading = false);
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  void _injectCifToWeb(web.HTMLIFrameElement iframe, String cifData) {
    // Send raw CIF text string directly
    iframe.contentWindow?.postMessage(cifData.toJS, '*'.toJS);
  }

  String _escapeJsString(String text) {
    return '`' + text.replaceAll('`', '\\`').replaceAll(r'$', r'\$') + '`';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Ligand: ${widget.ligandId}')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Text(_errorMessage!,
                      style: const TextStyle(color: Colors.red)))
              : kIsWeb
                  ? const HtmlElementView(viewType: '3dmol-iframe')
                  : WebViewWidget(controller: _mobileController!),
    );
  }
}
