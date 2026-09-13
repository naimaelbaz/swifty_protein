import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../constants/viewer_constants.dart';
import '../models/atom.dart';
import '../services/cif_parser.dart';

class ProteinViewerController extends ChangeNotifier {
  final String ligandId;

  late final WebViewController webViewController;

  bool _isLoading = true;
  String? _errorMessage;
  String _selectedMode = ViewerInteractionMode.infoMode;
  String _selectedStyle = 'ballStick';
  Atom? _selectedAtom;
  String? _measureStepAtom;
  Map<String, dynamic>? _lastMeasurement;
  bool _isDisposed = false;

  ProteinViewerController({required this.ligandId}) {
    _initWebViewController();
    _loadViewerHtml();
  }

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get selectedMode => _selectedMode;
  String get selectedStyle => _selectedStyle;
  Atom? get selectedAtom => _selectedAtom;
  String? get measureStepAtom => _measureStepAtom;
  Map<String, dynamic>? get lastMeasurement => _lastMeasurement;

  void _initWebViewController() {
    webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.transparent)
      ..enableZoom(false)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) => Future.delayed(
            const Duration(milliseconds: 500),
            _loadLigand,
          ),
          onWebResourceError: (error) {
            _errorMessage = 'WebView error: ${error.description}';
            _isLoading = false;
            _safeNotifyListeners();
          },
        ),
      )
      ..addJavaScriptChannel(
        'AtomClickChannel',
        onMessageReceived: (message) {
          _handleJavaScriptMessage(message.message);
        },
      );
  }

  void _handleJavaScriptMessage(String rawMessage) {
    try {
      final data = jsonDecode(rawMessage);
      if (data['background'] == true) {
        _selectedAtom = null;
        _measureStepAtom = null;
        _safeNotifyListeners();
        return;
      }

      if (data['type'] == 'measure_step') {
        _measureStepAtom = data['atom1Id'] ?? data['atom1'];
        _selectedAtom = null;
        _safeNotifyListeners();
        return;
      }

      if (data['type'] == 'measurement' || data['measurement'] == true) {
        _lastMeasurement = data;
        _measureStepAtom = null;
        _selectedAtom = null;
        _safeNotifyListeners();
        return;
      }

      if (data['type'] == 'measure_cancelled') {
        _measureStepAtom = null;
        _safeNotifyListeners();
        return;
      }

      _selectedAtom = Atom.fromJson(data);
      _lastMeasurement = null;
      _measureStepAtom = null;
      _safeNotifyListeners();
    } catch (_) {
      // Ignore invalid JSON payloads from JS channel
    }
  }

  Future<void> _loadViewerHtml() async {
    try {
      final html = await rootBundle.loadString('assets/viewer.html');
      await webViewController.loadHtmlString(html);
    } catch (e) {
      _errorMessage = 'Failed to load viewer';
      _isLoading = false;
      _safeNotifyListeners();
    }
  }

  Future<void> _loadLigand() async {
    try {
      final ligand = await CifParser.parse(ligandId);
      await webViewController.runJavaScript('''
        window.renderLigand(${ligand.toRawJson()});
      ''');
      _isLoading = false;
      _safeNotifyListeners();
    } on CifFetchException catch (e) {
      _errorMessage = e.message;
      _isLoading = false;
      _safeNotifyListeners();
    } catch (e) {
      final err = e.toString();
      if (err.contains('SocketException') ||
          err.contains('ClientException') ||
          err.contains('Failed host lookup')) {
        _errorMessage =
            'No internet connection.\nPlease check your network settings and try again.';
      } else {
        _errorMessage = 'Unable to load molecule "$ligandId".\nPlease try again.';
      }
      _isLoading = false;
      _safeNotifyListeners();
    }
  }

  void setRenderStyle(String styleKey) {
    _selectedStyle = styleKey;
    _safeNotifyListeners();
    webViewController.runJavaScript("window.setRenderStyle('$styleKey')");
  }

  void setInteractionMode(String mode) {
    _selectedMode = mode;
    _selectedAtom = null;
    _measureStepAtom = null;
    _lastMeasurement = null;
    _safeNotifyListeners();
    webViewController.runJavaScript("window.setInteractionMode('$mode');");
  }

  void clearMeasurements() {
    _measureStepAtom = null;
    _lastMeasurement = null;
    _safeNotifyListeners();
    webViewController.runJavaScript("window.clearMeasurements();");
  }

  void clearSelectedAtom() {
    if (_selectedAtom != null) {
      _selectedAtom = null;
      _safeNotifyListeners();
    }
  }

  void retry() {
    _errorMessage = null;
    _isLoading = true;
    _safeNotifyListeners();
    _loadViewerHtml();
  }

  void _safeNotifyListeners() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  /// Captures a Base64 image snapshot
  Future<String?> captureViewerImage() async {
    try {
      final result = await webViewController.runJavaScriptReturningResult(
        "window.viewer ? window.viewer.pngURI() : ''",
      );

      if (result is String) {
        String base64Image = result.trim();
        if (base64Image.startsWith('"') && base64Image.endsWith('"')) {
          base64Image = base64Image.substring(1, base64Image.length - 1);
        }
        return base64Image.isNotEmpty ? base64Image : null;
      }
      return null;
    } catch (e) {
      debugPrint('Failed to capture viewer image: $e');
      return null;
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
