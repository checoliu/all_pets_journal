import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';

class LocalModePage extends StatelessWidget {
  const LocalModePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('local-mode-page'),
      appBar: AppBar(
        title: const Text('本地使用模式'),
        leading: IconButton(
          tooltip: '返回',
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/profile'),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '无需账号即可使用',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '当前版本尚未接入账号系统，不会要求你输入邮箱或密码。',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _LocalModePoint(
                          icon: Icons.phone_iphone_rounded,
                          title: '宠物档案与偏好',
                          description: '保存在当前设备的本地数据库中。',
                        ),
                        SizedBox(height: AppSpacing.md),
                        _LocalModePoint(
                          icon: Icons.cloud_off_outlined,
                          title: '没有云端账号',
                          description: '当前不提供登录、云同步或多设备恢复。',
                        ),
                        SizedBox(height: AppSpacing.md),
                        _LocalModePoint(
                          icon: Icons.info_outline_rounded,
                          title: '照护数据留在本机',
                          description: '记录、提醒与照护数据保存在当前设备，不会自动同步。',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppButton(
                    key: const Key('continue-local-mode-button'),
                    label: '继续使用',
                    icon: Icons.arrow_forward_rounded,
                    expand: true,
                    onPressed: () => context.go('/home'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LocalModePoint extends StatelessWidget {
  const _LocalModePoint({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.orange),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xxs),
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
    );
  }
}
