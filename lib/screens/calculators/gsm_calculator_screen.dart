import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/calculation_result.dart';
import '../../providers/calculation_provider.dart';
import '../../utils/calculator_engine.dart';
import '../../utils/unit_converter.dart';
import '../../widgets/unit_input_field.dart';
import '../../widgets/calculate_button.dart';

class GSMCalculatorScreen extends StatefulWidget {
  const GSMCalculatorScreen({super.key});

  @override
  State<GSMCalculatorScreen> createState() => _GSMCalculatorScreenState();
}

class _GSMCalculatorScreenState extends State<GSMCalculatorScreen> {
  final _weightController = TextEditingController();
  final _lengthController = TextEditingController();
  final _widthController = TextEditingController();

  String _weightUnit = 'kg';
  String _lengthUnit = 'm';
  String _widthUnit = 'mm';

  Map<String, dynamic>? _result;
  String? _error;

  @override
  void dispose() {
    _weightController.dispose();
    _lengthController.dispose();
    _widthController.dispose();
    super.dispose();
  }

  void _calculate() {
    setState(() {
      _error = null;
      _result = null;
    });

    final weightValue = double.tryParse(_weightController.text);
    final lengthValue = double.tryParse(_lengthController.text);
    final widthValue = double.tryParse(_widthController.text);

    if (weightValue == null || lengthValue == null || widthValue == null) {
      setState(() {
        _error = 'Please enter all required values';
      });
      return;
    }

    final weightKg = UnitConverter.toKilograms(weightValue, _weightUnit);
    final lengthMeters = UnitConverter.toMeters(lengthValue, _lengthUnit);
    final widthMm = UnitConverter.fromMeters(
      UnitConverter.toMeters(widthValue, _widthUnit),
      'mm',
    );

    final result = CalculatorEngine.calculateGSM(
      rollWeight: weightKg,
      rollLength: lengthMeters,
      rollWidth: widthMm,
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
      calculatorType: CalculatorType.gsm.displayName,
      inputs: {
        'Weight': '$weightValue $_weightUnit',
        'Length': '$lengthValue $_lengthUnit',
        'Width': '$widthValue $_widthUnit',
      },
      outputs: {
        'GSM': '${UnitConverter.formatNumber(result['gsm'])} g/m²',
        'Basis Weight': '${UnitConverter.formatNumber(result['basisWeight'])} lb/1000ft²',
        'Area': '${UnitConverter.formatNumber(result['area'])} m²',
      },
      timestamp: DateTime.now(),
    );

    context.read<CalculationProvider>().addCalculation(calcResult);
  }

  void _clear() {
    setState(() {
      _weightController.clear();
      _lengthController.clear();
      _widthController.clear();
      _result = null;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(CalculatorType.gsm.displayName),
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
                          CalculatorType.gsm.description,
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
              label: 'Roll Weight',
              controller: _weightController,
              units: UnitConverter.getWeightUnits(),
              selectedUnit: _weightUnit,
              onUnitChanged: (value) => setState(() => _weightUnit = value!),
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
              label: 'Roll Width',
              controller: _widthController,
              units: UnitConverter.getLengthUnits(),
              selectedUnit: _widthUnit,
              onUnitChanged: (value) => setState(() => _widthUnit = value!),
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
    final gsm = _result!['gsm'] as double;
    final basisWeight = _result!['basisWeight'] as double;
    final areaSqM = _result!['area'] as double;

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
              'GSM',
              '${UnitConverter.formatNumber(gsm)} g/m²',
            ),
            const SizedBox(height: 12),
            _buildResultRow(
              'Basis Weight',
              '${UnitConverter.formatNumber(basisWeight)} lb/1000ft²',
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

  Widget _buildResultRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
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
          children: const [
            Text(
              'GSM = (Weight × 1000) / (Length × Width)',
              style: TextStyle(fontFamily: 'monospace'),
            ),
            SizedBox(height: 16),
            Text('Where:'),
            Text('• Weight in kilograms'),
            Text('• Length in meters'),
            Text('• Width in meters'),
            Text('• GSM = Grams per square meter'),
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
