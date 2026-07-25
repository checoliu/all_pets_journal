import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_tag.dart';
import '../../core/widgets/pet_avatar.dart';
import '../../core/widgets/responsive_page.dart';
import '../../data/mock/mock_providers.dart';
import '../../models/pet.dart';

class AddRecordPage extends ConsumerStatefulWidget {
  const AddRecordPage({this.initialType, super.key});

  final String? initialType;

  @override
  ConsumerState<AddRecordPage> createState() => _AddRecordPageState();
}

class _AddRecordPageState extends ConsumerState<AddRecordPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  late String _selectedType;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialType ?? '日常';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('已为 ${ref.read(currentPetProvider).name} 模拟保存记录'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pet = ref.watch(currentPetProvider);
    final quickActions = ref.watch(currentQuickActionsProvider);
    final typeOptions = <String>{
      _selectedType,
      ...quickActions,
      '日常',
      '健康',
      '疫苗',
      '驱虫',
      '用药',
      '照片',
      '自定义',
    }.toList();

    return Scaffold(
      key: const Key('add-record-page'),
      appBar: AppBar(
        title: const Text('添加记录'),
        actions: [
          TextButton(
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/home'),
            child: const Text('取消'),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: ResponsivePage(
        maxWidth: 720,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppCard(
                color: Color(pet.avatarColorValue).withValues(alpha: 0.3),
                child: Row(
                  children: [
                    PetAvatar(pet: pet, size: 54),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '记录对象：${pet.name}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            pet.subtitle,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: AppColors.inkMuted),
                          ),
                        ],
                      ),
                    ),
                    AppTag(label: pet.species.label),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              DropdownButtonFormField<String>(
                initialValue: _selectedType,
                decoration: const InputDecoration(labelText: '记录类型'),
                items: [
                  for (final type in typeOptions)
                    DropdownMenuItem(value: type, child: Text(type)),
                ],
                onChanged: (value) =>
                    setState(() => _selectedType = value ?? _selectedType),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                key: const Key('record-title-field'),
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: '标题 *',
                  hintText: '简短写下发生了什么',
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? '请填写记录标题' : null,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _contentController,
                minLines: 4,
                maxLines: 8,
                decoration: const InputDecoration(
                  labelText: '详细内容',
                  hintText: '可以记录数量、状态、环境和你的观察',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppCard(
                child: Row(
                  children: [
                    const Icon(Icons.schedule_rounded, color: AppColors.blue),
                    const SizedBox(width: AppSpacing.sm),
                    const Expanded(child: Text('发生时间')),
                    Text(
                      '今天 ${TimeOfDay.now().format(context)}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppCard(
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('原型阶段暂不读取本地相册'),
                    behavior: SnackBarBehavior.floating,
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.add_photo_alternate_outlined),
                    SizedBox(width: AppSpacing.sm),
                    Expanded(child: Text('添加图片占位')),
                    Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                key: const Key('save-record-button'),
                label: '模拟保存记录',
                icon: Icons.check_rounded,
                expand: true,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
