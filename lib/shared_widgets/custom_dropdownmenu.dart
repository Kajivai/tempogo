import 'package:flutter/material.dart';

class CustomDropdownFormField<T> extends StatelessWidget {
  final List<T> items;
  final T? value;
  final String? hintText;
  final String Function(T)? displayString;
  final ValueChanged<T?>? onChanged;
  final String? Function(T?)? validator;
  final double borderRadius;

  const CustomDropdownFormField({
    super.key,
    required this.items,
    this.value,
    this.hintText,
    this.displayString,
    this.onChanged,
    this.validator,
    this.borderRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      validator: validator,
      decoration: InputDecoration(
        hintText: hintText,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      items: items.map((item) {
        return DropdownMenuItem<T>(
          value: item,
          child: Text(
            displayString != null ? displayString!(item) : item.toString(),
            style: const TextStyle(fontSize: 16),
          ),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }
}
