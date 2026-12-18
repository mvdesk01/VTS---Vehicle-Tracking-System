import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TaskManager {
  static const MethodChannel _channel = MethodChannel('com.vts.gps/task_channel');

  static void setupTaskListener() {
    _channel.setMethodCallHandler((MethodCall call) async {
      if (call.method == 'taskRemoved') {
        // Handle the app being removed from recent tasks
        //print('App was removed from recent tasks');
      }
    });
  }
}
