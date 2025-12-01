import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/calculation_result.dart';

/// Provider for managing calculation history and state
class CalculationProvider with ChangeNotifier {
  static const String _historyKey = 'calculation_history';
  static const int _maxHistoryItems = 50;

  List<CalculationResult> _history = [];
  bool _isLoading = false;

  List<CalculationResult> get history => _history;
  bool get isLoading => _isLoading;

  /// Get recent calculations (last 10)
  List<CalculationResult> get recentCalculations {
    return _history.take(10).toList();
  }

  /// Get calculations by type
  List<CalculationResult> getCalculationsByType(String type) {
    return _history.where((c) => c.calculatorType == type).toList();
  }

  /// Initialize and load history from local storage
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = prefs.getString(_historyKey);

      if (historyJson != null) {
        final List<dynamic> decoded = jsonDecode(historyJson);
        _history = decoded
            .map((item) => CalculationResult.fromJson(item as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error loading calculation history: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Add new calculation to history
  Future<void> addCalculation(CalculationResult result) async {
    _history.insert(0, result);

    // Keep only the most recent items
    if (_history.length > _maxHistoryItems) {
      _history = _history.take(_maxHistoryItems).toList();
    }

    await _saveHistory();
    notifyListeners();
  }

  /// Delete calculation from history
  Future<void> deleteCalculation(String id) async {
    _history.removeWhere((c) => c.id == id);
    await _saveHistory();
    notifyListeners();
  }

  /// Clear all history
  Future<void> clearHistory() async {
    _history.clear();
    await _saveHistory();
    notifyListeners();
  }

  /// Save history to local storage
  Future<void> _saveHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = jsonEncode(_history.map((c) => c.toJson()).toList());
      await prefs.setString(_historyKey, historyJson);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error saving calculation history: $e');
      }
    }
  }

  /// Export history as CSV string
  String exportHistoryAsCSV() {
    final buffer = StringBuffer();
    buffer.writeln('Date,Calculator Type,Inputs,Outputs');

    for (final calc in _history) {
      final date = calc.timestamp.toIso8601String();
      final type = calc.calculatorType;
      final inputs = calc.inputs.entries.map((e) => '${e.key}=${e.value}').join('; ');
      final outputs = calc.outputs.entries
          .where((e) => e.key != 'success' && e.key != 'formula')
          .map((e) => '${e.key}=${e.value}')
          .join('; ');

      buffer.writeln('"$date","$type","$inputs","$outputs"');
    }

    return buffer.toString();
  }

  /// Get statistics
  Map<String, dynamic> getStatistics() {
    final typeCount = <String, int>{};
    for (final calc in _history) {
      typeCount[calc.calculatorType] = (typeCount[calc.calculatorType] ?? 0) + 1;
    }

    return {
      'totalCalculations': _history.length,
      'calculationsByType': typeCount,
      'oldestCalculation': _history.isNotEmpty ? _history.last.timestamp : null,
      'newestCalculation': _history.isNotEmpty ? _history.first.timestamp : null,
    };
  }
}
