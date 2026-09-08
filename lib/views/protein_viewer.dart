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
  String _selectedMode = "info_mode";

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
                  height: 40,
                  width: 40,
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                      color: const Color(0xFF191E2A),
                      borderRadius: BorderRadius.circular(8)),
                  child: Icon(Icons.star_outline_rounded,
                      color: Colors.yellow.shade700, size: 24),
                ),
                const SizedBox(width: 8),
                Container(
                  height: 40,
                  width: 40,
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                      color: const Color(0xFF191E2A),
                      borderRadius: BorderRadius.circular(8)),
                  child:
                      Icon(Icons.share_outlined, color: Colors.white, size: 21),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) {
                        return StatefulBuilder(
                          builder: (context, setDialogState) {
                            return Dialog(
                              backgroundColor: const Color(0xFF0E1829),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(11),
                                  side: BorderSide(
                                      color: Color(0xFF1E2D46)
                                          .withValues(alpha: 0.90))),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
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
                                                    color: Color(0xFF5A7090),
                                                    fontSize: 10,
                                                  ),
                                                ),
                                              ]),
                                          GestureDetector(
                                            onTap: () =>
                                                Navigator.of(context).pop(),
                                            child: Container(
                                              height: 26,
                                              width: 26,
                                              alignment: Alignment.center,
                                              decoration: BoxDecoration(
                                                  color: const Color(0xFFFFFFFF)
                                                      .withValues(alpha: 0.06),
                                                  borderRadius:
                                                      BorderRadius.circular(8)),
                                              child: const Icon(Icons.close,
                                                  color: Color(0xFF5A7090),
                                                  size: 14),
                                            ),
                                          ),
                                        ]),
                                    const SizedBox(height: 10),
                                    GestureDetector(
                                      onTap: () {
                                        setState(
                                            () => _selectedMode = "info_mode");
                                        setDialogState(() {});
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(8),
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: _selectedMode == "info_mode" ?
                                          const Color(0xFF4B8EF5)
                                                      .withValues(alpha: 0.09) : 
                                          const Color(0xFFFFFFFF)
                                                      .withValues(alpha: 0.04),
                                          borderRadius:
                                              BorderRadius.circular(11),
                                          border: Border.all(
                                              color: _selectedMode ==
                                                      "info_mode"
                                                  ? const Color(0xFF4B8EF5)
                                                      .withValues(alpha: 0.37)
                                                  : Colors.white
                                                      .withValues(alpha: 0.07)),
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              height: 36,
                                              width: 36,
                                              padding: const EdgeInsets.all(8),
                                              alignment: Alignment.center,
                                              decoration: BoxDecoration(
                                                  color: _selectedMode == "info_mode" ?
                                          const Color(0xFF4B8EF5)
                                                      .withValues(alpha: 0.13) : 
                                          const Color(0xFFFFFFFF)
                                                      .withValues(alpha: 0.04),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  border: Border.all(
                                                      color: _selectedMode ==
                                                              "info_mode"
                                                          ? const Color(
                                                                  0xFF4B8EF5)
                                                              .withValues(
                                                                  alpha: 0.31)
                                                          : Colors.white
                                                              .withValues(
                                                                  alpha:
                                                                      0.07))),
                                              child: Icon(Icons.info_outline,
                                                  color: _selectedMode ==
                                                          "info_mode"
                                                      ? const Color(0xFF4C82FB)
                                                      : Color(0xFF5A7090),
                                                  size: 20),
                                            ),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      'Info Mode',
                                                      style: GoogleFonts.inter(
                                                        color: _selectedMode ==
                                                                "info_mode"
                                                            ? Colors.white
                                                            : const Color(
                                                                0xFF6A8098),
                                                        fontSize: 13,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                    Text(
                                                      'Tap atoms to inspect element data',
                                                      style: GoogleFonts.inter(
                                                        color: const Color(
                                                            0xFF5A7090),
                                                        fontSize: 11,
                                                      ),
                                                    ),
                                                  ]),
                                            ),
                                            Radio<String>(
                                              value: 'info_mode',
                                              groupValue: _selectedMode,
                                              activeColor:
                                                  const Color(0xFF4C82FB),
                                              fillColor: WidgetStateProperty
                                                  .resolveWith<Color>(
                                                      (Set<WidgetState>
                                                          states) {
                                                if (states.contains(
                                                    WidgetState.selected)) {
                                                  return const Color(
                                                      0xFF4C82FB);
                                                }
                                                return Colors.white
                                                    .withValues(alpha: 0.12);
                                              }),
                                              materialTapTargetSize:
                                                  MaterialTapTargetSize
                                                      .shrinkWrap,
                                              visualDensity:
                                                  VisualDensity.compact,
                                              onChanged: (value) {
                                                setState(() =>
                                                    _selectedMode = value!);
                                                setDialogState(() {});
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    GestureDetector(
                                      onTap: () {
                                        setState(() =>
                                            _selectedMode = "measure_mode");
                                        setDialogState(() {});
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(8),
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: _selectedMode == "measure_mode" ?
                                          const Color(0xFF4B8EF5)
                                                      .withValues(alpha: 0.09) : 
                                          const Color(0xFFFFFFFF)
                                                      .withValues(alpha: 0.04),
                                          borderRadius:
                                              BorderRadius.circular(11),
                                          border: Border.all(
                                              color: _selectedMode ==
                                                      "measure_mode"
                                                  ? const Color(0xFF4B8EF5)
                                                      .withValues(alpha: 0.37)
                                                  : Colors.white
                                                      .withValues(alpha: 0.07)),
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              height: 36,
                                              width: 36,
                                              padding: const EdgeInsets.all(8),
                                              alignment: Alignment.center,
                                              decoration: BoxDecoration(
                                                  color: _selectedMode == "measure_mode" ?
                                          const Color(0xFF4B8EF5)
                                                      .withValues(alpha: 0.13) : 
                                          const Color(0xFFFFFFFF)
                                                      .withValues(alpha: 0.04),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  border: Border.all(
                                                      color: _selectedMode ==
                                                              "measure_mode"
                                                          ? const Color(
                                                                  0xFF4B8EF5)
                                                              .withValues(
                                                                  alpha: 0.31)
                                                          : Colors.white
                                                              .withValues(
                                                                  alpha:
                                                                      0.07))),
                                              child: Icon(
                                                  Icons.straighten,
                                                  color: _selectedMode ==
                                                          "measure_mode"
                                                      ? const Color(0xFF4C82FB)
                                                      : Color(0xFF5A7090),
                                                  size: 20),
                                            ),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      'Measure Mode',
                                                      style: GoogleFonts.inter(
                                                        color: _selectedMode ==
                                                                "measure_mode"
                                                            ? Colors.white
                                                            : const Color(
                                                                0xFF6A8098),
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                    Text(
                                                      'Tap two atoms for bond distance',
                                                      style: GoogleFonts.inter(
                                                        color: const Color(
                                                            0xFF5A7090),
                                                        fontSize: 10,
                                                      ),
                                                    ),
                                                  ]),
                                            ),
                                            Radio<String>(
                                              value: 'measure_mode',
                                              groupValue: _selectedMode,
                                              activeColor:
                                                  const Color(0xFF4C82FB),
                                              fillColor: WidgetStateProperty
                                                  .resolveWith<Color>(
                                                      (Set<WidgetState>
                                                          states) {
                                                if (states.contains(
                                                    WidgetState.selected)) {
                                                  return const Color(
                                                      0xFF4C82FB);
                                                }
                                                return Colors.white
                                                    .withValues(alpha: 0.12);
                                              }),
                                              materialTapTargetSize:
                                                  MaterialTapTargetSize
                                                      .shrinkWrap,
                                              visualDensity:
                                                  VisualDensity.compact,
                                              onChanged: (value) {
                                                setState(() =>
                                                    _selectedMode = value!);
                                                setDialogState(() {});
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                  child: Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _selectedMode == 'info_mode'
                          ? const Color(0xFF4B8EF5).withValues(alpha: 0.2)
                          : const Color(0xFFFFFFFF).withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(
                          color: _selectedMode == 'info_mode'
                              ? const Color(0xFF4B8EF5).withValues(alpha: 0.55)
                              : Colors.white.withValues(alpha: 0.05)),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _selectedMode == 'info_mode'
                              ? Icons.info_outline
                              : Icons.grid_view,
                          size: 18,
                          color: _selectedMode == 'info_mode'
                              ? const Color(0xFF4B8EF5)
                              : const Color(0xFF5A7090),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _selectedMode == 'info_mode' ? 'Info' : 'Measure',
                          style: GoogleFonts.inter(
                            color: _selectedMode == 'info_mode'
                                ? const Color(0xFF4B8EF5)
                                : const Color(0xFF5A7090),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: const Color(0xFF4B8EF5), // Green online status color
                            shape: BoxShape.circle,
                            // border: Border.all(
                            //   color: Colors.white, // White outline to separate from background/avatar
                            //   width: 2.0,
    // ),
  ),
)
                      ],
                    ),
                  ),
                  // child: Container(
                  //   height: 40,
                  //   padding: const EdgeInsets.symmetric(horizontal: 10),
                  //   alignment: Alignment.center,
                  //   decoration: BoxDecoration(
                  //     color: const Color(0xFFFFFFFF).withValues(alpha: 0.08),
                  //     borderRadius: BorderRadius.circular(11),
                  //     border: Border.all(
                  //         color: Colors.white.withValues(alpha: 0.05)),
                  //   ),
                  //   child: Row(
                  //     children: [
                  //       const Icon(
                  //         Icons.grid_view,
                  //         size: 18,
                  //         color: Color(0xFF5A7090),
                  //       ),
                  //       const SizedBox(width: 4),
                  //       Text(
                  //         _selectedMode == 'info_mode' ? 'Info' : 'Measure',
                  //         style: GoogleFonts.inter(
                  //           color: const Color(0xFF5A7090),
                  //           fontSize: 12,
                  //           fontWeight: FontWeight.bold,
                  //         ),
                  //       ),
                  //     ],
                  //   ),
                  // ),
                ),
              ],
            ),
          ],
        ),
        backgroundColor: const Color(0xFF060b18),
        leading: Container(
          height: 40,
          width: 40,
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
