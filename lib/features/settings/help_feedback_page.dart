import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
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

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  void _cancel() {
    context.canPop() ? context.pop() : context.go('/profile');
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('反馈已在本地模拟提交，感谢你的建议'),
        behavior: SnackBarBehavior.floating,
      ),
    );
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
              subtitle: '先看看常见问题，也可以留下一条本地模拟反馈。',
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
                    description: '在首页宠物卡片点击“切换”，选择伙伴后，记录、提醒和攻略会同步更新。',
                  ),
                  Divider(),
                  _HelpItem(
                    icon: Icons.menu_book_rounded,
                    title: '为什么每只宠物看到的攻略不同？',
                    description: '攻略按当前宠物的大类严格过滤，避免把其他物种的建议混入当前列表。',
                  ),
                  Divider(),
                  _HelpItem(
                    icon: Icons.notifications_none_rounded,
                    title: '原型会发送系统通知吗？',
                    description: '不会。当前版本只展示本地模拟提醒，不申请通知权限，也不会连接后端。',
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
                      onChanged: (value) =>
                          setState(() => _feedbackType = value),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      key: const Key('feedback-content-field'),
                      controller: _feedbackController,
                      minLines: 4,
                      maxLines: 7,
                      decoration: const InputDecoration(
                        labelText: '反馈内容 *',
                        hintText: '请描述遇到的问题或你的建议',
                        alignLabelWithHint: true,
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? '请填写反馈内容'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.lock_outline_rounded,
                          size: 20,
                          color: AppColors.green,
                        ),
                        SizedBox(width: AppSpacing.sm),
                        Expanded(child: Text('仅用于交互演示，不会联网，也不会发送账号、设备或联系方式。')),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppButton(
                      key: const Key('submit-feedback-button'),
                      label: '模拟提交反馈',
                      icon: Icons.send_outlined,
                      expand: true,
                      onPressed: _submit,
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
            child: Icon(icon, size: 20, color: AppColors.green),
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
