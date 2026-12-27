import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'kit.dart';

/// Responsive filter chips with haptic feedback
/// Follows Material Design guidelines with smooth animations
class FilterChips<T> extends StatelessWidget {
  const FilterChips({
    super.key,
    required this.options,
    required this.selectedValue,
    required this.onSelected,
    this.allLabel = 'الكل',
    this.showAll = true,
  });

  final Map<T?, String> options;
  final T? selectedValue;
  final ValueChanged<T?> onSelected;
  final String allLabel;
  final bool showAll;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        itemCount: showAll ? options.length + 1 : options.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          // "All" chip
          if (showAll && index == 0) {
            return _FilterChip(
              label: allLabel,
              selected: selectedValue == null,
              onTap: () => _handleSelection(null),
            );
          }

          // Regular option chips
          final adjustedIndex = showAll ? index - 1 : index;
          final entry = options.entries.elementAt(adjustedIndex);

          return _FilterChip(
            label: entry.value,
            selected: selectedValue == entry.key,
            onTap: () => _handleSelection(entry.key),
          );
        },
      ),
    );
  }

  void _handleSelection(T? value) {
    if (selectedValue != value) {
      HapticFeedback.selectionClick();
      onSelected(value);
    }
  }
}

/// Internal filter chip widget with consistent styling
class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CiChip(
      label: label,
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}
