import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/persistence/bootstrap/app_bootstrap_state.dart';
import '../../core/persistence/persistence_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/responsive_page.dart';

class DatabaseRecoveryPage extends ConsumerStatefulWidget {
  const DatabaseRecoveryPage({required this.state, super.key});

  final AppBootstrapState state;

  @override
  ConsumerState<DatabaseRecoveryPage> createState() =>
      _DatabaseRecoveryPageState();
}

class _DatabaseRecoveryPageState extends ConsumerState<DatabaseRecoveryPage> {
  bool _isWorking = false;

  Future<void> _retry() async {
    if (_isWorking) {
      return;
    }
    setState(() => _isWorking = true);
    await ref.read(appBootstrapProvider.notifier).retry();
    if (mounted) {
      setState(() => _isWorking = false);
    }
  }

  Future<void> _confirmRebuild() async {
    if (_isWorking) {
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('重建本地数据库？'),
        content: Text(
          kIsWeb
              ? 'Web 环境无法像文件系统平台一样复制诊断数据库。确认后会删除当前站点的本地数据库并建立空数据库。'
              : '确认后会先在本机保留带时间戳的诊断副本，再删除损坏数据库并建立空数据库。副本不会自动上传。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('确认重建'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    setState(() => _isWorking = true);
    await ref
        .read(appBootstrapProvider.notifier)
        .preserveDiagnosticAndRebuild();
    if (mounted) {
      setState(() => _isWorking = false);
    }
  }

  Future<void> _exitRecovery() async {
    if (kIsWeb) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('数据保持不变'),
          content: const Text('你可以关闭当前页面，稍后再重试。当前数据库不会被自动删除或上传。'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('知道了'),
            ),
          ],
        ),
      );
      return;
    }
    await SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('database-recovery-page'),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.storage_outlined,
                    size: 44,
                    color: AppColors.orange,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    '本地档案需要处理',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    widget.state.message ?? '本地数据库暂时无法读取。数据不会被自动删除，请先重试。',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
                  ),
                  if (widget.state.diagnosticBackupPath != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    const Text('已在本机保留诊断副本，不会自动上传。'),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  AppButton(
                    label: _isWorking ? '正在重试…' : '重试',
                    expand: true,
                    onPressed: _isWorking ? null : _retry,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppButton(
                    label: '保留诊断副本并重建',
                    style: AppButtonStyle.outlined,
                    expand: true,
                    onPressed: _isWorking ? null : _confirmRebuild,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Center(
                    child: TextButton(
                      onPressed: _isWorking ? null : _exitRecovery,
                      child: const Text('暂不处理并退出'),
                    ),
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
