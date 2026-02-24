import 'package:flutter/services.dart';
import 'dart:io' show Platform;

class CleverTapBridge {
  // The channel name must be identical across Dart, Android (MainActivity), and iOS (AppDelegate).
  static const _platform = MethodChannel('com.example.flutter_hybrid/clevertap');

  static Future<void> forceReset() async {
// The MethodChannel routes the call to the correct native implementation automatically.
    try {
      await _platform.invokeMethod('forceReset');
      print("Successfully invoked native CleverTap force reset on ${Platform.operatingSystem}.");
    } on PlatformException catch (e) {
      print("Failed to invoke native force reset on ${Platform.operatingSystem}: '${e.message}'.");
    }
  }
}