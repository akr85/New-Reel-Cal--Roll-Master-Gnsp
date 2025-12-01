import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/calculation_result.dart';
import '../../providers/calculation_provider.dart';
import '../../utils/calculator_engine.dart';
import '../../utils/unit_converter.dart';
import '../../widgets/unit_input_field.dart';
import '../../widgets/calculate_button.dart';

class WeightFromLengthScreen extends StatefulWidget {
  const WeightFromLengthScreen({super.key});

  @override
  State<WeightFromLengthScreen> createState() => _WeightFromLengthScreenState();
}

class _WeightFromLengthScreenState extends State<WeightFromLengthScreen> {
  final _lengthController = TextEditingController();
  final _widthController = TextEditingController();
  final _gsmController = TextEditingController();

  String _lengthUnit = 'm';
  String _widthUnit = 'mm';
  String _weightUnit = 'kg';

  Map<String, dynamic>? _result;
  String? _error;

  @override
  void dispose() {
    _lengthController.dispose();
    _widthController.dispose();
    _gsmController.dispose();
    super.dispose();
  }

  void _calculate() {
    setState(() {
      _error = null;
      _result = null;
    });

    final lengthValue = double.tryParse(_lengthController.text);
    final widthValue = double.tryParse(_widthController.text);
    final gsmValue = double.tryParse(_gsmController.text);

    if (lengthValue == null || widthValue == null || gsmValue == null) {
      setState(() {
        _error = 'Please enter all required values';
      });
      return;
    }

    final lengthMeters = UnitConverter.toMeters(lengthValue, _lengthUnit);
    final widthMm = UnitConverter.fromMeters(
      UnitConverter.toMeters(widthValue, _widthUnit),
      'mm',
    );

    final result = CalculatorEngine.calculateWeightFromLength(
      rollLength: lengthMeters,
      rollWidth: widthMm,
      gsm: gsmValue,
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
      calculatorType: CalculatorType.weightFromLength.displayName,
      inputs: {
        'Length': '$lengthValue $_lengthUnit',
        'Width': '$widthValue $_widthUnit',
        'GSM': '$gsmValue g/m²',
      },
      outputs: {
        'Weight': '${UnitConverter.formatNumber(result['weight'])} kg',
        'Area': '${UnitConverter.formatNumber(result['area'])} m²',
        'Weight per Meter': '${UnitConverter.formatNumber(result['weightPerMeter'])} kg/m',
      },
      timestamp: DateTime.now(),
    );

    context.read<CalculationProvider>().addCalculation(calcResult);
  }

  void _clear() {
    setState(() {
      _lengthController.clear();
      _widthController.clear();
      _gsmController.clear();
      _result = null;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(CalculatorType.weightFromLength.displayName),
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
                          CalculatorType.weightFromLength.description,
                          style: TextStyle(color: const Color(0xFF00796B), fontSize: 14, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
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

  Widget _buildInputSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            UnitInputField(
              label: 'Roll Length',
              controller: _lengthController,
              units: UnitConverter.getLengthUnits(),
              selectedUnit: _lengthUnit,
              onUnitChanged: (value) => setState(() => _lengthUnit = value!),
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
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'GSM (Grams per Square Meter)',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _gsmController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    hintText: 'Enter GSM value',
                    suffixText: 'g/m²',
                    helperText: 'Basis weight or grammage of material',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                  ),
                ),
              ],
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
    final weightPerMeter = _result!['weightPerMeter'] as double;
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
            const SizedBox(height: 12),
            _buildResultRow(
              'Weight per Meter',
              '${UnitConverter.formatNumber(weightPerMeter)} kg/m',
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
              'Weight (kg) = Length × Width × GSM / 1000',
              style: TextStyle(fontFamily: 'monospace'),
            ),
            const SizedBox(height: 16),
            const Text('Where:'),
            const Text('• Length in meters'),
            const Text('• Width in meters'),
            const Text('• GSM = Grams per square meter (g/m²)'),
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
