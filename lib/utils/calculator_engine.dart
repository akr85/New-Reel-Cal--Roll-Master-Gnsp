import 'dart:math';

/// Core calculation engine for all reel calculations
/// Uses industry-standard formulas from packaging and printing industries
class CalculatorEngine {
  static const double pi = 3.14159265359;

  // ==================== 1. ROLL LENGTH FROM DIAMETER ====================
  
  /// Calculate roll length from diameters and thickness
  /// Formula: Length (m) = π × (RD² - CD²) / (4 × t × 1000)
  /// 
  /// Parameters:
  /// - [coreInnerDiameter]: Core inner diameter in mm
  /// - [rollOuterDiameter]: Roll outer diameter in mm
  /// - [materialThickness]: Material thickness in microns
  /// 
  /// Returns: Map with length (meters), wraps count, and validation
  static Map<String, dynamic> calculateRollLength({
    required double coreInnerDiameter,
    required double rollOuterDiameter,
    required double materialThickness,
  }) {
    // Validation
    if (rollOuterDiameter <= coreInnerDiameter) {
      return {
        'success': false,
        'error': 'Outer diameter must be greater than core diameter',
      };
    }
    
    if (materialThickness <= 0) {
      return {
        'success': false,
        'error': 'Material thickness must be greater than 0',
      };
    }

    // Calculate length in meters
    final rdSquared = rollOuterDiameter * rollOuterDiameter;
    final cdSquared = coreInnerDiameter * coreInnerDiameter;
    final thicknessInMm = materialThickness / 1000; // Convert microns to mm
    
    final lengthMeters = pi * (rdSquared - cdSquared) / (4 * thicknessInMm * 1000);
    
    // Calculate number of wraps
    final wraps = (rollOuterDiameter - coreInnerDiameter) / (2 * thicknessInMm);

    return {
      'success': true,
      'length': lengthMeters,
      'wraps': wraps,
      'formula': 'π × (RD² - CD²) / (4 × t × 1000)',
    };
  }

  // ==================== 2. ROLL DIAMETER FROM LENGTH ====================
  
  /// Calculate roll outer diameter from length and thickness
  /// Formula: RD = √(CD² + (4 × t × L × 1000) / π)
  /// 
  /// Parameters:
  /// - [coreInnerDiameter]: Core inner diameter in mm
  /// - [materialThickness]: Material thickness in microns
  /// - [rollLength]: Roll length in meters
  /// 
  /// Returns: Map with diameter (mm), wraps count, and validation
  static Map<String, dynamic> calculateRollDiameter({
    required double coreInnerDiameter,
    required double materialThickness,
    required double rollLength,
  }) {
    // Validation
    if (materialThickness <= 0) {
      return {
        'success': false,
        'error': 'Material thickness must be greater than 0',
      };
    }
    
    if (rollLength <= 0) {
      return {
        'success': false,
        'error': 'Roll length must be greater than 0',
      };
    }

    // Calculate outer diameter in mm
    final thicknessInMm = materialThickness / 1000; // Convert microns to mm
    final cdSquared = coreInnerDiameter * coreInnerDiameter;
    
    final rollDiameter = sqrt(cdSquared + (4 * thicknessInMm * rollLength * 1000) / pi);
    
    // Calculate number of wraps
    final wraps = (rollDiameter - coreInnerDiameter) / (2 * thicknessInMm);

    return {
      'success': true,
      'outerDiameter': rollDiameter,
      'wraps': wraps,
      'formula': '√(CD² + (4 × t × L × 1000) / π)',
    };
  }

  // ==================== 3. ROLL WEIGHT FROM DIAMETER ====================
  
  /// Calculate roll weight from diameters and density
  /// Formula: Weight (kg) = π × (RD² - CD²) × Width × Density / 4000
  /// 
  /// Parameters:
  /// - [coreInnerDiameter]: Core inner diameter in mm
  /// - [rollOuterDiameter]: Roll outer diameter in mm
  /// - [rollWidth]: Roll width in mm
  /// - [materialDensity]: Material density in g/cm³
  /// 
  /// Returns: Map with weight (kg), area, and validation
  static Map<String, dynamic> calculateWeightFromDiameter({
    required double coreInnerDiameter,
    required double rollOuterDiameter,
    required double rollWidth,
    required double materialDensity,
  }) {
    // Validation
    if (rollOuterDiameter <= coreInnerDiameter) {
      return {
        'success': false,
        'error': 'Outer diameter must be greater than core diameter',
      };
    }
    
    if (materialDensity <= 0) {
      return {
        'success': false,
        'error': 'Material density must be greater than 0',
      };
    }

    // Calculate weight in kg
    final rdSquared = rollOuterDiameter * rollOuterDiameter;
    final cdSquared = coreInnerDiameter * coreInnerDiameter;
    
    final weightKg = pi * (rdSquared - cdSquared) * rollWidth * materialDensity / 4000;
    
    // Calculate total area in m²
    final rollLengthResult = calculateRollLength(
      coreInnerDiameter: coreInnerDiameter,
      rollOuterDiameter: rollOuterDiameter,
      materialThickness: 25, // Assume 25 microns for area calculation
    );
    
    final lengthMeters = rollLengthResult['length'] ?? 0.0;
    final widthMeters = rollWidth / 1000;
    final areaSquareMeters = lengthMeters * widthMeters;

    return {
      'success': true,
      'weight': weightKg,
      'area': areaSquareMeters,
      'formula': 'π × (RD² - CD²) × Width × Density / 4000',
    };
  }

  // ==================== 4. ROLL WEIGHT FROM LENGTH ====================
  
  /// Calculate roll weight from length and GSM
  /// Formula: Weight (kg) = Length × Width × GSM / 1000
  /// 
  /// Parameters:
  /// - [rollLength]: Roll length in meters
  /// - [rollWidth]: Roll width in mm
  /// - [gsm]: Grams per square meter (g/m²)
  /// 
  /// Returns: Map with weight (kg), area, weight per meter
  static Map<String, dynamic> calculateWeightFromLength({
    required double rollLength,
    required double rollWidth,
    required double gsm,
  }) {
    // Validation
    if (rollLength <= 0) {
      return {
        'success': false,
        'error': 'Roll length must be greater than 0',
      };
    }
    
    if (gsm <= 0) {
      return {
        'success': false,
        'error': 'GSM must be greater than 0',
      };
    }

    // Calculate weight in kg
    final widthMeters = rollWidth / 1000;
    final weightKg = rollLength * widthMeters * gsm / 1000;
    
    // Calculate area and weight per meter
    final areaSquareMeters = rollLength * widthMeters;
    final weightPerMeter = widthMeters * gsm / 1000;

    return {
      'success': true,
      'weight': weightKg,
      'area': areaSquareMeters,
      'weightPerMeter': weightPerMeter,
      'formula': 'Length × Width × GSM / 1000',
    };
  }

  // ==================== 5. GSM CALCULATOR ====================
  
  /// Calculate GSM (grams per square meter) from weight and dimensions
  /// Formula: GSM = (Weight × 1000) / (Length × Width)
  /// 
  /// Parameters:
  /// - [rollWeight]: Roll weight in kg
  /// - [rollLength]: Roll length in meters
  /// - [rollWidth]: Roll width in mm
  /// 
  /// Returns: Map with GSM, basis weight, and area
  static Map<String, dynamic> calculateGSM({
    required double rollWeight,
    required double rollLength,
    required double rollWidth,
  }) {
    // Validation
    if (rollWeight <= 0) {
      return {
        'success': false,
        'error': 'Roll weight must be greater than 0',
      };
    }
    
    if (rollLength <= 0) {
      return {
        'success': false,
        'error': 'Roll length must be greater than 0',
      };
    }

    // Calculate GSM
    final widthMeters = rollWidth / 1000;
    final gsm = (rollWeight * 1000) / (rollLength * widthMeters);
    
    // Calculate area
    final areaSquareMeters = rollLength * widthMeters;
    
    // Calculate basis weight (lb/1000 ft²)
    final areaSquareFeet = areaSquareMeters * 10.7639;
    final weightPounds = rollWeight * 2.20462;
    final basisWeight = (weightPounds * 1000) / areaSquareFeet;

    return {
      'success': true,
      'gsm': gsm,
      'basisWeight': basisWeight,
      'area': areaSquareMeters,
      'formula': '(Weight × 1000) / (Length × Width)',
    };
  }

  // ==================== 6. SHEET COUNT CALCULATOR ====================
  
  /// Calculate number of sheets/pieces from roll
  /// 
  /// Parameters:
  /// - [rollLength]: Roll length in meters
  /// - [sheetLength]: Individual sheet/piece length in mm
  /// - [wastePercentage]: Waste percentage (0-100)
  /// - [sheetsPerMinute]: Optional production rate for time estimation
  /// 
  /// Returns: Map with sheet count, waste, usable length, production time
  static Map<String, dynamic> calculateSheetCount({
    required double rollLength,
    required double sheetLength,
    required double wastePercentage,
    double? sheetsPerMinute,
  }) {
    // Validation
    if (rollLength <= 0) {
      return {
        'success': false,
        'error': 'Roll length must be greater than 0',
      };
    }
    
    if (sheetLength <= 0) {
      return {
        'success': false,
        'error': 'Sheet length must be greater than 0',
      };
    }
    
    if (wastePercentage < 0 || wastePercentage > 100) {
      return {
        'success': false,
        'error': 'Waste percentage must be between 0 and 100',
      };
    }

    // Convert sheet length to meters
    final sheetLengthMeters = sheetLength / 1000;
    
    // Calculate usable length after waste
    final wasteLength = rollLength * (wastePercentage / 100);
    final usableLength = rollLength - wasteLength;
    
    // Calculate sheet count
    final totalSheets = (rollLength / sheetLengthMeters).floor();
    final usableSheets = (usableLength / sheetLengthMeters).floor();
    
    // Calculate production time if rate provided
    double? productionTimeMinutes;
    if (sheetsPerMinute != null && sheetsPerMinute > 0) {
      productionTimeMinutes = usableSheets / sheetsPerMinute;
    }

    return {
      'success': true,
      'totalSheets': totalSheets,
      'usableSheets': usableSheets,
      'wasteSheets': totalSheets - usableSheets,
      'wasteLength': wasteLength,
      'usableLength': usableLength,
      'usablePercentage': ((usableLength / rollLength) * 100),
      'productionTimeMinutes': productionTimeMinutes,
      'formula': '(Roll Length - Waste Length) / Sheet Length',
    };
  }

  // ==================== UTILITY FUNCTIONS ====================
  
  /// Validate if value is within reasonable range
  static bool isReasonableValue(double value, {
    double min = 0.001,
    double max = 1000000,
  }) {
    return value >= min && value <= max && !value.isInfinite && !value.isNaN;
  }

  /// Get warning message for unusual results
  static String? getWarningMessage(Map<String, dynamic> result) {
    if (!result['success']) return null;
    
    // Check for unusually high values
    if (result.containsKey('length') && result['length'] > 50000) {
      return 'Result seems unusually high - please verify your inputs';
    }
    
    if (result.containsKey('weight') && result['weight'] > 10000) {
      return 'Weight exceeds 10 tonnes - please verify your inputs';
    }
    
    if (result.containsKey('wraps') && result['wraps'] > 100000) {
      return 'Number of wraps seems extremely high - check thickness value';
    }
    
    return null;
  }

  /// Format calculation note/disclaimer
  static String getCalculationNote() {
    return 'These calculations assume uniform winding tension and consistent material thickness. '
           'Actual results may vary based on real-world conditions.';
  }
}
