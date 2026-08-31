import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import 'ai_sparkles_icon.dart';

class XiaowanMark extends StatelessWidget {
  const XiaowanMark({this.size = 44, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final mark = DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.orangeSoft,
        shape: BoxShape.circle,
        boxShadow: const [
          BoxShadow(
            color: Color(0x124E3B2D),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: SizedBox.square(
        dimension: size,
        child: Center(
          child: ExcludeSemantics(
            child: AiSparklesIcon(size: size * 0.57, filled: true),
          ),
        ),
      ),
    );
    return Semantics(
      image: true,
      label: '小万',
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: disableAnimations ? 1 : 0.94, end: 1),
        duration: disableAnimations
            ? Duration.zero
            : AppMotion.normalTransition,
        curve: AppMotion.standardCurve,
        builder: (context, value, child) =>
            Transform.scale(scale: value, child: child),
        child: mark,
      ),
    );
  }
}
