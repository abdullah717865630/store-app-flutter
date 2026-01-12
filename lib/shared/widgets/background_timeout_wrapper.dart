import 'dart:async';
import 'package:flutter/material.dart';

class BackgroundTimeoutWrapper extends StatefulWidget {
  final Widget child;
  final Duration backgroundTimeout;
  final Future<void> Function() onTimeout;

  const BackgroundTimeoutWrapper({
    super.key,
    required this.child,
    required this.backgroundTimeout,
    required this.onTimeout,
  });

  @override
  State<BackgroundTimeoutWrapper> createState() =>
      _BackgroundTimeoutWrapperState();
}

class _BackgroundTimeoutWrapperState extends State<BackgroundTimeoutWrapper>
    with WidgetsBindingObserver {
  Timer? _timer;

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer(widget.backgroundTimeout, () async {
      await widget.onTimeout();
    });
  }

  void _cancelTimer() {
    _timer?.cancel();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cancelTimer();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      _startTimer(); // التطبيق في الخلفية
    } else if (state == AppLifecycleState.resumed) {
      _cancelTimer(); // رجع قبل انتهاء المدة
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
