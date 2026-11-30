import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/prediction_result.dart';

class HistoryService {
  static const String _storageKey = 'healthmate_prediction_history';

  Future<List<PredictionResult>> loadHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<String>? jsonList = prefs.getStringList(_storageKey);
      if (jsonList == null || jsonList.isEmpty) {
        return [];
      }

      return jsonList
          .map((itemStr) => PredictionResult.fromJson(json.decode(itemStr)))
          .toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    } catch (_) {
      return [];
    }
  }

  Future<void> savePrediction(PredictionResult result) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final current = await loadHistory();
      current.insert(0, result);
      
      // Keep last 100 predictions to stay lightweight
      final trimmed = current.take(100).toList();
      final stringList = trimmed.map((item) => json.encode(item.toJson())).toList();
      await prefs.setStringList(_storageKey, stringList);
    } catch (_) {}
  }

  Future<void> clearHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_storageKey);
    } catch (_) {}
  }

  Future<void> deletePrediction(String id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final current = await loadHistory();
      current.removeWhere((item) => item.id == id);
      final stringList = current.map((item) => json.encode(item.toJson())).toList();
      await prefs.setStringList(_storageKey, stringList);
    } catch (_) {}
  }
}
