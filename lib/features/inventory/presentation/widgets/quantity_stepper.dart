import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/number_field.dart';

class QuantityStepper extends StatelessWidget {
  static const double _buttonSize = 56;

  final TextEditingController controller;
  final String label;
  final String? helperText;
  final int emptyValue;
  final bool enabled;
  final FormFieldValidator<int> validator;
  final VoidCallback onChanged;

  const QuantityStepper({
    required this.controller,
    required this.label,
    required this.validator,
    required this.onChanged,
    this.helperText,
    this.emptyValue = 0,
    this.enabled = true,
    super.key,
  });

  int get _value => int.tryParse(controller.text) ?? emptyValue;

  void _step(int change) {
    controller.text = '${_value + change}';
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        _StepButton(
          tooltip: 'Decrease quantity',
          icon: Icons.remove,
          onPressed: enabled && _value > 0 ? () => _step(-1) : null,
        ),
        Expanded(
          child: NumberField(
            controller: controller,
            label: label,
            helperText: helperText,
            enabled: enabled,
            validator: validator,
            onChanged: (_) => onChanged(),
          ),
        ),
        _StepButton(
          tooltip: 'Increase quantity',
          icon: Icons.add,
          onPressed: enabled && _value < NumberField.maxValue
              ? () => _step(1)
              : null,
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;

  const _StepButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      tooltip: tooltip,
      style: IconButton.styleFrom(
        fixedSize: const Size.square(QuantityStepper._buttonSize),
      ),
      icon: Icon(icon),
      onPressed: onPressed,
    );
  }
}
