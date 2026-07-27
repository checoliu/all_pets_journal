import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_choice.dart';
import '../../models/weight_unit.dart';
import 'providers/weight_unit_providers.dart';

class SettingsSection extends ConsumerStatefulWidget {
  const SettingsSection({required this.onHelpAndFeedback, super.key});

  final VoidCallback onHelpAndFeedback;

  @override
  ConsumerState<SettingsSection> createState() => _SettingsSectionState();
}

class _SettingsSectionState extends ConsumerState<SettingsSection> {
  bool _inAppReminders = true;
  bool _gentleMotion = true;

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
                onTap: () => setState(() => _inAppReminders = !_inAppReminders),
                trailing: Switch(
                  value: _inAppReminders,
                  onChanged: (value) => setState(() => _inAppReminders = value),
                ),
                child: const _SettingsTextContent(
                  title: 'App 内提醒',
                  titleKey: Key('settings-reminder-title'),
                  subtitle: '原型阶段不发送系统通知',
                ),
              ),
              const Divider(),
              _SettingsRow(
                leading: const Icon(
                  Icons.animation_rounded,
                  key: Key('settings-motion-icon'),
                ),
                onTap: () => setState(() => _gentleMotion = !_gentleMotion),
                trailing: Switch(
                  value: _gentleMotion,
                  onChanged: (value) => setState(() => _gentleMotion = value),
                ),
                child: const _SettingsTextContent(
                  title: '轻柔动效',
                  titleKey: Key('settings-motion-title'),
                  subtitle: '保持转场克制、清晰',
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
                  helperText: '猫狗通常使用 kg，鸟类和小宠通常使用 g；记录时仍可单独修改。',
                  helperTextKey: const Key('settings-weight-unit-helper'),
                  splitFirstOptionBelowWidth: 230,
                  narrowFirstOptionLabel: '按宠物自动（推荐）',
                  onChanged: ref
                      .read(weightUnitPreferenceProvider.notifier)
                      .select,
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
                subtitle: const Text('常见问题与本地模拟反馈'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: widget.onHelpAndFeedback,
              ),
              const Divider(),
              const ListTile(
                leading: Icon(Icons.privacy_tip_outlined),
                title: Text('隐私政策与用户协议'),
                trailing: Icon(Icons.chevron_right_rounded),
              ),
              const Divider(),
              const ListTile(
                leading: Icon(Icons.info_outline_rounded),
                title: Text('关于万宠日记'),
                subtitle: Text('Web 原型 · 本地模拟数据'),
                trailing: Icon(Icons.chevron_right_rounded),
              ),
              const Divider(),
              const ListTile(
                leading: Icon(
                  Icons.health_and_safety_outlined,
                  color: AppColors.blue,
                ),
                title: Text('内容免责声明'),
                subtitle: Text('饲养攻略不替代专业诊疗'),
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
    this.onTap,
  });

  final Widget leading;
  final Widget child;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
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
      ),
    );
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
