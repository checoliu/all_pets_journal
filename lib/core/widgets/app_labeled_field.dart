import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Keeps the field title outside its input border, including while focused.
class AppLabeledField extends StatelessWidget {
  const AppLabeledField({
    required this.label,
    required this.child,
    this.labelKey,
    this.announceLabel = true,
    super.key,
  });

  final String label;
  final Widget child;
  final Key? labelKey;
  final bool announceLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Text(
            label,
            key: labelKey,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.inkMuted,
              height: 1.4,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Theme(
          data: theme.copyWith(
            inputDecorationTheme: theme.inputDecorationTheme.copyWith(
              isDense: true,
              hintStyle: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.inkMuted,
              ),
              counterStyle: theme.textTheme.bodySmall?.copyWith(
                fontSize: 11,
                color: AppColors.inkMuted,
              ),
              helperMaxLines: 3,
              errorMaxLines: 3,
            ),
          ),
          child: announceLabel ? Semantics(label: label, child: child) : child,
        ),
      ],
    );
  }
}
