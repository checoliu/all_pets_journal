import 'package:flutter/material.dart';

import 'app_scaled_icon.dart';

enum AppButtonStyle { filled, outlined, text }

class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.style = AppButtonStyle.filled,
    this.expand = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AppButtonStyle style;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final child = switch (style) {
      AppButtonStyle.filled =>
        icon == null
            ? FilledButton(onPressed: onPressed, child: Text(label))
            : FilledButton.icon(
                onPressed: onPressed,
                icon: AppScaledIcon(icon!),
                label: Text(label),
              ),
      AppButtonStyle.outlined =>
        icon == null
            ? OutlinedButton(onPressed: onPressed, child: Text(label))
            : OutlinedButton.icon(
                onPressed: onPressed,
                icon: AppScaledIcon(icon!),
                label: Text(label),
              ),
      AppButtonStyle.text =>
        icon == null
            ? TextButton(onPressed: onPressed, child: Text(label))
            : TextButton.icon(
                onPressed: onPressed,
                icon: AppScaledIcon(icon!),
                label: Text(label),
              ),
    };
    return expand ? SizedBox(width: double.infinity, child: child) : child;
  }
}
