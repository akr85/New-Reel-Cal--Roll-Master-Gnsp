import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/calculation_result.dart';
import '../../providers/calculation_provider.dart';
import '../../utils/calculator_engine.dart';
import '../../utils/unit_converter.dart';
import '../../widgets/unit_input_field.dart';
import '../../widgets/calculate_button.dart';
import '../../data/materials_database.dart';

class RollLengthScreen extends StatefulWidget {
  const RollLengthScreen({super.key});

  @override
  State<RollLengthScreen> createState() => _RollLengthScreenState();
}

class _RollLengthScreenState extends State<RollLengthScreen> {
  final _coreController = TextEditingController();
  final _outerController = TextEditingController();
  final _thicknessController = TextEditingController();
  final _widthController = TextEditingController();

  String _coreUnit = 'mm';
  String _outerUnit = 'mm';
  String _thicknessUnit = 'microns';
  String _widthUnit = 'mm';
  String _lengthUnit = 'm';

  String? _selectedMaterialId;
  double? _materialDensity;

  Map<String, dynamic>? _result;
  String? _error;

  @override
  void dispose() {
    _coreController.dispose();
    _outerController.dispose();
    _thicknessController.dispose();
    _widthController.dispose();
    super.dispose();
  }

  void _calculate() {
    setState(() {
      _error = null;
      _result = null;
    });

    // Parse inputs
    final coreValue = double.tryParse(_coreController.text);
    final outerValue = double.tryParse(_outerController.text);
    final thicknessValue = double.tryParse(_thicknessController.text);

    if (coreValue == null || outerValue == null || thicknessValue == null) {
      setState(() {
        _error = 'Please enter all required values';
      });
      return;
    }

    // Convert to standard units
    final coreMm = UnitConverter.fromMeters(
      UnitConverter.toMeters(coreValue, _coreUnit),
      'mm',
    );
    final outerMm = UnitConverter.fromMeters(
      UnitConverter.toMeters(outerValue, _outerUnit),
      'mm',
    );
    final thicknessMicrons = UnitConverter.toMicrons(thicknessValue, _thicknessUnit);

    // Calculate
    final result = CalculatorEngine.calculateRollLength(
      coreInnerDiameter: coreMm,
      rollOuterDiameter: outerMm,
      materialThickness: thicknessMicrons,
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

    // Save to history
    final calcResult = CalculationResult(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      calculatorType: CalculatorType.rollLength.displayName,
      inputs: {
        'Core Diameter': '$coreValue $_coreUnit',
        'Outer Diameter': '$outerValue $_outerUnit',
        'Thickness': '$thicknessValue $_thicknessUnit',
      },
      outputs: {
        'Length': '${UnitConverter.formatNumber(result['length'])} m',
        'Wraps': UnitConverter.formatNumber(result['wraps'], decimals: 0),
      },
      timestamp: DateTime.now(),
    );

    context.read<CalculationProvider>().addCalculation(calcResult);
  }

  void _clear() {
    setState(() {
      _coreController.clear();
      _outerController.clear();
      _thicknessController.clear();
      _widthController.clear();
      _result = null;
      _error = null;
      _selectedMaterialId = null;
      _materialDensity = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWeb = screenWidth > 900;

    return Scaffold(
      backgroundColor: isWeb ? const Color(0xFFF5F5F5) : Colors.white,
      appBar: AppBar(
        title: Text(CalculatorType.rollLength.displayName),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showFormulaDialog(),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: Container(
            constraints: BoxConstraints(maxWidth: isWeb ? 900 : double.infinity),
            child: SingleChildScrollView(
              padding: EdgeInsets.all(isWeb ? 32 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildDescription(),
                  SizedBox(height: isWeb ? 32 : 24),
                  _buildMaterialSelector(),
                  const SizedBox(height: 20),
                  _buildInputSection(),
                  SizedBox(height: isWeb ? 32 : 24),
                  _buildActionButtons(),
                  SizedBox(height: isWeb ? 32 : 24),
                  if (_error != null) _buildErrorCard(),
                  if (_result != null) _buildResultCard(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDescription() {
    return Card(
      color: const Color(0xFF009688).withOpacity(0.08),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Icon(Icons.info_outline, color: const Color(0xFF009688), size: 24),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                CalculatorType.rollLength.description,
                style: TextStyle(
                  color: const Color(0xFF00796B),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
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
              label: 'Roll Outer Diameter',
              controller: _outerController,
              units: UnitConverter.getLengthUnits(),
              selectedUnit: _outerUnit,
              onUnitChanged: (value) => setState(() => _outerUnit = value!),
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

  Widget _buildErrorCard() {
    return Card(
      color: Colors.red[50],
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red[700], size: 24),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                _error!,
                style: TextStyle(
                  color: Colors.red[900],
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    final lengthMeters = _result!['length'] as double;
    final wraps = _result!['wraps'] as double;
    final lengthConverted = UnitConverter.fromMeters(lengthMeters, _lengthUnit);

    return Card(
      color: const Color(0xFF009688).withOpacity(0.08),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.check_circle, color: const Color(0xFF009688), size: 28),
                const SizedBox(width: 14),
                Text(
                  'Results',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: const Color(0xFF00796B),
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                ),
              ],
            ),
            Divider(height: 28, color: const Color(0xFF009688).withOpacity(0.3)),
            _buildResultRow(
              'Roll Length',
              '${UnitConverter.formatNumber(lengthConverted)} $_lengthUnit',
              trailing: DropdownButton<String>(
                value: _lengthUnit,
                underline: const SizedBox(),
                items: ['m', 'feet', 'yards'].map((unit) {
                  return DropdownMenuItem(value: unit, child: Text(unit));
                }).toList(),
                onChanged: (value) => setState(() => _lengthUnit = value!),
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

    final outerMm = UnitConverter.fromMeters(
      UnitConverter.toMeters(double.parse(_outerController.text), _outerUnit),
      'mm',
    );

    final coreMm = UnitConverter.fromMeters(
      UnitConverter.toMeters(double.parse(_coreController.text), _coreUnit),
      'mm',
    );

    final weightResult = CalculatorEngine.calculateWeightFromDiameter(
      coreInnerDiameter: coreMm,
      rollOuterDiameter: outerMm,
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
                      color: const Color(0xFF00796B),
                      fontSize: 17,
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
                  color: Colors.green[900],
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
              'Length (m) = π × (RD² - CD²) / (4 × t × 1000)',
              style: TextStyle(fontFamily: 'monospace'),
            ),
            const SizedBox(height: 16),
            const Text('Where:'),
            const Text('• π = 3.14159'),
            const Text('• RD = Roll outer diameter (mm)'),
            const Text('• CD = Core inner diameter (mm)'),
            const Text('• t = Thickness (microns)'),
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
