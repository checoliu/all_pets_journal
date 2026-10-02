import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import 'app_labeled_field.dart';

Future<bool> showAppDestructiveConfirmation({
  required BuildContext context,
  required String title,
  required String description,
  required String confirmationPhrase,
  required String actionLabel,
  List<String> affectedItems = const [],
}) async {
  FocusScope.of(context).unfocus();
  return await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (context) => _DestructiveConfirmationDialog(
          title: title,
          description: description,
          confirmationPhrase: confirmationPhrase,
          actionLabel: actionLabel,
          affectedItems: affectedItems,
        ),
      ) ??
      false;
}

class _DestructiveConfirmationDialog extends StatefulWidget {
  const _DestructiveConfirmationDialog({
    required this.title,
    required this.description,
    required this.confirmationPhrase,
    required this.actionLabel,
    required this.affectedItems,
  });

  final String title;
  final String description;
  final String confirmationPhrase;
  final String actionLabel;
  final List<String> affectedItems;

  @override
  State<_DestructiveConfirmationDialog> createState() =>
      _DestructiveConfirmationDialogState();
}

class _DestructiveConfirmationDialogState
    extends State<_DestructiveConfirmationDialog> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _showPhraseStep = false;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _continue() {
    setState(() => _showPhraseStep = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final matches = _controller.text == widget.confirmationPhrase;
    return Dialog(
      key: const Key('destructive-confirmation-dialog'),
      insetPadding: const EdgeInsets.all(AppSpacing.md),
      backgroundColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Material(
          color: AppColors.warmSurface,
          borderRadius: AppRadius.large,
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              left: AppSpacing.lg,
              top: AppSpacing.lg,
              right: AppSpacing.lg,
              bottom: AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.danger.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.delete_forever_outlined,
                    color: AppColors.danger,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  widget.title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  widget.description,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.inkMuted,
                    height: 1.5,
                  ),
                ),
                if (widget.affectedItems.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: const BoxDecoration(
                      color: AppColors.cream,
                      borderRadius: AppRadius.medium,
                    ),
                    child: Text(
                      widget.affectedItems.join('、'),
                      key: const Key('destructive-affected-items'),
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 160),
                  child: _showPhraseStep
                      ? Column(
                          key: const Key('destructive-confirm-step-two'),
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '请完整输入：${widget.confirmationPhrase}',
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(color: AppColors.danger),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            AppLabeledField(
                              label: '确认短句',
                              child: TextField(
                                key: const Key('destructive-confirm-field'),
                                controller: _controller,
                                focusNode: _focusNode,
                                autocorrect: false,
                                enableSuggestions: false,
                                textInputAction: TextInputAction.done,
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                          ],
                        )
                      : Container(
                          key: const Key('destructive-confirm-step-one'),
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: AppColors.danger.withValues(alpha: 0.07),
                            borderRadius: AppRadius.medium,
                          ),
                          child: const Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.warning_amber_rounded,
                                size: 20,
                                color: AppColors.danger,
                              ),
                              SizedBox(width: AppSpacing.xs),
                              Expanded(child: Text('请先核对删除范围。下一步需要手动输入确认短句。')),
                            ],
                          ),
                        ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    TextButton(
                      key: const Key('destructive-confirm-cancel'),
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text('取消'),
                    ),
                    const Spacer(),
                    if (!_showPhraseStep)
                      FilledButton(
                        key: const Key('destructive-confirm-continue'),
                        onPressed: _continue,
                        child: const Text('继续'),
                      )
                    else
                      FilledButton(
                        key: const Key('destructive-confirm-submit'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.danger,
                        ),
                        onPressed: matches
                            ? () {
                                FocusScope.of(context).unfocus();
                                Navigator.of(context).pop(true);
                              }
                            : null,
                        child: Text(widget.actionLabel),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
