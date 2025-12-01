import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/calculation_result.dart';
import '../../providers/calculation_provider.dart';
import '../../utils/calculator_engine.dart';
import '../../utils/unit_converter.dart';
import '../../widgets/unit_input_field.dart';
import '../../widgets/calculate_button.dart';
import '../../data/materials_database.dart';

class RollDiameterScreen extends StatefulWidget {
  const RollDiameterScreen({super.key});

  @override
  State<RollDiameterScreen> createState() => _RollDiameterScreenState();
}

class _RollDiameterScreenState extends State<RollDiameterScreen> {
  final _coreController = TextEditingController();
  final _thicknessController = TextEditingController();
  final _lengthController = TextEditingController();
  final _widthController = TextEditingController();

  String _coreUnit = 'mm';
  String _thicknessUnit = 'microns';
  String _lengthUnit = 'm';
  String _widthUnit = 'mm';
  String _diameterUnit = 'mm';

  String? _selectedMaterialId;
  double? _materialDensity;

  Map<String, dynamic>? _result;
  String? _error;

  @override
  void dispose() {
    _coreController.dispose();
    _thicknessController.dispose();
    _lengthController.dispose();
    _widthController.dispose();
    super.dispose();
  }

  void _calculate() {
    setState(() {
      _error = null;
      _result = null;
    });

    final coreValue = double.tryParse(_coreController.text);
    final thicknessValue = double.tryParse(_thicknessController.text);
    final lengthValue = double.tryParse(_lengthController.text);

    if (coreValue == null || thicknessValue == null || lengthValue == null) {
      setState(() {
        _error = 'Please enter all required values';
      });
      return;
    }

    final coreMm = UnitConverter.fromMeters(
      UnitConverter.toMeters(coreValue, _coreUnit),
      'mm',
    );
    final thicknessMicrons = UnitConverter.toMicrons(thicknessValue, _thicknessUnit);
    final lengthMeters = UnitConverter.toMeters(lengthValue, _lengthUnit);

    final result = CalculatorEngine.calculateRollDiameter(
      coreInnerDiameter: coreMm,
      materialThickness: thicknessMicrons,
      rollLength: lengthMeters,
    );

    if (!result['success']) {
      setState(() {
        _error = result['error'];
      });
      return;
    }

    setState(() {
      _result = result;
    });

    final calcResult = CalculationResult(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      calculatorType: CalculatorType.rollDiameter.displayName,
      inputs: {
        'Core Diameter': '$coreValue $_coreUnit',
        'Thickness': '$thicknessValue $_thicknessUnit',
        'Length': '$lengthValue $_lengthUnit',
      },
      outputs: {
        'Outer Diameter': '${UnitConverter.formatNumber(result['outerDiameter'])} mm',
        'Wraps': UnitConverter.formatNumber(result['wraps'], decimals: 0),
      },
      timestamp: DateTime.now(),
    );

    context.read<CalculationProvider>().addCalculation(calcResult);
  }

  void _clear() {
    setState(() {
      _coreController.clear();
      _thicknessController.clear();
      _lengthController.clear();
      _widthController.clear();
      _result = null;
      _error = null;
      _selectedMaterialId = null;
      _materialDensity = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(CalculatorType.rollDiameter.displayName),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showFormulaDialog(),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                color: const Color(0xFF009688).withOpacity(0.08),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.info, color: const Color(0xFF009688), size: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          CalculatorType.rollDiameter.description,
                          style: TextStyle(color: const Color(0xFF00796B), fontSize: 14, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _buildMaterialSelector(),
              const SizedBox(height: 16),
              _buildInputSection(),
              const SizedBox(height: 24),
              _buildActionButtons(),
              const SizedBox(height: 24),
              if (_error != null) _buildErrorCard(),
              if (_result != null) _buildResultCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMaterialSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Material (Optional)',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _selectedMaterialId,
              hint: const Text('Select material for weight estimate'),
              decoration: const InputDecoration(
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
              items: MaterialsDatabase.materials.map((material) {
                return DropdownMenuItem(
                  value: material.id,
                  child: Text('${material.name} (${material.density} g/cm³)'),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedMaterialId = value;
                  if (value != null) {
                    final material = MaterialsDatabase.getMaterialById(value);
                    _materialDensity = material?.density;
                  }
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            UnitInputField(
              label: 'Core Inner Diameter',
              controller: _coreController,
              units: UnitConverter.getLengthUnits(),
              selectedUnit: _coreUnit,
              onUnitChanged: (value) => setState(() => _coreUnit = value!),
            ),
            const SizedBox(height: 16),
            UnitInputField(
              label: 'Material Thickness',
              controller: _thicknessController,
              units: UnitConverter.getThicknessUnits(),
              selectedUnit: _thicknessUnit,
              onUnitChanged: (value) => setState(() => _thicknessUnit = value!),
            ),
            const SizedBox(height: 16),
            UnitInputField(
              label: 'Roll Length',
              controller: _lengthController,
              units: UnitConverter.getLengthUnits(),
              selectedUnit: _lengthUnit,
              onUnitChanged: (value) => setState(() => _lengthUnit = value!),
            ),
            const SizedBox(height: 16),
            UnitInputField(
              label: 'Roll Width (Optional)',
              controller: _widthController,
              units: UnitConverter.getLengthUnits(),
              selectedUnit: _widthUnit,
              onUnitChanged: (value) => setState(() => _widthUnit = value!),
              helperText: 'Required for weight calculation',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return ActionButtonsRow(
      onClear: _clear,
      onCalculate: _calculate,
    );
  }

  Widget _buildActionButtons_OLD() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _clear,
            icon: const Icon(Icons.clear),
            label: const Text('Clear'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: ElevatedButton.icon(
            onPressed: _calculate,
            icon: const Icon(Icons.calculate),
            label: const Text('Calculate'),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorCard() {
    return Card(
      color: Colors.red[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red[700], size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _error!,
                style: TextStyle(color: Colors.red[900]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    final diameterMm = _result!['outerDiameter'] as double;
    final wraps = _result!['wraps'] as double;
    final diameterConverted = UnitConverter.fromMeters(
      UnitConverter.toMeters(diameterMm, 'mm'),
      _diameterUnit,
    );

    return Card(
      color: const Color(0xFF009688).withOpacity(0.08),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.check_circle, color: const Color(0xFF009688), size: 28),
                const SizedBox(width: 12),
                Text(
                  'Results',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: const Color(0xFF00796B), fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const Divider(height: 24),
            _buildResultRow(
              'Outer Diameter',
              '${UnitConverter.formatNumber(diameterConverted)} $_diameterUnit',
              trailing: DropdownButton<String>(
                value: _diameterUnit,
                underline: const SizedBox(),
                items: ['mm', 'cm', 'inches'].map((unit) {
                  return DropdownMenuItem(value: unit, child: Text(unit));
                }).toList(),
                onChanged: (value) => setState(() => _diameterUnit = value!),
              ),
            ),
            const SizedBox(height: 12),
            _buildResultRow(
              'Number of Wraps',
              UnitConverter.formatNumber(wraps, decimals: 0),
            ),
            if (_materialDensity != null && _widthController.text.isNotEmpty)
              ..._buildWeightEstimate(),
            const SizedBox(height: 16),
            Text(
              CalculatorEngine.getCalculationNote(),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildWeightEstimate() {
    final widthValue = double.tryParse(_widthController.text);
    if (widthValue == null || _materialDensity == null) return [];

    final widthMm = UnitConverter.fromMeters(
      UnitConverter.toMeters(widthValue, _widthUnit),
      'mm',
    );

    final diameterMm = _result!['outerDiameter'] as double;
    final coreMm = UnitConverter.fromMeters(
      UnitConverter.toMeters(double.parse(_coreController.text), _coreUnit),
      'mm',
    );

    final weightResult = CalculatorEngine.calculateWeightFromDiameter(
      coreInnerDiameter: coreMm,
      rollOuterDiameter: diameterMm,
      rollWidth: widthMm,
      materialDensity: _materialDensity!,
    );

    if (weightResult['success']) {
      return [
        const SizedBox(height: 12),
        _buildResultRow(
          'Estimated Weight',
          '${UnitConverter.formatNumber(weightResult['weight'])} kg',
        ),
      ];
    }

    return [];
  }

  Widget _buildResultRow(String label, String value, {Widget? trailing}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        if (trailing != null)
          Row(
            children: [
              Text(
                value,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF00796B), fontSize: 17,
                    ),
              ),
              const SizedBox(width: 8),
              trailing,
            ],
          )
        else
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF00796B), fontSize: 17,
                ),
          ),
      ],
    );
  }

  void _showFormulaDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Formula'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'RD = √(CD² + (4 × t × L × 1000) / π)',
              style: TextStyle(fontFamily: 'monospace'),
            ),
            const SizedBox(height: 16),
            const Text('Where:'),
            const Text('• RD = Roll outer diameter (mm)'),
            const Text('• CD = Core inner diameter (mm)'),
            const Text('• t = Thickness (microns)'),
            const Text('• L = Length (meters)'),
            const Text('• π = 3.14159'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
