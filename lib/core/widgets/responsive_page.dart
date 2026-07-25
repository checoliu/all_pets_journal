import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

class ResponsivePage extends StatelessWidget {
  const ResponsivePage({
    required this.child,
    this.maxWidth = 860,
    this.scrollable = true,
    this.padding,
    super.key,
  });

  final Widget child;
  final double maxWidth;
  final bool scrollable;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final horizontal = MediaQuery.sizeOf(context).width < 480 ? 16.0 : 24.0;
    final content = Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding:
              padding ??
              EdgeInsets.fromLTRB(
                horizontal,
                AppSpacing.lg,
                horizontal,
                AppSpacing.xxl,
              ),
          child: child,
        ),
      ),
    );
    return SafeArea(
      bottom: false,
      child: scrollable ? SingleChildScrollView(child: content) : content,
    );
  }
}
