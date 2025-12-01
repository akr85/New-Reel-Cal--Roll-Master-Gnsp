import '../models/material_preset.dart';

/// Database of preset materials with industry-standard properties
class MaterialsDatabase {
  static const List<MaterialPreset> materials = [
    MaterialPreset(
      id: 'ldpe',
      name: 'LDPE Film',
      category: 'Plastic Films',
      density: 0.92,
      minThickness: '20 microns',
      maxThickness: '100 microns',
      description: 'Low-Density Polyethylene - flexible, transparent packaging film',
    ),
    MaterialPreset(
      id: 'hdpe',
      name: 'HDPE Film',
      category: 'Plastic Films',
      density: 0.95,
      minThickness: '20 microns',
      maxThickness: '100 microns',
      description: 'High-Density Polyethylene - strong, moisture-resistant film',
    ),
    MaterialPreset(
      id: 'bopp',
      name: 'BOPP Film',
      category: 'Plastic Films',
      density: 0.91,
      minThickness: '15 microns',
      maxThickness: '50 microns',
      description: 'Biaxially Oriented Polypropylene - clear, stiff packaging film',
    ),
    MaterialPreset(
      id: 'pet',
      name: 'PET Film',
      category: 'Plastic Films',
      density: 1.38,
      minThickness: '12 microns',
      maxThickness: '350 microns',
      description: 'Polyethylene Terephthalate - high strength, excellent clarity',
    ),
    MaterialPreset(
      id: 'pvc',
      name: 'PVC Film',
      category: 'Plastic Films',
      density: 1.40,
      minThickness: '50 microns',
      maxThickness: '500 microns',
      description: 'Polyvinyl Chloride - durable, weather-resistant film',
    ),
    MaterialPreset(
      id: 'pva',
      name: 'PVA (PVOH) Film',
      category: 'Plastic Films',
      density: 1.20,
      minThickness: '20 microns',
      maxThickness: '100 microns',
      description: 'Polyvinyl Alcohol - water-soluble, biodegradable film',
    ),
    MaterialPreset(
      id: 'kraft',
      name: 'Kraft Paper',
      category: 'Paper',
      density: 0.70,
      minThickness: '60 GSM',
      maxThickness: '150 GSM',
      description: 'Strong, unbleached paper for packaging and bags',
    ),
    MaterialPreset(
      id: 'coated_paper',
      name: 'Coated Paper',
      category: 'Paper',
      density: 0.85,
      minThickness: '80 GSM',
      maxThickness: '300 GSM',
      description: 'Clay-coated paper for high-quality printing',
    ),
    MaterialPreset(
      id: 'aluminum',
      name: 'Aluminum Foil',
      category: 'Metal Foils',
      density: 2.70,
      minThickness: '7 microns',
      maxThickness: '50 microns',
      description: 'Thin aluminum sheet for barrier packaging',
    ),
    MaterialPreset(
      id: 'laminate',
      name: 'Laminate (Multi-layer)',
      category: 'Composite',
      density: 1.10,
      minThickness: '30 microns',
      maxThickness: '200 microns',
      description: 'Multi-layer composite material - custom density',
    ),
    MaterialPreset(
      id: 'custom',
      name: 'Custom Material',
      category: 'Custom',
      density: 1.00,
      description: 'User-defined material with custom properties',
    ),
  ];

  /// Get material by ID
  static MaterialPreset? getMaterialById(String id) {
    try {
      return materials.firstWhere((m) => m.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Get materials by category
  static List<MaterialPreset> getMaterialsByCategory(String category) {
    return materials.where((m) => m.category == category).toList();
  }

  /// Get all categories
  static List<String> getCategories() {
    return materials.map((m) => m.category).toSet().toList()..sort();
  }

  /// Search materials by name
  static List<MaterialPreset> searchMaterials(String query) {
    final lowerQuery = query.toLowerCase();
    return materials
        .where((m) =>
            m.name.toLowerCase().contains(lowerQuery) ||
            m.category.toLowerCase().contains(lowerQuery))
        .toList();
  }
}
