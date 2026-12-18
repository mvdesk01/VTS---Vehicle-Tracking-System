import 'package:flutter/services.dart';

class BatteryOptimization {
  static const platform = MethodChannel('com.vts.gps/battery_optimization');

 /* static Future<bool> isBatteryOptimizationEnabled() async {
    try {
      //print("try..................: .");

      final bool isOptimized = await platform.invokeMethod('isBatteryOptimizationEnabled');
      return isOptimized;
    } on PlatformException catch (e) {
      //print("Failed to check battery optimization: '${e.message}'.");
      return false;
    }
  }
*/

  static Future<bool> isBackgroundRestricted() async {
    try {
      final bool isRestricted = await platform.invokeMethod('isBackgroundRestricted');
      return isRestricted;
    } on PlatformException catch (e) {
      //print("Failed to check background restriction: '${e.message}'.");
      return false;
    }
  }
}
