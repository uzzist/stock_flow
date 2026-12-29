import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class NumberField extends StatelessWidget {
  static const int maxValue = 999999999;
  static final int _maxDigits = '$maxValue'.length;

  final TextEditingController controller;
  final String label;
  final String? helperText;
  final bool enabled;
  final FormFieldValidator<int>? validator;
  final ValueChanged<String>? onChanged;

  const NumberField({
    required this.controller,
    required this.label,
    this.helperText,
    this.enabled = true,
    this.validator,
    this.onChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      onChanged: onChanged,
      textInputAction: TextInputAction.next,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(_maxDigits),
      ],
      decoration: InputDecoration(labelText: label, helperText: helperText),
      validator: (value) {
        final number = int.tryParse(value ?? '');
        if (number == null) return 'Enter a whole number';
        return validator?.call(number);
      },
    );
  }
}
