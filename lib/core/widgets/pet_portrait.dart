import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';

class PetPortrait extends StatefulWidget {
  const PetPortrait({
    required this.petName,
    this.image,
    this.size = 56,
    this.showBorder = true,
    this.onAddPhoto,
    super.key,
  });

  final String petName;
  final ImageProvider<Object>? image;
  final double size;
  final bool showBorder;
  final VoidCallback? onAddPhoto;

  @override
  State<PetPortrait> createState() => _PetPortraitState();
}

class _PetPortraitState extends State<PetPortrait> {
  bool _imageFailed = false;
  bool _failureUpdateScheduled = false;
  bool _pressed = false;

  @override
  void didUpdateWidget(covariant PetPortrait oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.image != widget.image) {
      _imageFailed = false;
      _failureUpdateScheduled = false;
    }
  }

  void _scheduleImageFailure() {
    if (_imageFailed || _failureUpdateScheduled) {
      return;
    }
    _failureUpdateScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _imageFailed = true;
        _failureUpdateScheduled = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasPhoto = widget.image != null && !_imageFailed;
    final label = _imageFailed
        ? '${widget.petName}的照片暂时无法显示'
        : hasPhoto
        ? widget.onAddPhoto == null
              ? '${widget.petName}的照片'
              : '管理${widget.petName}的照片'
        : widget.onAddPhoto == null
        ? '${widget.petName}暂未添加照片'
        : '为${widget.petName}添加照片';
    final borderRadius = BorderRadius.circular(widget.size * 0.28);
    final interactive = widget.onAddPhoto != null;
    final content = SizedBox.square(
      dimension: widget.size,
      child: DecoratedBox(
        key: Key(
          hasPhoto
              ? 'pet-portrait-photo-surface'
              : 'pet-portrait-empty-surface',
        ),
        decoration: BoxDecoration(
          color: Color.lerp(AppColors.cream, AppColors.warmWhite, 0.35),
          border: widget.showBorder
              ? Border.all(color: AppColors.outline.withValues(alpha: 0.76))
              : Border.all(color: Colors.transparent),
          borderRadius: borderRadius,
          boxShadow: hasPhoto
              ? const [
                  BoxShadow(
                    color: Color(0x184E3B2D),
                    blurRadius: 16,
                    offset: Offset(0, 5),
                  ),
                ]
              : null,
        ),
        child: ClipRRect(
          borderRadius: borderRadius,
          child: hasPhoto
              ? Image(
                  image: widget.image!,
                  fit: BoxFit.cover,
                  frameBuilder:
                      (context, child, frame, wasSynchronouslyLoaded) {
                        if (wasSynchronouslyLoaded || frame != null) {
                          return child;
                        }
                        return const Center(
                          child: SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        );
                      },
                  errorBuilder: (context, error, stackTrace) {
                    _scheduleImageFailure();
                    return _EmptyPortrait(
                      size: widget.size,
                      label: '照片暂时无法显示',
                      interactive: false,
                    );
                  },
                )
              : _EmptyPortrait(
                  size: widget.size,
                  label: _imageFailed
                      ? '照片暂时无法显示'
                      : interactive
                      ? '添加照片'
                      : '暂无照片',
                  interactive: interactive && !_imageFailed,
                ),
        ),
      ),
    );
    final actionable = widget.onAddPhoto == null
        ? content
        : Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: borderRadius,
              onTap: widget.onAddPhoto,
              onHighlightChanged: (value) {
                if (mounted) setState(() => _pressed = value);
              },
              child: content,
            ),
          );
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      container: true,
      image: hasPhoto,
      button: widget.onAddPhoto != null,
      label: label,
      child: ExcludeSemantics(
        child: AnimatedScale(
          scale: _pressed ? AppMotion.pressedScale : 1,
          duration: disableAnimations ? Duration.zero : AppMotion.fastPress,
          curve: AppMotion.standardCurve,
          child: actionable,
        ),
      ),
    );
  }
}

class _EmptyPortrait extends StatelessWidget {
  const _EmptyPortrait({
    required this.size,
    required this.label,
    required this.interactive,
  });

  final double size;
  final String label;
  final bool interactive;

  @override
  Widget build(BuildContext context) {
    final showText = size >= 72;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(size * 0.1),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              interactive ? Icons.add_a_photo_outlined : Icons.photo_outlined,
              size: size * (showText ? 0.28 : 0.42),
              color: interactive ? AppColors.orangeText : AppColors.inkMuted,
            ),
            if (showText) ...[
              SizedBox(height: size * 0.05),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: interactive
                        ? AppColors.orangeText
                        : AppColors.inkMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
