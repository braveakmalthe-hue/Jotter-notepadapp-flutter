import 'package:flutter/material.dart';
import 'package:jotter/theme.dart';

class ColorPickerWidget extends StatelessWidget {
  final int selectedColor;
  final Function(int) onColorSelected;

  const ColorPickerWidget({
    super.key,
    required this.selectedColor,
    required this.onColorSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      children: NoteColors.all.map((color) {
        final isSelected = color.value == selectedColor;
        return GestureDetector(
          onTap: () => onColorSelected(color.value),
          child: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: isSelected ? color : color.withValues(alpha: 0.5),
                width: isSelected ? 3 : 2,
              ),
            ),
            child: isSelected
                ? Icon(Icons.check, color: color, size: 28)
                : null,
          ),
        );
      }).toList(),
    );
  }
}
