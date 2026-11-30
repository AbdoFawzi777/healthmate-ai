import 'package:flutter/foundation.dart';

class AppConfig {
  static const String appName = 'HealthMate AI';
  static const String disclaimer =
      'This is not a medical diagnosis. Consult a doctor.';

  static const String _dartDefineBaseUrl =
      String.fromEnvironment('API_BASE_URL');

  /// Production cloud API endpoint (PythonAnywhere HTTPS).
  static const String productionBaseUrl =
      'https://abdofawzi.pythonanywhere.com';

  /// Default URL: uses `--dart-define=API_BASE_URL=...` when provided,
  /// otherwise uses [productionBaseUrl].
  static String get defaultBaseUrl {
    final defined = _dartDefineBaseUrl.trim();
    if (defined.isNotEmpty) {
      return defined.endsWith('/')
          ? defined.substring(0, defined.length - 1)
          : defined;
    }
    if (kIsWeb) {
      return productionBaseUrl;
    }
    return productionBaseUrl;
  }
}
