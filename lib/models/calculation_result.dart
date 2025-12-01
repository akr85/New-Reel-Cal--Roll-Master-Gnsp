/// Model to store calculation results with metadata
class CalculationResult {
  final String id;
  final String calculatorType;
  final Map<String, dynamic> inputs;
  final Map<String, dynamic> outputs;
  final DateTime timestamp;
  final String? notes;

  CalculationResult({
    required this.id,
    required this.calculatorType,
    required this.inputs,
    required this.outputs,
    required this.timestamp,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'calculatorType': calculatorType,
      'inputs': inputs,
      'outputs': outputs,
      'timestamp': timestamp.toIso8601String(),
      'notes': notes,
    };
  }

  factory CalculationResult.fromJson(Map<String, dynamic> json) {
    return CalculationResult(
      id: json['id'] as String,
      calculatorType: json['calculatorType'] as String,
      inputs: Map<String, dynamic>.from(json['inputs'] as Map),
      outputs: Map<String, dynamic>.from(json['outputs'] as Map),
      timestamp: DateTime.parse(json['timestamp'] as String),
      notes: json['notes'] as String?,
    );
  }

  /// Get formatted summary for display
  String getSummary() {
    final buffer = StringBuffer();
    buffer.writeln('$calculatorType - ${_formatDate(timestamp)}');
    buffer.writeln('Inputs:');
    inputs.forEach((key, value) {
      buffer.writeln('  $key: $value');
    });
    buffer.writeln('Results:');
    outputs.forEach((key, value) {
      if (key != 'success' && key != 'formula') {
        buffer.writeln('  $key: $value');
      }
    });
    return buffer.toString();
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} '
           '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}

/// Enum for calculator types
enum CalculatorType {
  rollLength,
  rollDiameter,
  weightFromDiameter,
  weightFromLength,
  gsm,
  sheetCount,
}

extension CalculatorTypeExtension on CalculatorType {
  String get displayName {
    switch (this) {
      case CalculatorType.rollLength:
        return 'Roll Length Calculator';
      case CalculatorType.rollDiameter:
        return 'Roll Diameter Calculator';
      case CalculatorType.weightFromDiameter:
        return 'Weight from Diameter';
      case CalculatorType.weightFromLength:
        return 'Weight from Length';
      case CalculatorType.gsm:
        return 'GSM Calculator';
      case CalculatorType.sheetCount:
        return 'Sheet Count Calculator';
    }
  }

  String get icon {
    switch (this) {
      case CalculatorType.rollLength:
        return '📏';
      case CalculatorType.rollDiameter:
        return '⭕';
      case CalculatorType.weightFromDiameter:
        return '⚖️';
      case CalculatorType.weightFromLength:
        return '📊';
      case CalculatorType.gsm:
        return '📐';
      case CalculatorType.sheetCount:
        return '🔢';
    }
  }

  String get description {
    switch (this) {
      case CalculatorType.rollLength:
        return 'Calculate roll length from diameters and thickness';
      case CalculatorType.rollDiameter:
        return 'Calculate roll diameter from length and thickness';
      case CalculatorType.weightFromDiameter:
        return 'Calculate roll weight using diameter and density';
      case CalculatorType.weightFromLength:
        return 'Calculate roll weight using length and GSM';
      case CalculatorType.gsm:
        return 'Calculate GSM from weight and dimensions';
      case CalculatorType.sheetCount:
        return 'Calculate number of sheets from roll length';
    }
  }
}
