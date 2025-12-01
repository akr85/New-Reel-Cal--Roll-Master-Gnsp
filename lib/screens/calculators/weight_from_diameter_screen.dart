import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/calculation_result.dart';
import '../../providers/calculation_provider.dart';
import '../../utils/calculator_engine.dart';
import '../../utils/unit_converter.dart';
import '../../widgets/unit_input_field.dart';
import '../../widgets/calculate_button.dart';
import '../../data/materials_database.dart';

class WeightFromDiameterScreen extends StatefulWidget {
  const WeightFromDiameterScreen({super.key});

  @override
  State<WeightFromDiameterScreen> createState() => _WeightFromDiameterScreenState();
}

class _WeightFromDiameterScreenState extends State<WeightFromDiameterScreen> {
  final _coreController = TextEditingController();
  final _outerController = TextEditingController();
  final _widthController = TextEditingController();
  final _densityController = TextEditingController();

  String _coreUnit = 'mm';
  String _outerUnit = 'mm';
  String _widthUnit = 'mm';
  String _densityUnit = 'g/cm³';
  String _weightUnit = 'kg';

  String? _selectedMaterialId;

  Map<String, dynamic>? _result;
  String? _error;

  @override
  void dispose() {
    _coreController.dispose();
    _outerController.dispose();
    _widthController.dispose();
    _densityController.dispose();
    super.dispose();
  }

  void _calculate() {
    setState(() {
      _error = null;
      _result = null;
    });

    final coreValue = double.tryParse(_coreController.text);
    final outerValue = double.tryParse(_outerController.text);
    final widthValue = double.tryParse(_widthController.text);
    final densityValue = double.tryParse(_densityController.text);

    if (coreValue == null || outerValue == null || widthValue == null || densityValue == null) {
      setState(() {
        _error = 'Please enter all required values';
      });
      return;
    }

    final coreMm = UnitConverter.fromMeters(
      UnitConverter.toMeters(coreValue, _coreUnit),
      'mm',
    );
    final outerMm = UnitConverter.fromMeters(
      UnitConverter.toMeters(outerValue, _outerUnit),
      'mm',
    );
    final widthMm = UnitConverter.fromMeters(
      UnitConverter.toMeters(widthValue, _widthUnit),
      'mm',
    );
    final densityGPerCm3 = UnitConverter.toDensityGPerCm3(densityValue, _densityUnit);

    final result = CalculatorEngine.calculateWeightFromDiameter(
      coreInnerDiameter: coreMm,
      rollOuterDiameter: outerMm,
      rollWidth: widthMm,
      materialDensity: densityGPerCm3,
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
      calculatorType: CalculatorType.weightFromDiameter.displayName,
      inputs: {
        'Core Diameter': '$coreValue $_coreUnit',
        'Outer Diameter': '$outerValue $_outerUnit',
        'Width': '$widthValue $_widthUnit',
        'Density': '$densityValue $_densityUnit',
      },
      outputs: {
        'Weight': '${UnitConverter.formatNumber(result['weight'])} kg',
        'Area': '${UnitConverter.formatNumber(result['area'])} m²',
      },
      timestamp: DateTime.now(),
    );

    context.read<CalculationProvider>().addCalculation(calcResult);
  }

  void _clear() {
    setState(() {
      _coreController.clear();
      _outerController.clear();
      _widthController.clear();
      _densityController.clear();
      _result = null;
      _error = null;
      _selectedMaterialId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(CalculatorType.weightFromDiameter.displayName),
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
                          CalculatorType.weightFromDiameter.description,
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
              'Material Presets',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _selectedMaterialId,
              hint: const Text('Select material to auto-fill density'),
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
                    if (material != null) {
                      _densityController.text = material.density.toString();
                    }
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
              label: 'Roll Outer Diameter',
              controller: _outerController,
              units: UnitConverter.getLengthUnits(),
              selectedUnit: _outerUnit,
              onUnitChanged: (value) => setState(() => _outerUnit = value!),
            ),
            const SizedBox(height: 16),
            UnitInputField(
              label: 'Roll Width',
              controller: _widthController,
              units: UnitConverter.getLengthUnits(),
              selectedUnit: _widthUnit,
              onUnitChanged: (value) => setState(() => _widthUnit = value!),
            ),
            const SizedBox(height: 16),
            UnitInputField(
              label: 'Material Density',
              controller: _densityController,
              units: UnitConverter.getDensityUnits(),
              selectedUnit: _densityUnit,
              onUnitChanged: (value) => setState(() => _densityUnit = value!),
              helperText: 'Select material preset or enter custom value',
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
    final weightKg = _result!['weight'] as double;
    final areaSqM = _result!['area'] as double;
    final weightConverted = UnitConverter.fromKilograms(weightKg, _weightUnit);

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
              'Roll Weight',
              '${UnitConverter.formatNumber(weightConverted)} $_weightUnit',
              trailing: DropdownButton<String>(
                value: _weightUnit,
                underline: const SizedBox(),
                items: ['kg', 'lbs', 'tonnes'].map((unit) {
                  return DropdownMenuItem(value: unit, child: Text(unit));
                }).toList(),
                onChanged: (value) => setState(() => _weightUnit = value!),
              ),
            ),
            const SizedBox(height: 12),
            _buildResultRow(
              'Material Area',
              '${UnitConverter.formatNumber(areaSqM)} m²',
            ),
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
              'Weight (kg) = π × (RD² - CD²) × W × D / 4000',
              style: TextStyle(fontFamily: 'monospace'),
            ),
            const SizedBox(height: 16),
            const Text('Where:'),
            const Text('• π = 3.14159'),
            const Text('• RD = Roll outer diameter (mm)'),
            const Text('• CD = Core inner diameter (mm)'),
            const Text('• W = Width (mm)'),
            const Text('• D = Density (g/cm³)'),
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
