import 'package:flutter/foundation.dart';

class AppConfig {
  static const String appName = 'HealthMate AI';
  static const String disclaimer =
      'This is not a medical diagnosis. Consult a doctor.';

  static const String _dartDefineBaseUrl =
      String.fromEnvironment('API_BASE_URL');

  /// Default URL: uses `--dart-define=API_BASE_URL=...` when provided,
  /// otherwise falls back to the local development default.
  static String get defaultBaseUrl {
    final defined = _dartDefineBaseUrl.trim();
    if (defined.isNotEmpty) {
      return defined.endsWith('/')
          ? defined.substring(0, defined.length - 1)
          : defined;
    }
    if (kIsWeb) {
      return 'http://127.0.0.1:5000';
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5000';
    }
    return 'http://127.0.0.1:5000';
  }
}
