import 'package:flutter/material.dart';
import '../data/materials_database.dart';

class MaterialsScreen extends StatelessWidget {
  const MaterialsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Material Database'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: MaterialsDatabase.materials.length,
        itemBuilder: (context, index) {
          final material = MaterialsDatabase.materials[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ExpansionTile(
              leading: CircleAvatar(
                backgroundColor: _getCategoryColor(material.category),
                child: Text(
                  material.name[0],
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              title: Text(
                material.name,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                '${material.category} • ${material.density} g/cm³',
                style: TextStyle(color: Colors.grey[600]),
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (material.description != null) ...[
                        Text(
                          material.description!,
                          style: TextStyle(color: Colors.grey[700]),
                        ),
                        const SizedBox(height: 12),
                      ],
                      _buildInfoRow('Density', '${material.density} g/cm³'),
                      if (material.minThickness != null)
                        _buildInfoRow('Typical Range', '${material.minThickness} - ${material.maxThickness}'),
                      _buildInfoRow('Category', material.category),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Plastic Films':
        return Colors.blue;
      case 'Paper':
        return Colors.brown;
      case 'Metal Foils':
        return Colors.grey;
      case 'Composite':
        return Colors.purple;
      default:
        return Colors.teal;
    }
  }
}
