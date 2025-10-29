import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/calculation_history.dart';

class HistoryService {
  static const String _historyKey = 'calculation_history';
  static const int _maxHistoryItems = 100; // Maximum history items to keep

  // Save a new calculation to history
  Future<void> saveCalculation(CalculationHistory calculation) async {
    final prefs = await SharedPreferences.getInstance();
    List<CalculationHistory> history = await getHistory();

    // Add new calculation at the beginning
    history.insert(0, calculation);

    // Limit history size
    if (history.length > _maxHistoryItems) {
      history = history.sublist(0, _maxHistoryItems);
    }

    // Convert to JSON and save
    final jsonList = history.map((item) => item.toJson()).toList();
    await prefs.setString(_historyKey, jsonEncode(jsonList));
  }

  // Get all history items
  Future<List<CalculationHistory>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_historyKey);

    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList
          .map((json) => CalculationHistory.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      // If there's an error parsing, return empty list
      return [];
    }
  }

  // Get filtered history by calculator type
  Future<List<CalculationHistory>> getHistoryByType(String type) async {
    final history = await getHistory();
    return history.where((item) => item.calculatorType == type).toList();
  }

  // Clear all history
  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_historyKey);
  }

  // Delete a specific history item
  Future<void> deleteHistoryItem(CalculationHistory item) async {
    final prefs = await SharedPreferences.getInstance();
    List<CalculationHistory> history = await getHistory();

    history.removeWhere((h) =>
        h.timestamp == item.timestamp &&
        h.expression == item.expression &&
        h.result == item.result);

    final jsonList = history.map((item) => item.toJson()).toList();
    await prefs.setString(_historyKey, jsonEncode(jsonList));
  }

  // Get history statistics
  Future<Map<String, int>> getHistoryStats() async {
    final history = await getHistory();
    return {
      'total': history.length,
      'basic': history.where((item) => item.calculatorType == 'basic').length,
      'scientific': history.where((item) => item.calculatorType == 'scientific').length,
    };
  }
}
