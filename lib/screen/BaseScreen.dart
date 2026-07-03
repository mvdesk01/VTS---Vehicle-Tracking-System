import 'package:flutter/material.dart';
import 'package:flutter_vts/screen/SessionManager.dart';


abstract class BaseScreen extends StatefulWidget {}

abstract class BaseScreenState<T extends BaseScreen> extends State<T> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance?.addObserver(this);
    sessionManager.startTimer(() {
      sessionManager.onLogout();
    });
  }

  @override
  void didChangeMetrics() {
    // Reset timer on screen activity
    sessionManager.resetTimer();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      sessionManager.resetTimer();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance?.removeObserver(this);
  //  sessionManager._inactivityTimer?.cancel();
    super.dispose();
  }
}
