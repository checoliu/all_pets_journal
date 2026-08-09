import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/persistence/persistence_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/responsive_page.dart';

class FirstLaunchPage extends ConsumerStatefulWidget {
  const FirstLaunchPage({super.key});

  @override
  ConsumerState<FirstLaunchPage> createState() => _FirstLaunchPageState();
}

class _FirstLaunchPageState extends ConsumerState<FirstLaunchPage> {
  bool _isImporting = false;
  String? _error;

  Future<void> _confirmImportExamples() async {
    if (_isImporting) {
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('加载示例档案？'),
        content: const Text('将一次性导入六个多物种演示档案，内容仅用于体验页面和切换流程，可稍后在设置中清除。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('确认加载'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    setState(() {
      _isImporting = true;
      _error = null;
    });
    try {
      await ref.read(appBootstrapProvider.notifier).importExampleData();
      if (!mounted) {
        return;
      }
      context.go('/home');
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() {
        _isImporting = false;
        _error = '示例档案没有加载成功，数据库未写入不完整数据，请重试。';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('first-launch-page'),
      backgroundColor: AppColors.warmWhite,
      body: SafeArea(
        child: ResponsivePage(
          maxWidth: 620,
          child: Center(
            child: AppCard(
              showShadow: true,
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircleAvatar(
                    radius: 34,
                    backgroundColor: AppColors.orangeSoft,
                    child: Icon(
                      Icons.pets_rounded,
                      size: 34,
                      color: AppColors.orange,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    '从第一份真实档案开始',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    '本机目前没有宠物档案。你可以添加自己的宠物，也可以主动加载示例档案体验多物种切换。',
                    textAlign: TextAlign.center,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      _error!,
                      key: const Key('example-import-error'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.danger),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  AppButton(
                    key: const Key('add-first-pet-button'),
                    label: '添加第一只宠物',
                    icon: Icons.add_rounded,
                    expand: true,
                    onPressed: _isImporting
                        ? null
                        : () =>
                              context.push('/pets/select?origin=first-launch'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppButton(
                    key: const Key('load-example-pets-button'),
                    label: _isImporting ? '正在加载示例…' : '加载示例档案',
                    style: AppButtonStyle.outlined,
                    expand: true,
                    onPressed: _isImporting ? null : _confirmImportExamples,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  const Text(
                    '宠物档案与偏好保存在当前设备；记录、提醒和今日照护在本阶段仍是演示数据。',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.inkMuted, fontSize: 12),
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
