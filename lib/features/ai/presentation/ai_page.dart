import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_tag.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/responsive_page.dart';
import '../../pets/media/pet_photo_picker_provider.dart';
import '../controllers/xiaowan_attachment_controller.dart';
import '../controllers/xiaowan_conversation_controller.dart';
import '../domain/ai_chat_models.dart';
import '../providers/ai_providers.dart';
import 'ai_composer.dart';
import 'ai_message_bubble.dart';
import 'xiaowan_mark.dart';

class AiPage extends ConsumerStatefulWidget {
  const AiPage({super.key});

  @override
  ConsumerState<AiPage> createState() => _AiPageState();
}

class _AiPageState extends ConsumerState<AiPage> {
  static const _suggestions = <String>[
    '这几天能拍成什么故事？',
    '想一个 3 镜头小脚本',
    '让它自己讲讲这几天',
    '写一小段温柔旁白',
  ];

  final _composerController = TextEditingController();
  final _composerFocusNode = FocusNode();
  late final XiaowanAttachmentController _attachmentController;
  late final XiaowanConversationController _conversationController;
  var _idSequence = 0;

  @override
  void initState() {
    super.initState();
    _attachmentController = XiaowanAttachmentController(
      ref.read(petPhotoPickerProvider),
    )..addListener(_handleAttachmentChanged);
    _conversationController = XiaowanConversationController(
      service: ref.read(aiCreativeServiceProvider),
      attachmentUploader: ref.read(xiaowanAttachmentUploaderProvider),
      idGenerator: _nextId,
    )..addListener(_handleConversationChanged);
  }

  void _handleAttachmentChanged() {
    _conversationController.updateDraft(
      attachments: _attachmentController.attachments,
    );
    if (mounted) setState(() {});
  }

  void _handleConversationChanged() {
    if (!mounted) return;
    final state = _conversationController.state;
    if (state.draftText.isEmpty && _composerController.text.isNotEmpty) {
      _composerController.clear();
    }
    if (state.draftAttachments.isEmpty &&
        _attachmentController.attachments.isNotEmpty) {
      _attachmentController.clearPhotos();
    }
    setState(() {});
  }

  String _nextId() {
    _idSequence += 1;
    return 'xiaowan-${DateTime.now().microsecondsSinceEpoch}-$_idSequence';
  }

  @override
  void dispose() {
    _attachmentController
      ..removeListener(_handleAttachmentChanged)
      ..dispose();
    _conversationController
      ..removeListener(_handleConversationChanged)
      ..dispose();
    _composerController.dispose();
    _composerFocusNode.dispose();
    super.dispose();
  }

  void _fillSuggestion(String suggestion) {
    _composerController
      ..text = suggestion
      ..selection = TextSelection.collapsed(offset: suggestion.length);
    _composerFocusNode.requestFocus();
    _conversationController.updateDraft(text: suggestion);
  }

  void _dismissKeyboard() => _composerFocusNode.unfocus();

  Future<void> _pickAttachment() async {
    _dismissKeyboard();
    await _attachmentController.pickPhoto();
  }

  Future<void> _replaceAttachment(int index) async {
    _dismissKeyboard();
    await _attachmentController.replacePhotoAt(index);
  }

  Future<void> _send() => _conversationController.submit();

  @override
  Widget build(BuildContext context) {
    final conversation = _conversationController.state;
    final hasConversation = conversation.messages.isNotEmpty;
    final isSending =
        conversation.phase == XiaowanConversationPhase.submitting ||
        conversation.phase == XiaowanConversationPhase.streaming;
    return Scaffold(
      key: const Key('ai-page'),
      backgroundColor: AppColors.warmWhite,
      body: Column(
        children: [
          Expanded(
            child: ResponsivePage(
              maxWidth: 780,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    key: Key('xiaowan-header'),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      XiaowanMark(),
                      SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: PageHeader(title: '小万', subtitle: '陪你把日常变成灵感。'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  if (!hasConversation) ...[
                    Container(
                      key: const Key('xiaowan-intro-card'),
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.cream.withValues(alpha: 0.76),
                        borderRadius: AppRadius.large,
                        border: Border.all(
                          color: AppColors.outline.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const AppTag(
                            key: Key('ai-unavailable-status'),
                            label: '小万还在准备中',
                            color: AppColors.warmSurface,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            '从日常里，找点灵感',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          const _CapabilityGrid(),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      '聊点什么？',
                      key: const Key('xiaowan-suggestion-title'),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Column(
                      key: const Key('xiaowan-suggestion-grid'),
                      children: [
                        for (
                          var index = 0;
                          index < _suggestions.length;
                          index++
                        ) ...[
                          SizedBox(
                            width: double.infinity,
                            child: _SuggestionCard(
                              key: Key('xiaowan-suggestion-card-$index'),
                              actionKey: Key('ai-suggestion-$index'),
                              text: _suggestions[index],
                              index: index,
                              onPressed: () =>
                                  _fillSuggestion(_suggestions[index]),
                            ),
                          ),
                          if (index != _suggestions.length - 1)
                            const SizedBox(height: AppSpacing.sm),
                        ],
                      ],
                    ),
                  ] else ...[
                    for (final message in conversation.messages) ...[
                      AiMessageBubble(message: message),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    if (conversation.failure case final failure?)
                      _XiaowanFailureCard(
                        failure: failure,
                        onRetry: failure.retryable
                            ? _conversationController.retry
                            : null,
                      ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.lock_outline_rounded,
                        size: 16,
                        color: AppColors.greenText,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          '只使用你选择的内容，不会自动上传。',
                          key: const Key('ai-privacy-note'),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AppColors.inkMuted),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: AiComposer(
              controller: _composerController,
              focusNode: _composerFocusNode,
              attachments: _attachmentController.attachments,
              attachmentPickerSupported: _attachmentController.isSupported,
              isPickingAttachment: _attachmentController.isPicking,
              attachmentError: _attachmentController.errorMessage,
              onPickAttachment: _pickAttachment,
              onReplaceAttachment: _replaceAttachment,
              onRemoveAttachment: _attachmentController.removePhotoAt,
              onDismissKeyboard: _dismissKeyboard,
              onChanged: (value) =>
                  _conversationController.updateDraft(text: value),
              onSend: _conversationController.canSubmit ? _send : null,
              isSending: isSending,
              sendUnavailableReason:
                  _conversationController.state.phase ==
                      XiaowanConversationPhase.unavailable
                  ? '小万还在准备中'
                  : '输入内容后即可发送',
            ),
          ),
        ],
      ),
    );
  }
}

class _XiaowanFailureCard extends StatelessWidget {
  const _XiaowanFailureCard({required this.failure, required this.onRetry});

  final AiChatFailed failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        key: const Key('xiaowan-send-failure'),
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: AppColors.orangeSoft.withValues(alpha: 0.42),
          borderRadius: AppRadius.medium,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                failure.message,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
              ),
            ),
            if (onRetry != null)
              TextButton(
                key: const Key('xiaowan-retry-button'),
                onPressed: onRetry,
                child: const Text('再试一次'),
              ),
          ],
        ),
      ),
    );
  }
}

class _CapabilityGrid extends StatelessWidget {
  const _CapabilityGrid();

  static const _items = <String>['视频主题', '拍摄脚本', '旁白标题', '整理素材'];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      key: const Key('xiaowan-capability-grid'),
      builder: (context, constraints) {
        return Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [for (final item in _items) _CapabilityPill(text: item)],
        );
      },
    );
  }
}

class _CapabilityPill extends StatelessWidget {
  const _CapabilityPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.warmSurface.withValues(alpha: 0.86),
        borderRadius: AppRadius.pill,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: 7,
        ),
        child: Text(
          text,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: AppColors.greenText,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard({
    required this.actionKey,
    required this.text,
    required this.index,
    required this.onPressed,
    super.key,
  });

  final Key actionKey;
  final String text;
  final int index;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = <Color>[
      AppColors.orangeSoft,
      AppColors.blueSoft,
      AppColors.greenSoft,
      AppColors.cream,
    ];
    return Semantics(
      button: true,
      label: '小万，$text',
      child: Material(
        color: colors[index % colors.length].withValues(alpha: 0.5),
        borderRadius: AppRadius.large,
        child: InkWell(
          key: actionKey,
          onTap: onPressed,
          borderRadius: AppRadius.large,
          overlayColor: WidgetStatePropertyAll(
            AppColors.ink.withValues(alpha: 0.04),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Color.lerp(AppColors.ink, AppColors.inkMuted, 0.6),
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
