import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../domain/xiaowan_attachment_draft.dart';

class AiComposer extends StatelessWidget {
  const AiComposer({
    required this.controller,
    required this.focusNode,
    required this.attachmentPickerSupported,
    this.attachment,
    this.isPickingAttachment = false,
    this.attachmentError,
    this.onPickAttachment,
    this.onRemoveAttachment,
    this.onSend,
    this.onChanged,
    this.isSending = false,
    this.sendUnavailableReason = '小万还在准备中',
    super.key,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final XiaowanAttachmentDraft? attachment;
  final bool attachmentPickerSupported;
  final bool isPickingAttachment;
  final String? attachmentError;
  final VoidCallback? onPickAttachment;
  final VoidCallback? onRemoveAttachment;
  final VoidCallback? onSend;
  final ValueChanged<String>? onChanged;
  final bool isSending;
  final String sendUnavailableReason;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: DecoratedBox(
        key: const Key('xiaowan-composer-surface'),
        decoration: BoxDecoration(
          color: AppColors.warmSurface,
          borderRadius: AppRadius.large,
          border: Border.all(color: AppColors.outline.withValues(alpha: 0.45)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A4E3B2D),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xs,
            AppSpacing.xxs,
            AppSpacing.xs,
            AppSpacing.xxs,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (attachment != null) ...[
                _AttachmentPreview(
                  attachment: attachment!,
                  onRemove: isPickingAttachment ? null : onRemoveAttachment,
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _AttachmentButton(
                    hasAttachment: attachment != null,
                    isSupported: attachmentPickerSupported,
                    isPicking: isPickingAttachment,
                    onPressed: onPickAttachment,
                  ),
                  Expanded(
                    child: TextField(
                      key: const Key('ai-composer-field'),
                      controller: controller,
                      focusNode: focusNode,
                      minLines: 1,
                      maxLines: 5,
                      textInputAction: TextInputAction.newline,
                      onChanged: onChanged,
                      decoration: const InputDecoration(
                        hintText: '和小万说点什么…',
                        border: InputBorder.none,
                        filled: false,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                          vertical: AppSpacing.sm,
                        ),
                      ),
                    ),
                  ),
                  Semantics(
                    button: true,
                    enabled: onSend != null,
                    label: onSend == null ? '发送，$sendUnavailableReason' : '发送',
                    child: ExcludeSemantics(
                      child: Tooltip(
                        message: onSend == null
                            ? sendUnavailableReason
                            : '发送给小万',
                        child: IconButton.filled(
                          key: const Key('ai-send-button'),
                          onPressed: isSending ? null : onSend,
                          icon: isSending
                              ? const SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.arrow_upward_rounded),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (!attachmentPickerSupported) ...[
                const SizedBox(height: AppSpacing.xxs),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                  child: Text(
                    '当前 Web 版本暂不支持添加照片。',
                    key: Key('xiaowan-attachment-unavailable'),
                    style: TextStyle(color: AppColors.inkMuted, fontSize: 12),
                  ),
                ),
              ],
              if (attachmentError != null) ...[
                const SizedBox(height: AppSpacing.xxs),
                Semantics(
                  liveRegion: true,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                    ),
                    child: Text(
                      attachmentError!,
                      key: const Key('xiaowan-attachment-error'),
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: AppColors.danger),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _AttachmentButton extends StatelessWidget {
  const _AttachmentButton({
    required this.hasAttachment,
    required this.isSupported,
    required this.isPicking,
    required this.onPressed,
  });

  final bool hasAttachment;
  final bool isSupported;
  final bool isPicking;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final canPick = isSupported && !isPicking && onPressed != null;
    final actionLabel = hasAttachment ? '更换照片' : '添加照片';
    final semanticLabel = isSupported ? actionLabel : '$actionLabel，当前平台暂不支持';
    return Semantics(
      button: true,
      enabled: canPick,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Tooltip(
          message: isSupported ? actionLabel : '当前平台暂不支持添加照片',
          child: IconButton.filledTonal(
            key: const Key('ai-attachment-button'),
            onPressed: canPick ? onPressed : null,
            icon: isPicking
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.photo_library_outlined),
          ),
        ),
      ),
    );
  }
}

class _AttachmentPreview extends StatelessWidget {
  const _AttachmentPreview({required this.attachment, required this.onRemove});

  final XiaowanAttachmentDraft attachment;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('xiaowan-attachment-preview'),
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.xs,
        AppSpacing.xs,
        AppSpacing.xs,
        0,
      ),
      padding: const EdgeInsets.all(AppSpacing.xxs),
      decoration: BoxDecoration(
        color: Color.lerp(AppColors.orangeSoft, AppColors.warmWhite, 0.76),
        borderRadius: AppRadius.medium,
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: AppRadius.small,
            child: Image.memory(
              attachment.bytes,
              key: const Key('xiaowan-attachment-image'),
              width: 56,
              height: 56,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('照片草稿', style: TextStyle(fontWeight: FontWeight.w700)),
                SizedBox(height: 2),
                Text(
                  '仅本页保留',
                  key: Key('xiaowan-attachment-helper'),
                  style: TextStyle(color: AppColors.inkMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          Semantics(
            button: true,
            enabled: onRemove != null,
            label: '移除照片',
            child: ExcludeSemantics(
              child: Tooltip(
                message: '移除照片',
                child: IconButton(
                  key: const Key('remove-xiaowan-attachment'),
                  onPressed: onRemove,
                  visualDensity: VisualDensity.compact,
                  iconSize: 20,
                  icon: const Icon(Icons.close_rounded),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
