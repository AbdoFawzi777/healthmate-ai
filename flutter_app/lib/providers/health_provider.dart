import 'package:flutter/material.dart';
import '../models/model_schema.dart';
import '../models/prediction_result.dart';
import '../models/model_metrics.dart';
import '../services/api_service.dart';
import '../services/history_service.dart';

class HealthProvider with ChangeNotifier {
  ApiService apiService;
  final HistoryService historyService;

  final Map<String, ModelSchema> _schemas = {};
  Map<String, ModelReport> _metrics = {};
  List<PredictionResult> _history = [];
  PredictionResult? _lastPrediction;

  bool _isLoading = false;
  bool _isPredicting = false;
  bool _isWakingUp = false;
  String? _errorMessage;
  String? _technicalErrorDetails;
  List<String>? _errorDetails;

  HealthProvider({
    required this.apiService,
    HistoryService? historyService,
  }) : historyService = historyService ?? HistoryService();

  Map<String, ModelSchema> get schemas => _schemas;
  Map<String, ModelReport> get metrics => _metrics;
  List<PredictionResult> get history => _history;
  PredictionResult? get lastPrediction => _lastPrediction;

  bool get isLoading => _isLoading;
  bool get isPredicting => _isPredicting;
  bool get isWakingUp => _isWakingUp;
  String? get errorMessage => _errorMessage;
  String? get technicalErrorDetails => _technicalErrorDetails;
  List<String>? get errorDetails => _errorDetails;

  void updateApiBaseUrl(String newUrl) {
    if (apiService.baseUrl != newUrl) {
      apiService = ApiService(baseUrl: newUrl);
    }
  }

  void clearError() {
    _errorMessage = null;
    _technicalErrorDetails = null;
    _errorDetails = null;
    notifyListeners();
  }

  String _toFriendlyError(Object e) {
    final raw = e.toString();
    _technicalErrorDetails = raw;
    if (raw.contains('SocketException') ||
        raw.contains('ClientException') ||
        raw.contains('Connection refused') ||
        raw.contains('TimeoutException') ||
        raw.contains('Failed host lookup')) {
      return "Can't reach the server. Check your connection and try again.";
    }
    if (e is ApiException) {
      return e.message;
    }
    return 'Something went wrong. Please try again.';
  }

  Future<ModelSchema?> getSchema(String modelId) async {
    if (_schemas.containsKey(modelId)) {
      return _schemas[modelId];
    }

    _isLoading = true;
    _isWakingUp = false;
    _errorMessage = null;
    _technicalErrorDetails = null;
    _errorDetails = null;
    notifyListeners();

    try {
      final schema = await apiService.fetchSchema(
        modelId,
        onWaking: () {
          if (!_isWakingUp) {
            _isWakingUp = true;
            notifyListeners();
          }
        },
      );
      _schemas[modelId] = schema;
      _isLoading = false;
      _isWakingUp = false;
      notifyListeners();
      return schema;
    } catch (e) {
      _isLoading = false;
      _isWakingUp = false;
      _errorMessage = _toFriendlyError(e);
      notifyListeners();
      return null;
    }
  }

  Future<PredictionResult?> predictRisk({
    required String modelId,
    required Map<String, dynamic> inputs,
  }) async {
    _isPredicting = true;
    _isWakingUp = false;
    _errorMessage = null;
    _technicalErrorDetails = null;
    _errorDetails = null;
    notifyListeners();

    try {
      final result = await apiService.predict(
        modelId,
        inputs,
        onWaking: () {
          if (!_isWakingUp) {
            _isWakingUp = true;
            notifyListeners();
          }
        },
      );
      _lastPrediction = result;
      await historyService.savePrediction(result);
      await loadHistory();
      _isPredicting = false;
      _isWakingUp = false;
      notifyListeners();
      return result;
    } on ApiException catch (e) {
      _isPredicting = false;
      _isWakingUp = false;
      _errorMessage = _toFriendlyError(e);
      _errorDetails = e.details;
      notifyListeners();
      return null;
    } catch (e) {
      _isPredicting = false;
      _isWakingUp = false;
      _errorMessage = _toFriendlyError(e);
      notifyListeners();
      return null;
    }
  }

  Future<void> loadMetrics() async {
    _isLoading = true;
    _isWakingUp = false;
    _errorMessage = null;
    _technicalErrorDetails = null;
    notifyListeners();

    try {
      _metrics = await apiService.fetchAllMetrics(
        onWaking: () {
          if (!_isWakingUp) {
            _isWakingUp = true;
            notifyListeners();
          }
        },
      );
      _isLoading = false;
      _isWakingUp = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _isWakingUp = false;
      _errorMessage = _toFriendlyError(e);
      notifyListeners();
    }
  }

  Future<void> loadHistory() async {
    _history = await historyService.loadHistory();
    notifyListeners();
  }

  Future<void> clearHistory() async {
    await historyService.clearHistory();
    _history = [];
    notifyListeners();
  }

  Future<void> deleteHistoryItem(String id) async {
    await historyService.deletePrediction(id);
    _history.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  Future<void> restoreHistoryItem(PredictionResult item) async {
    await historyService.savePrediction(item);
    await loadHistory();
  }
}
