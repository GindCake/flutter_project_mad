import 'package:flutter/foundation.dart';

class Logger {
  static void log(String message) {
    if (kDebugMode) {
      print("🔵 [EcoRoute LOG] ${DateTime.now().toString().split('.').first}: $message");
    }
  }

  static void error(String message, dynamic error) {
    if (kDebugMode) {
      print("🔴 [EcoRoute ERROR] ${DateTime.now().toString().split('.').first}: $message -> $error");
    }
  }
}
