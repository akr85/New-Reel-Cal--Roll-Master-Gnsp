import 'dart:math';

/// Comprehensive unit conversion utilities for all measurement types
class UnitConverter {
  // ==================== LENGTH CONVERSIONS ====================
  
  /// Convert length to meters (base unit)
  static double toMeters(double value, String unit) {
    switch (unit.toLowerCase()) {
      case 'mm':
      case 'millimeters':
        return value / 1000;
      case 'cm':
      case 'centimeters':
        return value / 100;
      case 'm':
      case 'meters':
        return value;
      case 'inches':
      case 'in':
        return value * 0.0254;
      case 'feet':
      case 'ft':
        return value * 0.3048;
      case 'yards':
      case 'yd':
        return value * 0.9144;
      default:
        return value;
    }
  }

  /// Convert meters to target unit
  static double fromMeters(double meters, String targetUnit) {
    switch (targetUnit.toLowerCase()) {
      case 'mm':
      case 'millimeters':
        return meters * 1000;
      case 'cm':
      case 'centimeters':
        return meters * 100;
      case 'm':
      case 'meters':
        return meters;
      case 'inches':
      case 'in':
        return meters / 0.0254;
      case 'feet':
      case 'ft':
        return meters / 0.3048;
      case 'yards':
      case 'yd':
        return meters / 0.9144;
      default:
        return meters;
    }
  }

  // ==================== THICKNESS CONVERSIONS ====================
  
  /// Convert thickness to microns (base unit)
  static double toMicrons(double value, String unit) {
    switch (unit.toLowerCase()) {
      case 'microns':
      case 'μm':
      case 'um':
        return value;
      case 'mil':
      case 'mils':
        return value * 25.4;
      case 'mm':
      case 'millimeters':
        return value * 1000;
      case 'inches':
      case 'in':
        return value * 25400;
      case 'gauge':
        // Gauge varies by material, using approximate conversion
        return value * 25.4 / 100;
      default:
        return value;
    }
  }

  /// Convert microns to target unit
  static double fromMicrons(double microns, String targetUnit) {
    switch (targetUnit.toLowerCase()) {
      case 'microns':
      case 'μm':
      case 'um':
        return microns;
      case 'mil':
      case 'mils':
        return microns / 25.4;
      case 'mm':
      case 'millimeters':
        return microns / 1000;
      case 'inches':
      case 'in':
        return microns / 25400;
      case 'gauge':
        return microns * 100 / 25.4;
      default:
        return microns;
    }
  }

  // ==================== WEIGHT CONVERSIONS ====================
  
  /// Convert weight to kilograms (base unit)
  static double toKilograms(double value, String unit) {
    switch (unit.toLowerCase()) {
      case 'g':
      case 'grams':
        return value / 1000;
      case 'kg':
      case 'kilograms':
        return value;
      case 'lbs':
      case 'pounds':
        return value * 0.453592;
      case 'tonnes':
      case 'tons':
        return value * 1000;
      case 'oz':
      case 'ounces':
        return value * 0.0283495;
      default:
        return value;
    }
  }

  /// Convert kilograms to target unit
  static double fromKilograms(double kg, String targetUnit) {
    switch (targetUnit.toLowerCase()) {
      case 'g':
      case 'grams':
        return kg * 1000;
      case 'kg':
      case 'kilograms':
        return kg;
      case 'lbs':
      case 'pounds':
        return kg / 0.453592;
      case 'tonnes':
      case 'tons':
        return kg / 1000;
      case 'oz':
      case 'ounces':
        return kg / 0.0283495;
      default:
        return kg;
    }
  }

  // ==================== DENSITY CONVERSIONS ====================
  
  /// Convert density to g/cm³ (base unit)
  static double toDensityGPerCm3(double value, String unit) {
    switch (unit.toLowerCase()) {
      case 'g/cm³':
      case 'g/cm3':
        return value;
      case 'kg/m³':
      case 'kg/m3':
        return value / 1000;
      case 'lb/ft³':
      case 'lb/ft3':
        return value * 0.016018463;
      default:
        return value;
    }
  }

  /// Convert g/cm³ to target unit
  static double fromDensityGPerCm3(double gPerCm3, String targetUnit) {
    switch (targetUnit.toLowerCase()) {
      case 'g/cm³':
      case 'g/cm3':
        return gPerCm3;
      case 'kg/m³':
      case 'kg/m3':
        return gPerCm3 * 1000;
      case 'lb/ft³':
      case 'lb/ft3':
        return gPerCm3 / 0.016018463;
      default:
        return gPerCm3;
    }
  }

  // ==================== AREA CONVERSIONS ====================
  
  /// Convert area to square meters (base unit)
  static double toSquareMeters(double value, String unit) {
    switch (unit.toLowerCase()) {
      case 'm²':
      case 'm2':
      case 'square meters':
        return value;
      case 'cm²':
      case 'cm2':
      case 'square centimeters':
        return value / 10000;
      case 'ft²':
      case 'ft2':
      case 'square feet':
        return value * 0.092903;
      case 'in²':
      case 'in2':
      case 'square inches':
        return value * 0.00064516;
      default:
        return value;
    }
  }

  /// Convert square meters to target unit
  static double fromSquareMeters(double sqMeters, String targetUnit) {
    switch (targetUnit.toLowerCase()) {
      case 'm²':
      case 'm2':
      case 'square meters':
        return sqMeters;
      case 'cm²':
      case 'cm2':
      case 'square centimeters':
        return sqMeters * 10000;
      case 'ft²':
      case 'ft2':
      case 'square feet':
        return sqMeters / 0.092903;
      case 'in²':
      case 'in2':
      case 'square inches':
        return sqMeters / 0.00064516;
      default:
        return sqMeters;
    }
  }

  // ==================== UTILITY FUNCTIONS ====================
  
  /// Format number with appropriate decimal places
  static String formatNumber(double value, {int decimals = 2}) {
    if (value.isInfinite || value.isNaN) return 'N/A';
    
    // For very large or very small numbers, use scientific notation
    if (value.abs() >= 1000000 || (value.abs() < 0.01 && value != 0)) {
      return value.toStringAsExponential(decimals);
    }
    
    return value.toStringAsFixed(decimals);
  }

  /// Round to significant figures
  static double roundToSignificantFigures(double value, int figures) {
    if (value == 0) return 0;
    
    final d = figures - (log(value.abs()) / ln10).ceil();
    final power = pow(10, d);
    
    return (value * power).round() / power;
  }

  /// Get available units for each measurement type
  static List<String> getLengthUnits() {
    return ['mm', 'cm', 'm', 'inches', 'feet', 'yards'];
  }

  static List<String> getThicknessUnits() {
    return ['microns', 'mil', 'mm', 'inches'];
  }

  static List<String> getWeightUnits() {
    return ['g', 'kg', 'lbs', 'tonnes'];
  }

  static List<String> getDensityUnits() {
    return ['g/cm³', 'kg/m³', 'lb/ft³'];
  }

  static List<String> getAreaUnits() {
    return ['m²', 'ft²', 'in²'];
  }
}
