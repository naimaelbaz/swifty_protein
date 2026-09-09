import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../views/fingerprint_screen.dart';
import '../views/signup_screen.dart';

class LifecycleGuard extends StatefulWidget {
  final Widget child;

  const LifecycleGuard({super.key, required this.child});

  @override
  State<LifecycleGuard> createState() => _LifecycleGuardState();
}

class _LifecycleGuardState extends State<LifecycleGuard> {
  late final AppLifecycleListener _listener;
  bool _wasBackgrounded = false;
  bool _isFirstEvent = true;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(
      onHide: () => _wasBackgrounded = true,
      onPause: () => _wasBackgrounded = true,
      onShow: _handlePossibleReturn,
      onResume: _handlePossibleReturn,
    );
  }

  void _handlePossibleReturn() {
    if (_isFirstEvent) {
      _isFirstEvent = false;
      return;
    }
    if (_wasBackgrounded) {
      _wasBackgrounded = false;
      _forceReauthentication();
    }
  }

  Future<void> _forceReauthentication() async {
    final prefs = await SharedPreferences.getInstance();
    final hasLoggedInBefore = prefs.getBool('has_logged_in_before') ?? false;

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => hasLoggedInBefore
            ? const LifecycleGuard(child: FingerprintScreen())
            : const LifecycleGuard(child: SignupScreen()),
      ),
      (route) => false,
    );
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}