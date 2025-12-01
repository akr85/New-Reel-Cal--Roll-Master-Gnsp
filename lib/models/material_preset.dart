/// Material preset model for pre-configured material types
class MaterialPreset {
  final String id;
  final String name;
  final String category;
  final double density; // g/cm³
  final String? minThickness;
  final String? maxThickness;
  final String? description;

  const MaterialPreset({
    required this.id,
    required this.name,
    required this.category,
    required this.density,
    this.minThickness,
    this.maxThickness,
    this.description,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'density': density,
      'minThickness': minThickness,
      'maxThickness': maxThickness,
      'description': description,
    };
  }

  factory MaterialPreset.fromJson(Map<String, dynamic> json) {
    return MaterialPreset(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      density: (json['density'] as num).toDouble(),
      minThickness: json['minThickness'] as String?,
      maxThickness: json['maxThickness'] as String?,
      description: json['description'] as String?,
    );
  }
}
