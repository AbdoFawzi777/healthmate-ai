import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/history_service.dart';
import '../models/model_schema.dart';
import '../models/prediction_result.dart';
import '../models/model_metrics.dart';

class HealthProvider with ChangeNotifier {
  final ApiService apiService;
  final HistoryService historyService = HistoryService();

  Map<String, ModelSchema> _schemas = {};
  List<PredictionResult> _history = [];
  Map<String, ModelReport> _metrics = {};
  
  bool _isLoading = false;
  bool _isPredicting = false;
  String? _errorMessage;
  List<String>? _errorDetails;
  PredictionResult? _lastPrediction;

  Map<String, ModelSchema> get schemas => _schemas;
  List<PredictionResult> get history => _history;
  Map<String, ModelReport> get metrics => _metrics;
  bool get isLoading => _isLoading;
  bool get isPredicting => _isPredicting;
  String? get errorMessage => _errorMessage;
  List<String>? get errorDetails => _errorDetails;
  PredictionResult? get lastPrediction => _lastPrediction;

  HealthProvider({required this.apiService}) {
    init();
  }

  Future<void> init() async {
    await loadHistory();
  }

  void updateApiBaseUrl(String url) {
    apiService.updateBaseUrl(url);
    notifyListeners();
  }

  Future<bool> checkServerHealth() async {
    return await apiService.checkHealth();
  }

  Future<void> loadHistory() async {
    _history = await historyService.loadHistory();
    notifyListeners();
  }

  Future<ModelSchema?> getSchema(String modelId) async {
    if (_schemas.containsKey(modelId)) {
      return _schemas[modelId];
    }
    
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final schema = await apiService.fetchSchema(modelId);
      _schemas[modelId] = schema;
      _isLoading = false;
      notifyListeners();
      return schema;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<PredictionResult?> predictRisk({
    required String modelId,
    required Map<String, dynamic> inputs,
  }) async {
    _isPredicting = true;
    _errorMessage = null;
    _errorDetails = null;
    notifyListeners();

    try {
      final result = await apiService.predict(modelId, inputs);
      _lastPrediction = result;
      await historyService.savePrediction(result);
      await loadHistory(); // refresh history list
      _isPredicting = false;
      notifyListeners();
      return result;
    } on ApiException catch (e) {
      _isPredicting = false;
      _errorMessage = e.message;
      _errorDetails = e.details;
      notifyListeners();
      return null;
    } catch (e) {
      _isPredicting = false;
      final raw = e.toString();
      if (raw.contains('SocketException') || raw.contains('ClientException') || raw.contains('Connection refused')) {
        _errorMessage = 'Unable to connect to the HealthMate AI server. Please check that the API is running and verify the Server URL in Settings.';
      } else {
        _errorMessage = raw;
      }
      notifyListeners();
      return null;
    }
  }

  Future<void> loadMetrics() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _metrics = await apiService.fetchAllMetrics();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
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

  void clearErrors() {
    _errorMessage = null;
    _errorDetails = null;
    notifyListeners();
  }
}
