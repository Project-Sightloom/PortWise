import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';

/// Preset chips plus a box for any other whole number. Null means no limit.
class NumberChoice extends StatelessWidget {
  const NumberChoice({
    super.key,
    required this.value,
    required this.presets,
    required this.anyLabel,
    required this.presetLabel,
    required this.customLabel,
    required this.onChanged,
  });

  final int? value;
  final List<int> presets;
  final String anyLabel;
  final String Function(int) presetLabel;
  final String customLabel;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final custom = value != null && !presets.contains(value);
    return Column(
      spacing: 12,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.small,
          children: [
            ChoiceChip(
              label: Text(anyLabel),
              selected: value == null,
              onSelected: (_) => onChanged(null),
            ),
            for (final preset in presets)
              ChoiceChip(
                label: Text(presetLabel(preset)),
                selected: value == preset,
                onSelected: (_) => onChanged(preset),
              ),
          ],
        ),
        TextFormField(
          // Rebuilt when a chip takes over, so old typing is cleared.
          key: ValueKey(custom || value == null),
          initialValue: custom ? '$value' : '',
          decoration: InputDecoration(labelText: customLabel),
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(5),
          ],
          onChanged: (text) => onChanged(int.tryParse(text)),
        ),
      ],
    );
  }
}
