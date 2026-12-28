import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../format/company_format.dart';
import '../theme/stb_colors.dart';
import '../theme/stb_tokens.dart';
import 'stb_text_field.dart';

/// حقل تاريخ يفتح منتقي التقويم.
class StbDateField extends StatelessWidget {
  const StbDateField({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.errorText,
    super.key,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final DateTime firstDate;
  final DateTime lastDate;
  final String? errorText;

  /// يفتح التقويم على القيمة، أو على اليوم داخل المدى المسموح.
  DateTime get _initialDate {
    final selected = value;
    if (selected != null) return selected;
    final today = DateTime.now();
    if (today.isBefore(firstDate)) return firstDate;
    return today.isAfter(lastDate) ? lastDate : today;
  }

  Future<void> _pick(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StbFieldLabel(label),
        InkWell(
          onTap: () => _pick(context),
          borderRadius: StbRadius.field,
          child: InputDecorator(
            decoration: InputDecoration(
              errorText: errorText,
              prefixIcon: Icon(
                LucideIcons.calendarDays,
                size: 18,
                color: colors.textMuted,
              ),
            ),
            child: Text(
              value == null ? 'اختر التاريخ' : context.fmt.day(value),
              style: textTheme.bodyMedium?.copyWith(
                color: value == null ? colors.textMuted : colors.textPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
