import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_labeled_field.dart';
import '../../core/widgets/app_choice.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/responsive_page.dart';

class HelpFeedbackPage extends StatefulWidget {
  const HelpFeedbackPage({super.key});

  @override
  State<HelpFeedbackPage> createState() => _HelpFeedbackPageState();
}

class _HelpFeedbackPageState extends State<HelpFeedbackPage> {
  final _formKey = GlobalKey<FormState>();
  final _feedbackController = TextEditingController();
  String _feedbackType = '使用建议';
  bool _isSubmitting = false;

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  void _cancel() {
    context.canPop() ? context.pop() : context.go('/profile');
  }

  void _submit() {
    if (_isSubmitting || !_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _isSubmitting = true);
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('已检查本地反馈内容，未发送'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _resetSubmissionLock() {
    if (_isSubmitting) {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('help-feedback-page'),
      appBar: AppBar(
        title: const Text('帮助与反馈'),
        actions: [
          TextButton(onPressed: _cancel, child: const Text('取消')),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: ResponsivePage(
        maxWidth: 720,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PageHeader(
              title: '需要一点帮助？',
              subtitle: '先看看常见问题，也可以体验本地反馈表单。',
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('常见问题', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            const AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _HelpItem(
                    icon: Icons.pets_rounded,
                    title: '如何切换当前宠物？',
                    description: '在首页宠物卡片点击“切换”，选择伙伴后，记录和提醒会同步更新。',
                  ),
                  Divider(),
                  _HelpItem(
                    icon: Icons.dashboard_customize_outlined,
                    title: '当前有哪些主要页面？',
                    description: '当前主标签是：首页、日历、小万、我的；数据保存在当前设备，不会自动同步到云端。',
                  ),
                  Divider(),
                  _HelpItem(
                    icon: Icons.lightbulb_outline_rounded,
                    title: '小万现在可以生成内容吗？',
                    description: '还不可以。小万还在准备中，当前不会上传宠物资料、记录或媒体，也不会生成演示回复。',
                  ),
                  Divider(),
                  _HelpItem(
                    icon: Icons.notifications_none_rounded,
                    title: '当前版本会发送系统通知吗？',
                    description: '不会。当前版本只在 App 内展示提醒，不申请通知权限，也不会连接后端。',
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('提交反馈', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            Form(
              key: _formKey,
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppSegmentedChoice<String>(
                      key: const Key('feedback-type-choice'),
                      keyPrefix: 'feedback-type',
                      label: '反馈类型',
                      value: _feedbackType,
                      options: const [
                        AppChoiceOption(
                          id: 'suggestion',
                          value: '使用建议',
                          label: '使用建议',
                        ),
                        AppChoiceOption(
                          id: 'page',
                          value: '页面问题',
                          label: '页面问题',
                        ),
                        AppChoiceOption(
                          id: 'content',
                          value: '内容问题',
                          label: '内容问题',
                        ),
                      ],
                      onChanged: (value) => setState(() {
                        _feedbackType = value;
                        _isSubmitting = false;
                      }),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppLabeledField(
                      label: '反馈内容 *',
                      child: TextFormField(
                        key: const Key('feedback-content-field'),
                        controller: _feedbackController,
                        minLines: 4,
                        maxLines: 7,
                        maxLength: 120,
                        onChanged: (_) => _resetSubmissionLock(),
                        buildCounter:
                            (
                              context, {
                              required int currentLength,
                              required bool isFocused,
                              required int? maxLength,
                            }) => Semantics(
                              label: '还可以输入 ${maxLength! - currentLength} 个字',
                              child: ExcludeSemantics(
                                child: Text('$currentLength/$maxLength'),
                              ),
                            ),
                        decoration: const InputDecoration(
                          hintText: '请描述遇到的问题或你的建议',
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? '请填写反馈内容'
                            : null,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.lock_outline_rounded,
                          size: 20,
                          color: AppColors.greenText,
                        ),
                        SizedBox(width: AppSpacing.sm),
                        Expanded(child: Text('当前反馈表单不会联网，也不会发送账号、设备或联系方式。')),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppButton(
                      key: const Key('submit-feedback-button'),
                      label: _isSubmitting ? '已检查本地内容' : '检查本地反馈内容',
                      icon: Icons.fact_check_outlined,
                      expand: true,
                      onPressed: _isSubmitting ? null : _submit,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HelpItem extends StatelessWidget {
  const _HelpItem({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.greenSoft,
            child: Icon(icon, size: 20, color: AppColors.greenText),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  description,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
