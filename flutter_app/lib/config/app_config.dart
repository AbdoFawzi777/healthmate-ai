import 'package:flutter/foundation.dart';

class AppConfig {
  static const String appName = 'HealthMate AI';
  static const String disclaimer = 'This is not a medical diagnosis. Consult a doctor.';
  
  // Default URL depending on platform
  static String get defaultBaseUrl {
    if (kIsWeb) {
      return 'http://127.0.0.1:5000';
    }
    // Android emulator requires 10.0.2.2 to access host machine localhost
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5000';
    }
    return 'http://127.0.0.1:5000';
  }
}
