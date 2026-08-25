import 'package:flutter/material.dart';
import '../views/fingerprint_screen.dart';

class LifecycleGuard extends StatefulWidget {
  final Widget child;

  const LifecycleGuard({super.key, required this.child});

  @override
  State<LifecycleGuard> createState() => _LifecycleGuardState();
}

class _LifecycleGuardState extends State<LifecycleGuard>
    with WidgetsBindingObserver {
  bool _isFirstResume = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_isFirstResume) {
        // Skip the very first "resumed" event fired on cold start,
        // since the user hasn't left the app yet.
        _isFirstResume = false;
        return;
      }
      _forceReauthentication();
    }
  }

  void _forceReauthentication() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => const LifecycleGuard(child: FingerprintScreen()),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}