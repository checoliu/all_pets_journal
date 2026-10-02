import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import 'app_labeled_field.dart';

class AppChoiceOption<T> {
  const AppChoiceOption({
    required this.id,
    required this.value,
    required this.label,
    this.subtitle,
    this.icon,
  });

  final String id;
  final T value;
  final String label;
  final String? subtitle;
  final IconData? icon;
}

abstract final class AppChoiceSheet {
  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required List<AppChoiceOption<T>> options,
    T? selectedValue,
    String cancelLabel = '取消',
  }) {
    FocusScope.of(context).unfocus();
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.28),
      builder: (sheetContext) {
        final maxHeight = MediaQuery.sizeOf(sheetContext).height * 0.72;
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.sm,
            0,
            AppSpacing.sm,
            AppSpacing.sm,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: Material(
              key: const Key('app-choice-sheet'),
              color: AppColors.warmSurface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(26),
                bottom: Radius.circular(20),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.md,
                      AppSpacing.sm,
                      AppSpacing.xs,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: Theme.of(sheetContext).textTheme.titleLarge,
                          ),
                        ),
                        TextButton(
                          key: const Key('cancel-app-choice'),
                          onPressed: () => Navigator.of(sheetContext).pop(),
                          child: Text(cancelLabel),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Flexible(
                    child: ListView.separated(
                      key: const Key('app-choice-options'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      shrinkWrap: true,
                      itemCount: options.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.xxs),
                      itemBuilder: (context, index) {
                        final option = options[index];
                        final selected = option.value == selectedValue;
                        return Material(
                          key: Key('app-choice-option-surface-${option.id}'),
                          color: selected
                              ? AppColors.orangeSoft
                              : Colors.transparent,
                          borderRadius: AppRadius.medium,
                          clipBehavior: Clip.antiAlias,
                          child: ListTile(
                            key: Key('app-choice-option-${option.id}'),
                            tileColor: Colors.transparent,
                            leading: option.icon == null
                                ? null
                                : Icon(option.icon, color: AppColors.inkMuted),
                            title: Text(option.label),
                            subtitle: option.subtitle == null
                                ? null
                                : Text(option.subtitle!),
                            trailing: selected
                                ? const Icon(
                                    Icons.check_circle_rounded,
                                    color: AppColors.orange,
                                  )
                                : null,
                            onTap: () =>
                                Navigator.of(sheetContext).pop(option.value),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class AppChoiceField<T> extends StatelessWidget {
  const AppChoiceField({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.sheetTitle,
    this.enabled = true,
    this.helperText,
    super.key,
  });

  final String label;
  final T value;
  final List<AppChoiceOption<T>> options;
  final ValueChanged<T> onChanged;
  final String? sheetTitle;
  final bool enabled;
  final String? helperText;

  @override
  Widget build(BuildContext context) {
    final selected = options.firstWhere(
      (option) => option.value == value,
      orElse: () => options.first,
    );
    return AppLabeledField(
      label: label,
      announceLabel: false,
      child: Semantics(
        button: true,
        label: '$label，当前选择${selected.label}',
        child: InkWell(
          borderRadius: AppRadius.medium,
          onTap: enabled
              ? () async {
                  final result = await AppChoiceSheet.show<T>(
                    context: context,
                    title: sheetTitle ?? '选择$label',
                    options: options,
                    selectedValue: value,
                  );
                  if (result != null && context.mounted) {
                    onChanged(result);
                  }
                }
              : null,
          child: InputDecorator(
            decoration: InputDecoration(
              helperText: helperText,
              enabled: enabled,
              suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded),
            ),
            child: Text(selected.label),
          ),
        ),
      ),
    );
  }
}

class AppSegmentedChoice<T> extends StatelessWidget {
  const AppSegmentedChoice({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.enabled = true,
    this.keyPrefix = 'segmented-choice',
    this.helperText,
    this.labelKey,
    this.helperTextKey,
    this.splitFirstOptionBelowWidth,
    this.narrowFirstOptionLabel,
    super.key,
  });

  final String label;
  final T value;
  final List<AppChoiceOption<T>> options;
  final ValueChanged<T> onChanged;
  final bool enabled;
  final String keyPrefix;
  final String? helperText;
  final Key? labelKey;
  final Key? helperTextKey;
  final double? splitFirstOptionBelowWidth;
  final String? narrowFirstOptionLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          key: labelKey,
          style: Theme.of(
            context,
          ).textTheme.labelLarge?.copyWith(color: AppColors.inkMuted),
        ),
        const SizedBox(height: AppSpacing.xs),
        LayoutBuilder(
          builder: (context, constraints) {
            final splitFirst =
                options.length > 1 &&
                splitFirstOptionBelowWidth != null &&
                constraints.maxWidth < splitFirstOptionBelowWidth!;
            if (!splitFirst) {
              return Wrap(
                key: Key('$keyPrefix-options'),
                alignment: WrapAlignment.start,
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [for (final option in options) _buildChip(option)],
              );
            }
            return Column(
              key: Key('$keyPrefix-options'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildChip(
                  options.first,
                  labelOverride: narrowFirstOptionLabel,
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  alignment: WrapAlignment.start,
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final option in options.skip(1)) _buildChip(option),
                  ],
                ),
              ],
            );
          },
        ),
        if (helperText != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            helperText!,
            key: helperTextKey,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.inkMuted),
          ),
        ],
      ],
    );
  }

  Widget _buildChip(AppChoiceOption<T> option, {String? labelOverride}) {
    return ChoiceChip(
      key: Key('$keyPrefix-${option.id}'),
      label: Text(labelOverride ?? option.label),
      selected: option.value == value,
      showCheckmark: true,
      selectedColor: AppColors.orangeSoft,
      side: const BorderSide(color: AppColors.outline),
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.pill),
      onSelected: enabled
          ? (selected) {
              if (selected) {
                onChanged(option.value);
              }
            }
          : null,
    );
  }
}
