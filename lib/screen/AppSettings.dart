import 'package:flutter/services.dart';

class AppSettings {
  static const platform = MethodChannel('com.vts.gps/app_settings');

  static Future<void> openBatteryUsageSettings() async {
    try {
      await platform.invokeMethod('openBatteryUsageSettings');
    } on PlatformException catch (e) {
      //print("Failed to open battery usage settings: '${e.message}'.");
    }
  }
}
