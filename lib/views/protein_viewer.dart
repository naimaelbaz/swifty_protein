// import 'dart:nativewrappers/_internal/vm/lib/ffi_patch.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:swifty_protain/models/Atom.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../services/cif_parser.dart';

import 'package:google_fonts/google_fonts.dart';
import 'dart:convert';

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
  String _selectedMode = "Info Mode";

  String _selectedStyle = 'ballStick';
  Atom? _selectedAtom;

  final Map<String, String> _styles = const {
    'ballStick': 'Ball·Stick',
    'sphere': 'Space-Fill',
    'line': 'Wireframe',
    'stick': 'Stick',
  };

  final Map<String, String> _atomStyles = const {
    'N': 'Nitrogen',
    'C': 'Carbon',
    'O': 'Oxygen',
    'S': 'Sulfur',
    'H': 'Hydrogen',
    'P': 'Phosphorus',
    'F': 'Fluorine',
    'Cl': 'Chlorine',
    'Br': 'Bromine',
    'I': 'Iodine',
    'FE': 'Iron',
    'ZN': 'Zinc',
  };

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF121212))
      ..enableZoom(false)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) =>
              Future.delayed(const Duration(milliseconds: 500), _loadLigand),
          onWebResourceError: (e) => setState(() {
            _error = 'WebView error';
            _loading = false;
          }),
        ),
      )
      ..addJavaScriptChannel(
        'AtomClickChannel',
        onMessageReceived: (message) {
          final data = jsonDecode(message.message);
          if (!mounted) return;
          if (data['background'] == true) {
            setState(() {
              _selectedAtom = null;
            });
            return;
          } else {
            setState(() {
              _selectedAtom = Atom.fromJson(data);
            });
          }
        },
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

  void _onStyleSelected(String styleKey) {
    setState(() => _selectedStyle = styleKey);
    _controller.runJavaScript("window.setRenderStyle('$styleKey')");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${widget.ligandId}',
                style: GoogleFonts.inter(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 17)),
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                      color: const Color(0xFF191E2A),
                      borderRadius: BorderRadius.circular(8)),
                  child: Icon(Icons.star_outline_rounded,
                      color: Colors.yellow.shade700, size: 25),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                      color: const Color(0xFF191E2A),
                      borderRadius: BorderRadius.circular(8)),
                  child:
                      Icon(Icons.share_outlined, color: Colors.white, size: 25),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                      color: const Color(0xFF191E2A),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                      ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.grid_view,
                        size: 20,
                        color: Color(0xFF5A7090),
                      ),
                      const SizedBox(width: 4),
                      Text('Mode',
                          style: GoogleFonts.inter(
                              color: Color(0xFF5A7090), fontSize: 14,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                )

                // MenuAnchor(
                //   style: MenuStyle(),
                //   builder: (BuildContext context, MenuController controller,
                //       Widget? child) {
                //     return IconButton(
                //       onPressed: () {
                //         if (controller.isOpen) {
                //           controller.close();
                //         } else {
                //           controller.open();
                //         }
                //       },
                //       icon: const Icon(Icons.more_vert_rounded),
                //       tooltip: 'Show menu',
                //     );
                //   },
                //   menuChildren: [
                //     MenuItemButton(
                //       onPressed: () {
                //         setState(() {
                //           _selectedMode = 'Info Mode';
                //         });
                //       },
                //       child: Row(
                //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //         children: [
                //           Text('Info Mode'),
                //           const SizedBox(width: 8),
                //           if (_selectedMode == "Info Mode") Icon(Icons.check),
                //         ],
                //       ),
                //     ),
                //     MenuItemButton(
                //       onPressed: () {
                //         setState(() {
                //           _selectedMode = 'Measure Mode';
                //         });
                //       },
                //       child: Row(
                //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //         children: [
                //           Text('Measure Mode'),
                //           const SizedBox(width: 8),
                //           if (_selectedMode == "Measure Mode")
                //             Icon(Icons.check),
                //         ],
                //       ),
                //     ),
                //   ],
                // ),
              ],
            ),
          ],
        ),
        backgroundColor: const Color(0xFF060b18),
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF191E2A),
            borderRadius: BorderRadius.circular(8),
            // border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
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
      ),
      body: GestureDetector(
        behavior:
            HitTestBehavior.translucent, // detects taps even on "empty" space
        onTap: () {
          if (_selectedAtom != null) {
            setState(() {
              _selectedAtom = null;
            });
          }
        },
        child: Stack(
          children: [
            WebViewWidget(controller: _controller),
            if (_loading) _buildLoading(),
            if (_error != null) _buildError(),
            if (_selectedAtom != null) _buildAtomInfo(),
            Positioned(
              left: 16,
              // right: 16,
              bottom: 1,
              child: SafeArea(
                child: Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF121620),
                    borderRadius: BorderRadius.circular(16),
                    border:
                        Border.all(color: Colors.white.withValues(alpha: 0.08)),
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: _styles.entries.map((entry) {
                        final isSelected = _selectedStyle == entry.key;
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: GestureDetector(
                            onTap: () => _onStyleSelected(entry.key),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              curve: Curves.easeInOut,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFF16B294)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                entry.value,
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : const Color(0xFF8A94A6),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAtomInfo() {
    return Positioned(
        top: 16,
        right: 15,
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF0E1527),
            borderRadius: BorderRadius.circular(12),
            border:
                Border.all(color: Color(0xFF4B8EF5).withValues(alpha: 0.40)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("${_selectedAtom?.element}",
                  style: GoogleFonts.jetBrainsMono(
                      color: Color(0xFF4B8EF5),
                      fontWeight: FontWeight.bold,
                      fontSize: 17)),
              Text("${_atomStyles[_selectedAtom?.element ?? ''] ?? 'Unknown'}",
                  style: GoogleFonts.jetBrainsMono(
                      color: Color(0xFF7A93B5), fontSize: 11)),
              const SizedBox(height: 7),
              Text("x: ${_selectedAtom?.x ?? 0}",
                  style: GoogleFonts.jetBrainsMono(
                      color: Color(0xFF364D6A), fontSize: 10)),
              Text("y: ${_selectedAtom?.y ?? 0}",
                  style: GoogleFonts.jetBrainsMono(
                      color: Color(0xFF364D6A), fontSize: 10)),
              Text("z: ${_selectedAtom?.z ?? 0}",
                  style: GoogleFonts.jetBrainsMono(
                      color: Color(0xFF364D6A), fontSize: 10)),
            ],
          ),
        ));
  }

  Widget _buildLoading() => const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Colors.blue),
            SizedBox(height: 16),
            Text('Loading molecule...',
                style: TextStyle(color: Colors.white70)),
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
              Text(_error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 14)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _error = null;
                    _loading = true;
                  });
                  _loadViewer();
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
}
