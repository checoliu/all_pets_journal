import 'package:flutter/material.dart';

abstract final class AppIconScale {
  static const maxFactor = 1.22;
  static const _referenceFontSize = 16.0;

  static double factorFor(TextScaler textScaler) {
    final textFactor =
        textScaler.scale(_referenceFontSize) / _referenceFontSize;
    final iconGrowth = ((textFactor - 1) * 0.15)
        .clamp(0.0, maxFactor - 1)
        .toDouble();
    return 1 + iconGrowth;
  }

  static double factorOf(BuildContext context) {
    return factorFor(MediaQuery.textScalerOf(context));
  }

  static double sizeOf(BuildContext context, double baseSize) {
    return baseSize * factorOf(context);
  }

  static double navigationBarHeightOf(BuildContext context) {
    final progress = (factorOf(context) - 1) / (maxFactor - 1);
    return 72 + (8 * progress);
  }
}

class AppScaledIcon extends StatelessWidget {
  const AppScaledIcon(
    this.icon, {
    this.baseSize = 24,
    this.color,
    this.semanticLabel,
    super.key,
  });

  final IconData icon;
  final double baseSize;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Icon(
      icon,
      size: AppIconScale.sizeOf(context, baseSize),
      color: color,
      semanticLabel: semanticLabel,
    );
  }
}
