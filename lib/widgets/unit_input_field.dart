import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Reusable input field with unit dropdown
class UnitInputField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final List<String> units;
  final String selectedUnit;
  final ValueChanged<String?> onUnitChanged;
  final String? errorText;
  final String? helperText;
  final bool readOnly;

  const UnitInputField({
    super.key,
    required this.label,
    required this.controller,
    required this.units,
    required this.selectedUnit,
    required this.onUnitChanged,
    this.errorText,
    this.helperText,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: TextField(
                controller: controller,
                readOnly: readOnly,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                ],
                decoration: InputDecoration(
                  hintText: '0.00',
                  errorText: errorText,
                  helperText: helperText,
                  helperMaxLines: 2,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: selectedUnit,
                decoration: const InputDecoration(
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),
                items: units.map((unit) {
                  return DropdownMenuItem(
                    value: unit,
                    child: Text(
                      unit,
                      style: const TextStyle(fontSize: 14),
                    ),
                  );
                }).toList(),
                onChanged: readOnly ? null : onUnitChanged,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
