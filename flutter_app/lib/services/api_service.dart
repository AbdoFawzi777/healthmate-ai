import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import '../models/model_schema.dart';
import '../models/prediction_result.dart';
import '../models/model_metrics.dart';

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

  ApiService({
    required this.baseUrl,
    this.timeout = const Duration(seconds: 10),
  });

  void updateBaseUrl(String newUrl) {
    baseUrl = newUrl.endsWith('/') ? newUrl.substring(0, newUrl.length - 1) : newUrl;
  }

  Future<bool> checkHealth() async {
    try {
      final uri = Uri.parse('$baseUrl/health');
      final res = await http.get(uri).timeout(timeout);
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        return data['status'] == 'healthy';
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<ModelSchema> fetchSchema(String modelId) async {
    try {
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
    } on TimeoutException {
      throw ApiException('Connection timed out. Ensure the backend server is reachable at $baseUrl');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Unable to connect to HealthMate API ($baseUrl). Please check network and server status.');
    }
  }

  Future<Map<String, ModelReport>> fetchAllMetrics() async {
    try {
      final uri = Uri.parse('$baseUrl/models/metrics');
      final res = await http.get(uri).timeout(timeout);

      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        final rawModels = data['models'] as Map<String, dynamic>? ?? {};
        Map<String, ModelReport> reports = {};
        rawModels.forEach((k, v) {
          reports[k] = ModelReport.fromJson(v as Map<String, dynamic>);
        });
        return reports;
      } else {
        throw ApiException('Failed to retrieve model metrics', statusCode: res.statusCode);
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Error fetching metrics: $e');
    }
  }

  Future<PredictionResult> predict(String modelId, Map<String, dynamic> inputs) async {
    try {
      final uri = Uri.parse('$baseUrl/predict/$modelId');
      final body = json.encode(inputs);
      final res = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: body,
      ).timeout(timeout);

      final data = json.decode(res.body);

      if (res.statusCode == 200) {
        return PredictionResult.fromJson(data, inputs: inputs);
      } else if (res.statusCode == 400) {
        List<String> details = [];
        if (data['details'] is List) {
          details = (data['details'] as List).map((d) => d.toString()).toList();
        }
        throw ApiException(
          data['error']?.toString() ?? 'Invalid input data',
          statusCode: 400,
          details: details,
        );
      } else {
        throw ApiException(
          data['error']?.toString() ?? 'Prediction service error (${res.statusCode})',
          statusCode: res.statusCode,
        );
      }
    } on TimeoutException {
      throw ApiException('Inference request timed out. Please check server responsiveness.');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Failed to complete risk prediction: $e');
    }
  }
}
