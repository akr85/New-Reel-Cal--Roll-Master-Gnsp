import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/calculation_result.dart';
import '../../providers/calculation_provider.dart';
import '../../utils/calculator_engine.dart';
import '../../utils/unit_converter.dart';
import '../../widgets/unit_input_field.dart';
import '../../widgets/calculate_button.dart';

class SheetCountScreen extends StatefulWidget {
  const SheetCountScreen({super.key});

  @override
  State<SheetCountScreen> createState() => _SheetCountScreenState();
}

class _SheetCountScreenState extends State<SheetCountScreen> {
  final _lengthController = TextEditingController();
  final _sheetLengthController = TextEditingController();
  final _wasteController = TextEditingController(text: '0');
  final _spmController = TextEditingController();

  String _lengthUnit = 'm';
  String _sheetLengthUnit = 'mm';

  Map<String, dynamic>? _result;
  String? _error;

  @override
  void dispose() {
    _lengthController.dispose();
    _sheetLengthController.dispose();
    _wasteController.dispose();
    _spmController.dispose();
    super.dispose();
  }

  void _calculate() {
    setState(() {
      _error = null;
      _result = null;
    });

    final lengthValue = double.tryParse(_lengthController.text);
    final sheetLengthValue = double.tryParse(_sheetLengthController.text);
    final wasteValue = double.tryParse(_wasteController.text) ?? 0;
    final spmValue = double.tryParse(_spmController.text);

    if (lengthValue == null || sheetLengthValue == null) {
      setState(() {
        _error = 'Please enter roll length and sheet length';
      });
      return;
    }

    final lengthMeters = UnitConverter.toMeters(lengthValue, _lengthUnit);
    final sheetLengthMm = UnitConverter.fromMeters(
      UnitConverter.toMeters(sheetLengthValue, _sheetLengthUnit),
      'mm',
    );

    final result = CalculatorEngine.calculateSheetCount(
      rollLength: lengthMeters,
      sheetLength: sheetLengthMm,
      wastePercentage: wasteValue,
      sheetsPerMinute: spmValue,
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
      calculatorType: CalculatorType.sheetCount.displayName,
      inputs: {
        'Roll Length': '$lengthValue $_lengthUnit',
        'Sheet Length': '$sheetLengthValue $_sheetLengthUnit',
        'Waste': '$wasteValue %',
      },
      outputs: {
        'Total Sheets': '${result['totalSheets']}',
        'Usable Sheets': '${result['usableSheets']}',
        'Waste Length': '${UnitConverter.formatNumber(result['wasteLength'])} m',
      },
      timestamp: DateTime.now(),
    );

    context.read<CalculationProvider>().addCalculation(calcResult);
  }

  void _clear() {
    setState(() {
      _lengthController.clear();
      _sheetLengthController.clear();
      _wasteController.text = '0';
      _spmController.clear();
      _result = null;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(CalculatorType.sheetCount.displayName),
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
                          CalculatorType.sheetCount.description,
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
              label: 'Sheet/Piece Length',
              controller: _sheetLengthController,
              units: UnitConverter.getLengthUnits(),
              selectedUnit: _sheetLengthUnit,
              onUnitChanged: (value) => setState(() => _sheetLengthUnit = value!),
            ),
            const SizedBox(height: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Waste Percentage',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _wasteController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    hintText: '0',
                    suffixText: '%',
                    helperText: 'Expected waste during production (0-100)',
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sheets per Minute (Optional)',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _spmController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    hintText: 'Production rate',
                    helperText: 'For production time estimation',
                    contentPadding: EdgeInsets.symmetric(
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
    final totalSheets = _result!['totalSheets'] as int;
    final usableSheets = _result!['usableSheets'] as int;
    final wasteSheets = _result!['wasteSheets'] as int;
    final wasteLength = _result!['wasteLength'] as double;
    final usablePercentage = _result!['usablePercentage'] as double;
    final productionTime = _result!['productionTimeMinutes'] as double?;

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
            _buildResultRow('Total Sheets', '$totalSheets'),
            const SizedBox(height: 12),
            _buildResultRow('Usable Sheets', '$usableSheets',
                subtext: '${UnitConverter.formatNumber(usablePercentage, decimals: 1)}% of total'),
            const SizedBox(height: 12),
            _buildResultRow('Waste Sheets', '$wasteSheets'),
            const SizedBox(height: 12),
            _buildResultRow(
              'Waste Length',
              '${UnitConverter.formatNumber(wasteLength)} m',
            ),
            if (productionTime != null) ...[
              const SizedBox(height: 12),
              _buildResultRow(
                'Production Time',
                '${UnitConverter.formatNumber(productionTime)} minutes',
                subtext: '≈ ${(productionTime / 60).toStringAsFixed(1)} hours',
              ),
            ],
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

  Widget _buildResultRow(String label, String value, {String? subtext}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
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
        ),
        if (subtext != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              subtext,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic,
                  ),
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
              'Sheets = (Roll Length - Waste) / Sheet Length',
              style: TextStyle(fontFamily: 'monospace'),
            ),
            SizedBox(height: 16),
            Text('Where:'),
            Text('• Roll Length in meters'),
            Text('• Sheet Length in meters'),
            Text('• Waste as percentage of total length'),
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
