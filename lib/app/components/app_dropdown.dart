import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AppDropdown<T> extends StatelessWidget {
  final String label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final String? hint;
  final String? Function(T?)? validator;
  final bool enabled;

  const AppDropdown({
    Key? key,
    required this.label,
    this.value,
    required this.items,
    this.onChanged,
    this.hint,
    this.validator,
    this.enabled = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: AppTheme.fontSizeMd,
            fontWeight: AppTheme.fontWeightMedium,
            color: AppTheme.getTextColor(context),
          ),
        ),
        const SizedBox(height: AppTheme.spacingMd),
        DropdownButtonFormField<T>(
          value: value,
          items: items,
          onChanged: enabled ? onChanged : null,
          validator: validator,
          isExpanded: true,
          hint: hint != null
              ? Text(
                  hint!,
                  style: TextStyle(
                    color: AppTheme.getSecondaryTextColor(context),
                    fontSize: AppTheme.fontSizeMd,
                  ),
                )
              : null,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppTheme.getCardColor(context),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
              borderSide: BorderSide(color: AppTheme.getBorderColor(context)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
              borderSide: BorderSide(color: AppTheme.getBorderColor(context)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
              borderSide: const BorderSide(color: AppTheme.primaryStart, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
              borderSide: const BorderSide(color: AppTheme.statusOverdueText),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacingLg,
              vertical: AppTheme.spacingMd,
            ),
          ),
          style: TextStyle(
            color: AppTheme.getTextColor(context),
            fontSize: AppTheme.fontSizeMd,
          ),
          dropdownColor: AppTheme.getCardColor(context),
          icon: Icon(
            Icons.keyboard_arrow_down,
            color: AppTheme.getSecondaryTextColor(context),
          ),
        ),
      ],
    );
  }
}
