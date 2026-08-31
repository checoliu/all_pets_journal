import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_choice.dart';
import '../../core/widgets/app_destructive_confirmation.dart';
import '../../core/widgets/app_tag.dart';
import '../../models/weight_unit.dart';
import 'providers/weight_unit_providers.dart';

class SettingsSection extends ConsumerStatefulWidget {
  const SettingsSection({required this.onHelpAndFeedback, super.key});

  final VoidCallback onHelpAndFeedback;

  @override
  ConsumerState<SettingsSection> createState() => _SettingsSectionState();
}

class _SettingsSectionState extends ConsumerState<SettingsSection> {
  bool _isClearing = false;

  Future<void> _writePreference(Future<void> Function() operation) async {
    try {
      await operation();
    } on Object {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('偏好没有保存成功，请稍后重试。')));
    }
  }

  Future<void> _confirmClearLocalData() async {
    if (_isClearing) {
      return;
    }
    final confirmed = await showAppDestructiveConfirmation(
      context: context,
      title: '清除本地数据？',
      description:
          '将清除当前设备上的宠物档案、照片副本、记录、提醒、照护任务与完成历史、当前宠物选择、用户偏好和本地演示导入状态。App 内置静态内容不属于用户数据，不会被删除。',
      confirmationPhrase: '本人确定清除本地数据',
      actionLabel: '清除本地数据',
    );
    if (confirmed != true || !mounted) {
      return;
    }
    setState(() => _isClearing = true);
    try {
      final result = await ref
          .read(appBootstrapProvider.notifier)
          .clearLocalData();
      if (!mounted) return;
      if (!result.mediaCleared) {
        setState(() => _isClearing = false);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text('档案已清除，但部分本地照片副本未能删除。请重启后再试。')),
          );
      }
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() => _isClearing = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('本地数据没有清除成功，原数据保持不变。')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final weightUnitPreference = ref.watch(weightUnitPreferenceProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('偏好设置', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _SettingsRow(
                leading: const Icon(
                  Icons.notifications_none_rounded,
                  key: Key('settings-reminder-icon'),
                ),
                trailing: const AppTag(label: '暂未开放'),
                child: const _SettingsTextContent(
                  title: 'App 内提醒',
                  titleKey: Key('settings-reminder-title'),
                  subtitle: '系统通知尚未开放，当前仅展示提醒列表',
                ),
              ),
              const Divider(),
              _SettingsRow(
                leading: const Icon(
                  Icons.monitor_weight_outlined,
                  key: Key('settings-weight-unit-icon'),
                  color: AppColors.inkMuted,
                ),
                child: AppSegmentedChoice<WeightUnitPreference>(
                  key: const Key('weight-unit-choice'),
                  keyPrefix: 'weight-unit',
                  label: '默认重量单位',
                  labelKey: const Key('settings-weight-unit-title'),
                  value: weightUnitPreference,
                  options: const [
                    AppChoiceOption(
                      id: 'auto',
                      value: WeightUnitPreference.byPet,
                      label: '按宠物自动',
                    ),
                    AppChoiceOption(
                      id: 'kg',
                      value: WeightUnitPreference.kg,
                      label: 'kg',
                    ),
                    AppChoiceOption(
                      id: 'g',
                      value: WeightUnitPreference.g,
                      label: 'g',
                    ),
                  ],
                  helperText: '猫狗通常使用 kg，鸟类和鼠类通常使用 g；记录时仍可单独修改。',
                  helperTextKey: const Key('settings-weight-unit-helper'),
                  splitFirstOptionBelowWidth: 230,
                  narrowFirstOptionLabel: '按宠物自动（推荐）',
                  onChanged: (value) => _writePreference(
                    () => ref
                        .read(userPreferenceControllerProvider.notifier)
                        .selectWeightUnit(value),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('关于与隐私', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ListTile(
                key: const Key('open-help-feedback'),
                leading: const Icon(Icons.help_outline_rounded),
                title: const Text('帮助与反馈'),
                subtitle: const Text('常见问题与反馈入口'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: widget.onHelpAndFeedback,
              ),
              const Divider(),
              const ListTile(
                key: Key('privacy-info-row'),
                leading: Icon(Icons.privacy_tip_outlined),
                title: Text('隐私政策与用户协议'),
                subtitle: Text('正式条款将在发布前提供'),
              ),
              const Divider(),
              const ListTile(
                key: Key('about-info-row'),
                leading: Icon(Icons.info_outline_rounded),
                title: Text('关于万宠日记'),
                subtitle: Text('本地使用模式 · 当前版本信息'),
              ),
              const Divider(),
              const ListTile(
                leading: Icon(
                  Icons.health_and_safety_outlined,
                  color: AppColors.blueText,
                ),
                title: Text('小万与内容边界'),
                subtitle: Text('小万尚未开放；未来的 AI 生成内容也不替代专业诊疗'),
              ),
              const Divider(),
              ListTile(
                key: const Key('clear-local-data-button'),
                leading: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.danger,
                ),
                title: const Text(
                  '清除本地数据',
                  style: TextStyle(color: AppColors.danger),
                ),
                subtitle: const Text('删除宠物档案、照片副本、当前选择和本地偏好'),
                enabled: !_isClearing,
                onTap: _isClearing ? null : _confirmClearLocalData,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.leading,
    required this.child,
    this.trailing,
  });

  final Widget leading;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 24,
            height: 24,
            child: IconTheme.merge(
              data: const IconThemeData(size: 24),
              child: leading,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: child),
          if (trailing != null) ...[
            const SizedBox(width: AppSpacing.sm),
            trailing!,
          ],
        ],
      ),
    );
    return content;
  }
}

class _SettingsTextContent extends StatelessWidget {
  const _SettingsTextContent({
    required this.title,
    required this.titleKey,
    required this.subtitle,
  });

  final String title;
  final Key titleKey;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          key: titleKey,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          subtitle,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
        ),
      ],
    );
  }
}
