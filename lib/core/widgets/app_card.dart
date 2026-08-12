import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.color = AppColors.warmSurface,
    this.showShadow = false,
    this.semanticLabel,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color color;
  final bool showShadow;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);
    final materialChild = onTap == null
        ? content
        : Semantics(
            button: true,
            container: true,
            label: semanticLabel,
            child: InkWell(
              borderRadius: AppRadius.large,
              onTap: onTap,
              child: content,
            ),
          );
    return Container(
      decoration: BoxDecoration(
        borderRadius: AppRadius.large,
        border: Border.all(color: AppColors.outline),
        boxShadow: showShadow ? AppShadows.soft : null,
      ),
      child: Material(
        color: color,
        borderRadius: AppRadius.large,
        clipBehavior: Clip.antiAlias,
        child: materialChild,
      ),
    );
  }
}
