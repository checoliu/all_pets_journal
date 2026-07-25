import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  String _mode = 'login';
  bool _agreed = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('auth-page'),
      appBar: AppBar(
        leading: IconButton(
          tooltip: '返回',
          onPressed: () => context.go('/splash'),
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
                    _mode == 'login' ? '欢迎回来' : '创建演示账号',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '本阶段使用本地模拟数据，不会上传账号或宠物资料。',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'login', label: Text('登录')),
                      ButtonSegment(value: 'register', label: Text('注册')),
                    ],
                    selected: {_mode},
                    onSelectionChanged: (value) =>
                        setState(() => _mode = value.first),
                    showSelectedIcon: false,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppCard(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      children: [
                        const TextField(
                          decoration: InputDecoration(
                            labelText: '邮箱',
                            hintText: 'demo@allpets.local',
                            prefixIcon: Icon(Icons.mail_outline_rounded),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        const TextField(
                          obscureText: true,
                          decoration: InputDecoration(
                            labelText: '密码',
                            hintText: '演示模式可直接进入',
                            prefixIcon: Icon(Icons.lock_outline_rounded),
                          ),
                        ),
                        if (_mode == 'register') ...[
                          const SizedBox(height: AppSpacing.md),
                          const TextField(
                            decoration: InputDecoration(
                              labelText: '昵称',
                              prefixIcon: Icon(Icons.person_outline_rounded),
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.sm),
                        CheckboxListTile(
                          value: _agreed,
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: const Text('我已阅读并同意用户协议与隐私政策'),
                          onChanged: (value) =>
                              setState(() => _agreed = value ?? false),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        AppButton(
                          key: const Key('demo-login-button'),
                          label: _mode == 'login' ? '进入演示 App' : '注册并进入',
                          icon: Icons.arrow_forward_rounded,
                          expand: true,
                          onPressed: _agreed ? () => context.go('/home') : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Center(
                    child: Text(
                      '无需真实账号 · 数据仅保存在本次演示中',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AppColors.inkMuted,
                      ),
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
