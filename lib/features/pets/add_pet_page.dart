import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_tag.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/pet_avatar.dart';
import '../../core/widgets/responsive_page.dart';
import '../../models/pet.dart';
import '../../models/pet_breed_option.dart';

class AddPetPage extends StatefulWidget {
  const AddPetPage({this.speciesCode, super.key});

  final String? speciesCode;

  @override
  State<AddPetPage> createState() => _AddPetPageState();
}

class _AddPetPageState extends State<AddPetPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _breedController = TextEditingController();
  PetGender _gender = PetGender.unknown;
  PetManagementUnit _unit = PetManagementUnit.individual;
  bool _breedIsCustom = false;

  PetSpecies get _species => PetSpecies.values.firstWhere(
    (value) => value.code == widget.speciesCode,
    orElse: () => PetSpecies.other,
  );

  @override
  void initState() {
    super.initState();
    if (_species == PetSpecies.aquatic) {
      _unit = PetManagementUnit.aquarium;
    } else if (_species == PetSpecies.bird ||
        _species == PetSpecies.reptile ||
        _species == PetSpecies.smallPet) {
      _unit = PetManagementUnit.enclosure;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _breedController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${_nameController.text.trim()}的资料已模拟保存'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _selectBreed() async {
    final currentName = _breedController.text.trim();
    final selection = await context.push<PetBreedSelection>(
      '/pets/breeds?species=${_species.code}',
      extra: currentName.isEmpty
          ? null
          : PetBreedSelection(name: currentName, isCustom: _breedIsCustom),
    );
    if (!mounted || selection == null) {
      return;
    }
    _breedController.text = selection.name;
    setState(() => _breedIsCustom = selection.isCustom);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('add-pet-page'),
      appBar: AppBar(
        title: const Text('宠物资料'),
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
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: '认识一下新伙伴',
                subtitle: '当前类型：${_species.label}，带 * 的项目为演示必填项。',
                trailing: CircleAvatar(
                  radius: 30,
                  backgroundColor: AppColors.orangeSoft,
                  child: Icon(PetAvatar.iconFor(_species)),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('基础资料', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      key: const Key('pet-name-field'),
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: '名字 *',
                        hintText: '怎么称呼它？',
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? '请填写宠物名字'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      key: const Key('pet-breed-field'),
                      controller: _breedController,
                      readOnly: true,
                      showCursor: false,
                      onTap: _selectBreed,
                      decoration: InputDecoration(
                        labelText: '${_species.breedFieldLabel} *',
                        hintText: '点击选择，也可以填写自定义内容',
                        suffixIcon: const Icon(Icons.chevron_right_rounded),
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? '请选择或填写${_species.breedFieldLabel}'
                          : null,
                    ),
                    if (_breedIsCustom) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        key: const Key('custom-breed-legal-notice'),
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            size: 18,
                            color: AppColors.inkMuted,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              '请确认动物来源合法，并遵守所在地野生动物、养犬、检疫和外来物种管理规定。',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: AppColors.inkMuted),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    DropdownButtonFormField<PetGender>(
                      initialValue: _gender,
                      decoration: const InputDecoration(labelText: '性别'),
                      items: [
                        for (final value in PetGender.values)
                          DropdownMenuItem(
                            value: value,
                            child: Text(value.label),
                          ),
                      ],
                      onChanged: (value) =>
                          setState(() => _gender = value ?? _gender),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      decoration: InputDecoration(
                        labelText: _species == PetSpecies.aquatic
                            ? '管理信息'
                            : '当前体重',
                        hintText: _species == PetSpecies.aquatic
                            ? '例如：60 L，25℃'
                            : '例如：4.8 kg',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (_species == PetSpecies.aquatic)
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '水族管理单元',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      SegmentedButton<PetManagementUnit>(
                        segments: const [
                          ButtonSegment(
                            value: PetManagementUnit.individual,
                            label: Text('个体'),
                          ),
                          ButtonSegment(
                            value: PetManagementUnit.aquarium,
                            label: Text('鱼缸'),
                          ),
                        ],
                        selected: {_unit},
                        onSelectionChanged: (value) =>
                            setState(() => _unit = value.first),
                      ),
                    ],
                  ),
                ),
              if (_species == PetSpecies.aquatic)
                const SizedBox(height: AppSpacing.md),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${_species.label}专属资料',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        const AppTag(label: '可稍后补充'),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    for (final label in _extraFields(_species)) ...[
                      TextFormField(
                        decoration: InputDecoration(labelText: label),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    const TextField(
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: '备注',
                        hintText: '记录性格、习惯或需要特别关注的事情',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                key: const Key('save-pet-button'),
                label: '模拟保存资料',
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

  List<String> _extraFields(PetSpecies species) => switch (species) {
    PetSpecies.cat => ['生活环境', '毛发长度', '饮食方式', '猫砂类型'],
    PetSpecies.dog => ['体型', '活动水平', '被毛类型', '生活环境'],
    PetSpecies.bird => ['飞行状态', '居住方式', '饮食类型'],
    PetSpecies.aquatic => ['水体类型', '缸体体积', '目标温度', '过滤方式'],
    PetSpecies.reptile => ['饲养箱类型', '目标温度', '目标湿度'],
    PetSpecies.smallPet => ['居住方式', '垫材类型', '饮食类型'],
    PetSpecies.other => ['生活环境'],
  };
}
