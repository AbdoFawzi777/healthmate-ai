import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/model_metrics.dart';
import '../models/model_schema.dart';
import '../models/prediction_result.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final List<String>? details;

  ApiException(this.message, {this.statusCode, this.details});

  @override
  String toString() => message;
}

class ApiService {
  String baseUrl;
  final Duration timeout;
  final Duration wakeThreshold;

  ApiService({
    required this.baseUrl,
    this.timeout = const Duration(seconds: 75),
    this.wakeThreshold = const Duration(seconds: 4),
  });

  void updateBaseUrl(String newUrl) {
    baseUrl =
        newUrl.endsWith('/') ? newUrl.substring(0, newUrl.length - 1) : newUrl;
  }

  bool _isTransient(Object e) {
    if (e is TimeoutException || e is SocketException || e is http.ClientException) {
      return true;
    }
    if (e is ApiException && (e.statusCode == null || e.statusCode! >= 500)) {
      return true;
    }
    return false;
  }

  /// Runs [fn] with a 4s wake-up notification and one automatic retry on
  /// transient/timeout errors (never retrying 400 validation errors).
  Future<T> _withWakeRetry<T>(
    Future<T> Function() fn, {
    VoidCallback? onWaking,
  }) async {
    Timer? wakeTimer;
    if (onWaking != null) {
      wakeTimer = Timer(wakeThreshold, onWaking);
    }
    try {
      return await fn();
    } catch (e) {
      if (!_isTransient(e)) rethrow;
      onWaking?.call();
      return await fn();
    } finally {
      wakeTimer?.cancel();
    }
  }

  Future<bool> checkHealth({VoidCallback? onWaking}) async {
    try {
      return await _withWakeRetry(() async {
        final uri = Uri.parse('$baseUrl/health');
        final res = await http.get(uri).timeout(timeout);
        if (res.statusCode == 200) {
          final data = json.decode(res.body);
          return data['status'] == 'healthy' || data['status'] == 'ok';
        }
        if (res.statusCode >= 500) {
          throw ApiException('Server waking (${res.statusCode})',
              statusCode: res.statusCode);
        }
        return false;
      }, onWaking: onWaking);
    } catch (_) {
      return false;
    }
  }

  Future<ModelSchema> fetchSchema(String modelId,
      {VoidCallback? onWaking}) async {
    try {
      return await _withWakeRetry(() async {
        final uri = Uri.parse('$baseUrl/schema/$modelId');
        final res = await http.get(uri).timeout(timeout);

        if (res.statusCode == 200) {
          final data = json.decode(res.body);
          return ModelSchema.fromJson(data);
        } else {
          throw ApiException(
            'Failed to load schema for $modelId',
            statusCode: res.statusCode,
          );
        }
      }, onWaking: onWaking);
    } on TimeoutException {
      throw ApiException(
          'Connection timed out. Ensure the backend server is reachable at $baseUrl');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(
          'Unable to connect to HealthMate API ($baseUrl). Please check network and server status.');
    }
  }

  Future<Map<String, ModelReport>> fetchAllMetrics(
      {VoidCallback? onWaking}) async {
    try {
      return await _withWakeRetry(() async {
        final uri = Uri.parse('$baseUrl/models/metrics');
        final res = await http.get(uri).timeout(timeout);

        if (res.statusCode == 200) {
          final data = json.decode(res.body);
          final rawModels = data['models'] as Map<String, dynamic>? ?? {};
          final Map<String, ModelReport> reports = {};
          rawModels.forEach((k, v) {
            reports[k] = ModelReport.fromJson(v as Map<String, dynamic>);
          });
          return reports;
        } else {
          throw ApiException('Failed to retrieve model metrics',
              statusCode: res.statusCode);
        }
      }, onWaking: onWaking);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Error fetching metrics: $e');
    }
  }

  Future<PredictionResult> predict(
    String modelId,
    Map<String, dynamic> inputs, {
    VoidCallback? onWaking,
  }) async {
    try {
      return await _withWakeRetry(() async {
        final uri = Uri.parse('$baseUrl/predict/$modelId');
        final body = json.encode(inputs);
        final res = await http
            .post(
              uri,
              headers: {'Content-Type': 'application/json'},
              body: body,
            )
            .timeout(timeout);

        final data = json.decode(res.body);

        if (res.statusCode == 200) {
          return PredictionResult.fromJson(data, inputs: inputs);
        } else if (res.statusCode == 400) {
          List<String> details = [];
          if (data['details'] is List) {
            details =
                (data['details'] as List).map((d) => d.toString()).toList();
          }
          throw ApiException(
            data['error']?.toString() ?? 'Invalid input data',
            statusCode: 400,
            details: details,
          );
        } else {
          throw ApiException(
            data['error']?.toString() ??
                'Prediction service error (${res.statusCode})',
            statusCode: res.statusCode,
          );
        }
      }, onWaking: onWaking);
    } on TimeoutException {
      throw ApiException(
          'Prediction request timed out. The server may still be waking up.');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Prediction network error: $e');
    }
  }
}
