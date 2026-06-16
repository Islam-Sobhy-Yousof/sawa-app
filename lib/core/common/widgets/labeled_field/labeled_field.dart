import 'package:flutter/material.dart';

/// Wraps a form field with an Arabic RTL label and required asterisk
class LabeledField extends StatelessWidget {
  final String label;
  final Widget field;

  const LabeledField({super.key, required this.label, required this.field});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        RichText(
          text: TextSpan(
            children: [
              const TextSpan(
                text: '*',
                style: TextStyle(color: Colors.red, fontSize: 16),
              ),
              TextSpan(
                text: ' $label',
                style: const TextStyle(color: Colors.black, fontSize: 16),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        field,
      ],
    );
  }
}
