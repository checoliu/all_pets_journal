import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_labeled_field.dart';
import '../../core/widgets/app_choice.dart';
import '../../core/widgets/app_tag.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/pet_species_icon.dart';
import '../../core/widgets/responsive_page.dart';
import '../../data/mock/mock_data.dart';
import '../../data/mock/mock_providers.dart';
import '../../models/pet.dart';
import '../../models/pet_breed_option.dart';
import 'pet_detail_choices.dart';
import 'media/pending_pet_photo.dart';
import 'media/pet_photo_picker.dart';
import 'profile_draft/pet_photo_setup_card.dart';
import 'services/pet_weight_parser.dart';

class AddPetPage extends ConsumerStatefulWidget {
  const AddPetPage({this.speciesCode, this.origin, super.key});

  final String? speciesCode;
  final String? origin;

  @override
  ConsumerState<AddPetPage> createState() => _AddPetPageState();
}

class _AddPetPageState extends ConsumerState<AddPetPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _breedController = TextEditingController();
  final _metricController = TextEditingController();
  final _notesController = TextEditingController();
  final Map<String, String> _detailValues = {};
  PetGender _gender = PetGender.unknown;
  PetManagementUnit _unit = PetManagementUnit.individual;
  DateTime? _arrivalDate;
  bool _breedIsCustom = false;
  bool _isSubmitting = false;
  bool _isPickingPhoto = false;
  String? _submitError;
  String? _photoError;
  PendingPetPhoto? _selectedPhoto;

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
        _species == PetSpecies.turtle ||
        _species == PetSpecies.rodent) {
      _unit = PetManagementUnit.enclosure;
    }
    for (final field in _extraFields(_species)) {
      _detailValues[field] = petDetailChoiceOptions[field]?.first ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _breedController.dispose();
    _metricController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSubmitting || !(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });
    FocusScope.of(context).unfocus();
    final petId = ref.read(idGeneratorProvider).next('pet');
    final metric = _metricController.text.trim();
    final weight = parsePetWeightMetric(metric, _species);
    final pet = Pet(
      id: petId,
      userId: mockUser.id,
      name: _nameController.text.trim(),
      species: _species,
      managementUnit: _unit,
      breed: _breedController.text.trim(),
      breedDisplayName: _breedIsCustom ? null : _breedController.text.trim(),
      customBreedName: _breedIsCustom ? _breedController.text.trim() : null,
      gender: _gender,
      arrivalDate: _arrivalDate,
      currentMetric: metric.isEmpty
          ? (_species == PetSpecies.aquatic ? '待补充管理信息' : '待记录体重')
          : metric,
      weightValue: weight?.$1,
      weightUnit: weight?.$2,
      avatarColorValue: _avatarColorFor(_species),
      notes: _notesController.text.trim(),
      speciesDetails: {
        for (final entry in _detailValues.entries)
          if (entry.value.trim().isNotEmpty) entry.key: entry.value.trim(),
      },
    );
    final operationId = ref.read(idGeneratorProvider).next('pet-create');
    Pet? created;
    try {
      created = await ref
          .read(petMutationProvider.notifier)
          .createPet(
            operationId: operationId,
            pet: pet,
            setAsCurrent:
                widget.origin == 'switcher' || widget.origin == 'first-launch',
            photo: _selectedPhoto,
          );
    } on Object {
      created = null;
    }
    if (!mounted) {
      return;
    }
    if (created == null) {
      setState(() {
        _isSubmitting = false;
        _submitError = '保存失败，请稍后重试';
      });
      return;
    }
    if (context.canPop()) {
      context.pop(created);
    } else {
      context.go(widget.origin == 'manage' ? '/pets/manage' : '/home');
    }
  }

  Future<void> _pickPhoto() async {
    if (_isPickingPhoto || _isSubmitting) return;
    setState(() {
      _isPickingPhoto = true;
      _photoError = null;
    });
    try {
      final selected = await ref
          .read(petPhotoActionServiceProvider)
          .selectPhoto();
      if (!mounted) return;
      setState(() {
        _isPickingPhoto = false;
        if (selected != null) _selectedPhoto = selected;
      });
    } on PetPhotoPickerException catch (error) {
      if (!mounted) return;
      setState(() {
        _isPickingPhoto = false;
        _photoError = error.message;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _isPickingPhoto = false;
        _photoError = '照片没有读取成功，请换一张重试';
      });
    }
  }

  Future<void> _selectBreed() async {
    if (_isSubmitting) {
      return;
    }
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

  Future<void> _selectArrivalDate() async {
    if (_isSubmitting) {
      return;
    }
    final now = ref.read(petEditClockProvider)();
    final selected = await showDatePicker(
      context: context,
      initialDate: _arrivalDate ?? now,
      firstDate: DateTime(1980),
      lastDate: DateTime(now.year, now.month, now.day),
      helpText: '选择到家日期',
      cancelText: '取消',
      confirmText: '确定',
    );
    if (mounted && selected != null) {
      setState(() => _arrivalDate = selected);
    }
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
                subtitle: '当前类型：${_species.label}，带 * 的项目为必填项。',
                trailing: CircleAvatar(
                  radius: 30,
                  backgroundColor: AppColors.orangeSoft,
                  child: PetSpeciesIcon(
                    species: _species,
                    semanticLabel: '${_species.label}图标',
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              PetPhotoSetupCard(
                photo: _selectedPhoto,
                isPicking: _isPickingPhoto,
                pickerSupported: ref
                    .watch(petPhotoActionServiceProvider)
                    .isSupported,
                errorMessage: _photoError,
                onPick: _pickPhoto,
                onRemove: () => setState(() {
                  _selectedPhoto = null;
                  _photoError = null;
                }),
                onPreview: () async {
                  final selected = await context.push<PendingPetPhoto>(
                    '/pets/profile-draft-preview',
                    extra: _selectedPhoto,
                  );
                  if (!mounted || selected == null) return;
                  setState(() {
                    _selectedPhoto = selected;
                    _photoError = null;
                  });
                },
              ),
              const SizedBox(height: AppSpacing.md),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('基础资料', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: AppSpacing.md),
                    AppLabeledField(
                      label: '名字 *',
                      child: TextFormField(
                        key: const Key('pet-name-field'),
                        controller: _nameController,
                        decoration: const InputDecoration(hintText: '怎么称呼它？'),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? '请填写宠物名字'
                            : null,
                        enabled: !_isSubmitting,
                        maxLength: 30,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppLabeledField(
                      label: '${_species.breedFieldLabel} *',
                      child: TextFormField(
                        key: const Key('pet-breed-field'),
                        controller: _breedController,
                        readOnly: true,
                        showCursor: false,
                        onTap: _selectBreed,
                        enabled: !_isSubmitting,
                        decoration: InputDecoration(
                          hintText: '点击选择，也可以填写自定义内容',
                          suffixIcon: const Icon(Icons.chevron_right_rounded),
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? '请选择或填写${_species.breedFieldLabel}'
                            : null,
                      ),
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
                    AppSegmentedChoice<PetGender>(
                      key: const Key('pet-gender-choice'),
                      keyPrefix: 'pet-gender',
                      label: '性别',
                      value: _gender,
                      enabled: !_isSubmitting,
                      options: [
                        for (final value in PetGender.values)
                          AppChoiceOption(
                            id: value.name,
                            value: value,
                            label: value.label,
                          ),
                      ],
                      onChanged: (value) => setState(() => _gender = value),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _OptionalDateField(
                      key: const Key('pet-arrival-date-field'),
                      label: '到家日期（选填）',
                      value: _arrivalDate == null
                          ? '未填写'
                          : _dateLabel(_arrivalDate!),
                      onTap: _isSubmitting ? null : _selectArrivalDate,
                      onClear: _arrivalDate == null || _isSubmitting
                          ? null
                          : () => setState(() => _arrivalDate = null),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppLabeledField(
                      label: _species == PetSpecies.aquatic ? '管理信息' : '当前体重',
                      child: TextFormField(
                        key: const Key('pet-metric-field'),
                        controller: _metricController,
                        enabled: !_isSubmitting,
                        decoration: InputDecoration(
                          hintText: _species == PetSpecies.aquatic
                              ? '例如：60 L，25℃'
                              : '例如：4.8 kg',
                        ),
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
                      AppSegmentedChoice<PetManagementUnit>(
                        key: const Key('pet-aquatic-unit-choice'),
                        keyPrefix: 'pet-aquatic-unit',
                        label: '管理方式',
                        value: _unit,
                        enabled: !_isSubmitting,
                        options: const [
                          AppChoiceOption(
                            id: 'individual',
                            value: PetManagementUnit.individual,
                            label: '个体',
                          ),
                          AppChoiceOption(
                            id: 'aquarium',
                            value: PetManagementUnit.aquarium,
                            label: '鱼缸',
                          ),
                        ],
                        onChanged: (value) => setState(() => _unit = value),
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
                      if (petDetailChoiceOptions[label] case final options?)
                        AppChoiceField<String>(
                          key: Key('pet-detail-choice-$label'),
                          label: label,
                          value: _detailValues[label]!.isEmpty
                              ? options.first
                              : _detailValues[label]!,
                          enabled: !_isSubmitting,
                          options: [
                            for (final option in options)
                              AppChoiceOption(
                                id: Uri.encodeComponent(option),
                                value: option,
                                label: option,
                              ),
                          ],
                          onChanged: (value) =>
                              setState(() => _detailValues[label] = value),
                        )
                      else
                        AppLabeledField(
                          label: label,
                          child: TextFormField(
                            key: Key('pet-detail-field-$label'),
                            enabled: !_isSubmitting,
                            onChanged: (value) => _detailValues[label] = value,
                          ),
                        ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    AppLabeledField(
                      label: '备注（选填）',
                      child: TextField(
                        key: const Key('pet-notes-field'),
                        controller: _notesController,
                        enabled: !_isSubmitting,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          hintText: '记录性格、习惯或需要特别关注的事情',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (_submitError != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  _submitError!,
                  key: const Key('add-pet-submit-error'),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                key: const Key('save-pet-button'),
                label: _isSubmitting ? '保存中…' : '保存宠物资料',
                icon: Icons.check_rounded,
                expand: true,
                onPressed: _isSubmitting ? null : _save,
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
    PetSpecies.turtle => ['居住环境', '目标温度', '水体或垫材'],
    PetSpecies.rodent => ['居住方式', '垫材类型', '饮食类型'],
    PetSpecies.other => ['生活环境'],
  };

  int _avatarColorFor(PetSpecies species) => switch (species) {
    PetSpecies.cat => 0xFFF2C98B,
    PetSpecies.dog => 0xFFE9A66F,
    PetSpecies.bird => 0xFFF4D98B,
    PetSpecies.aquatic => 0xFF9CCED8,
    PetSpecies.reptile => 0xFFB8D5A3,
    PetSpecies.turtle => 0xFFA9C9A2,
    PetSpecies.rodent => 0xFFDDBA90,
    PetSpecies.other => 0xFFE6DDD2,
  };
}

class _OptionalDateField extends StatelessWidget {
  const _OptionalDateField({
    required this.label,
    required this.value,
    required this.onTap,
    this.onClear,
    super.key,
  });

  final String label;
  final String value;
  final VoidCallback? onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      semanticLabel: '$label，$value',
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: AppColors.inkMuted),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(value, style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
          ),
          if (onClear != null)
            IconButton(
              tooltip: '清除到家日期',
              onPressed: onClear,
              icon: const Icon(Icons.close_rounded, size: 20),
            ),
          const Icon(Icons.calendar_today_outlined, size: 20),
        ],
      ),
    );
  }
}

String _dateLabel(DateTime value) =>
    '${value.year}年${value.month}月${value.day}日';
