import 'package:flutter/material.dart';

/// Professional calculate button with hover effect and bold styling
class CalculateButton extends StatefulWidget {
  final VoidCallback onPressed;
  final String label;
  final IconData icon;

  const CalculateButton({
    super.key,
    required this.onPressed,
    this.label = 'Calculate',
    this.icon = Icons.calculate,
  });

  @override
  State<CalculateButton> createState() => _CalculateButtonState();
}

class _CalculateButtonState extends State<CalculateButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.identity()..scale(_isHovered ? 1.02 : 1.0),
        child: ElevatedButton.icon(
          onPressed: widget.onPressed,
          icon: Icon(widget.icon, size: 24),
          label: Text(
            widget.label,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
            backgroundColor: _isHovered 
                ? const Color(0xFF00796B) // Darker teal on hover
                : const Color(0xFF009688), // Teal
            foregroundColor: Colors.white,
            elevation: _isHovered ? 6 : 2,
            shadowColor: const Color(0xFF009688).withOpacity(0.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ),
    );
  }
}

/// Action buttons row with clear and calculate
class ActionButtonsRow extends StatelessWidget {
  final VoidCallback onClear;
  final VoidCallback onCalculate;

  const ActionButtonsRow({
    super.key,
    required this.onClear,
    required this.onCalculate,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onClear,
            icon: const Icon(Icons.clear, size: 20),
            label: const Text(
              'Clear',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 2,
          child: CalculateButton(
            onPressed: onCalculate,
          ),
        ),
      ],
    );
  }
}
