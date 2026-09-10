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
    this.attachments = const [],
    this.isPickingAttachment = false,
    this.attachmentError,
    this.onPickAttachment,
    this.onRemoveAttachment,
    this.onReplaceAttachment,
    this.onDismissKeyboard,
    this.onSend,
    this.onChanged,
    this.isSending = false,
    this.sendUnavailableReason = '小万还在准备中',
    super.key,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final List<XiaowanAttachmentDraft> attachments;
  final bool attachmentPickerSupported;
  final bool isPickingAttachment;
  final String? attachmentError;
  final VoidCallback? onPickAttachment;
  final ValueChanged<int>? onRemoveAttachment;
  final ValueChanged<int>? onReplaceAttachment;
  final VoidCallback? onDismissKeyboard;
  final VoidCallback? onSend;
  final ValueChanged<String>? onChanged;
  final bool isSending;
  final String sendUnavailableReason;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: focusNode,
      builder: (context, _) => SafeArea(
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
            border: Border.all(
              color: AppColors.outline.withValues(alpha: 0.45),
            ),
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
                if (attachments.isNotEmpty) ...[
                  _AttachmentPreview(
                    attachments: attachments,
                    onRemove: isPickingAttachment ? null : onRemoveAttachment,
                    onReplace: isPickingAttachment ? null : onReplaceAttachment,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                if (focusNode.hasFocus)
                  _KeyboardToolbar(
                    onDone: onDismissKeyboard ?? focusNode.unfocus,
                  ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _AttachmentButton(
                      attachmentCount: attachments.length,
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
                        onTapOutside: (_) =>
                            (onDismissKeyboard ?? focusNode.unfocus).call(),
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
                      label: onSend == null
                          ? '发送，$sendUnavailableReason'
                          : '发送',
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
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.danger,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _KeyboardToolbar extends StatelessWidget {
  const _KeyboardToolbar({required this.onDone});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const Key('xiaowan-keyboard-toolbar'),
      height: 36,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton.icon(
            key: const Key('xiaowan-keyboard-done'),
            onPressed: onDone,
            icon: const Icon(Icons.keyboard_hide_rounded, size: 18),
            label: const Text('完成'),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.greenText,
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ),
    );
  }
}

class _AttachmentButton extends StatelessWidget {
  const _AttachmentButton({
    required this.attachmentCount,
    required this.isSupported,
    required this.isPicking,
    required this.onPressed,
  });

  final int attachmentCount;
  final bool isSupported;
  final bool isPicking;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final hasReachedLimit = attachmentCount >= maxXiaowanImageAttachments;
    final canPick =
        isSupported && !isPicking && !hasReachedLimit && onPressed != null;
    final actionLabel = attachmentCount == 0 ? '添加照片' : '继续添加照片';
    final semanticLabel = !isSupported
        ? '$actionLabel，当前平台暂不支持'
        : hasReachedLimit
        ? '最多添加 $maxXiaowanImageAttachments 张照片'
        : actionLabel;
    return Semantics(
      button: true,
      enabled: canPick,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Tooltip(
          message: !isSupported
              ? '当前平台暂不支持添加照片'
              : hasReachedLimit
              ? '最多添加 $maxXiaowanImageAttachments 张照片'
              : actionLabel,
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
  const _AttachmentPreview({
    required this.attachments,
    required this.onRemove,
    required this.onReplace,
  });

  final List<XiaowanAttachmentDraft> attachments;
  final ValueChanged<int>? onRemove;
  final ValueChanged<int>? onReplace;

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xxs,
              AppSpacing.xxs,
              AppSpacing.xxs,
              0,
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Row(
                    children: [
                      Text(
                        '照片草稿',
                        style: TextStyle(
                          color: AppColors.inkMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(width: AppSpacing.xs),
                      Flexible(
                        child: Text(
                          '仅本页保留',
                          key: Key('xiaowan-attachment-helper'),
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.inkMuted,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${attachments.length}/$maxXiaowanImageAttachments 张',
                  key: const Key('xiaowan-attachment-count'),
                  style: const TextStyle(
                    color: AppColors.greenText,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          SizedBox(
            height: 70,
            child: ListView.separated(
              key: const Key('xiaowan-attachment-list'),
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
              itemCount: attachments.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs),
              itemBuilder: (context, index) => _AttachmentThumbnail(
                key: Key('xiaowan-attachment-thumbnail-$index'),
                attachment: attachments[index],
                index: index,
                onRemove: onRemove == null ? null : () => onRemove!(index),
                onReplace: onReplace == null ? null : () => onReplace!(index),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AttachmentThumbnail extends StatelessWidget {
  const _AttachmentThumbnail({
    required this.attachment,
    required this.index,
    required this.onRemove,
    required this.onReplace,
    super.key,
  });

  final XiaowanAttachmentDraft attachment;
  final int index;
  final VoidCallback? onRemove;
  final VoidCallback? onReplace;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 70,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned.fill(
            child: Semantics(
              button: true,
              enabled: onReplace != null,
              label: '更换第 ${index + 1} 张照片',
              child: ExcludeSemantics(
                child: GestureDetector(
                  key: Key('replace-xiaowan-attachment-$index'),
                  behavior: HitTestBehavior.opaque,
                  onTap: onReplace,
                  child: ClipRRect(
                    borderRadius: AppRadius.small,
                    child: Image.memory(
                      attachment.bytes,
                      key: index == 0
                          ? const Key('xiaowan-attachment-image')
                          : Key('xiaowan-attachment-image-$index'),
                      width: 70,
                      height: 70,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 3,
            right: 3,
            child: Semantics(
              button: true,
              enabled: onRemove != null,
              label: '移除第 ${index + 1} 张照片',
              child: ExcludeSemantics(
                child: Tooltip(
                  message: '移除照片',
                  child: IconButton.filled(
                    key: Key('remove-xiaowan-attachment-$index'),
                    onPressed: onRemove,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(
                      width: 28,
                      height: 28,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.warmSurface.withValues(
                        alpha: 0.92,
                      ),
                      foregroundColor: AppColors.inkMuted,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                    ),
                    iconSize: 16,
                    icon: const Icon(Icons.close_rounded),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
