import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_card.dart';

class SettingsSection extends StatefulWidget {
  const SettingsSection({required this.onHelpAndFeedback, super.key});

  final VoidCallback onHelpAndFeedback;

  @override
  State<SettingsSection> createState() => _SettingsSectionState();
}

class _SettingsSectionState extends State<SettingsSection> {
  bool _inAppReminders = true;
  bool _gentleMotion = true;
  String _weightUnit = '自动';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('偏好设置', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              SwitchListTile(
                value: _inAppReminders,
                title: const Text('App 内提醒'),
                subtitle: const Text('原型阶段不发送系统通知'),
                secondary: const Icon(Icons.notifications_none_rounded),
                onChanged: (value) => setState(() => _inAppReminders = value),
              ),
              const Divider(),
              SwitchListTile(
                value: _gentleMotion,
                title: const Text('轻柔动效'),
                subtitle: const Text('保持转场克制、清晰'),
                secondary: const Icon(Icons.animation_rounded),
                onChanged: (value) => setState(() => _gentleMotion = value),
              ),
              const Divider(),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.monitor_weight_outlined),
                    const SizedBox(width: AppSpacing.md),
                    const Expanded(child: Text('默认重量单位')),
                    DropdownButton<String>(
                      value: _weightUnit,
                      underline: const SizedBox.shrink(),
                      items: const [
                        DropdownMenuItem(value: '自动', child: Text('自动')),
                        DropdownMenuItem(value: 'kg', child: Text('kg')),
                        DropdownMenuItem(value: 'g', child: Text('g')),
                      ],
                      onChanged: (value) =>
                          setState(() => _weightUnit = value ?? _weightUnit),
                    ),
                  ],
                ),
              ),
              const Divider(),
              const ListTile(
                leading: Icon(Icons.public_rounded),
                title: Text('时区'),
                subtitle: Text('Asia/Shanghai'),
                trailing: Icon(Icons.chevron_right_rounded),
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
