import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/persistence/persistence_providers.dart'
    show petAvatarBytesProvider;
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_labeled_field.dart';
import '../../core/widgets/app_choice.dart';
import '../../core/widgets/app_destructive_confirmation.dart';
import '../../core/widgets/app_feedback.dart';
import '../../core/widgets/responsive_page.dart';
import '../../core/widgets/status_views.dart';
import '../../data/mock/mock_providers.dart';
import '../../data/mock/pet_breed_options.dart';
import '../../models/pet.dart';
import '../../models/pet_breed_option.dart';
import 'pet_detail_choices.dart';
import 'media/pending_pet_photo.dart';
import 'media/pet_photo_picker.dart';
import 'profile_draft/pet_photo_setup_card.dart';
import 'services/pet_weight_parser.dart';

class EditPetPage extends ConsumerWidget {
  const EditPetPage({required this.petId, super.key});

  final String petId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pet = ref.watch(petByIdProvider(petId));
    return pet.when(
      loading: () => const Scaffold(
        key: Key('edit-pet-page'),
        body: AppLoadingView(label: '正在读取宠物档案…'),
      ),
      error: (_, _) => Scaffold(
        key: const Key('edit-pet-page'),
        body: AppErrorState(
          message: '宠物档案没有加载成功，请返回后重试。',
          onRetry: () => ref.invalidate(petByIdProvider(petId)),
        ),
      ),
      data: (value) => value == null
          ? const Scaffold(
              key: Key('edit-pet-page'),
              body: AppEmptyState(title: '未找到宠物档案', message: '该档案可能已经被删除。'),
            )
          : _EditPetForm(originalPet: value),
    );
  }
}

class _EditPetForm extends ConsumerStatefulWidget {
  const _EditPetForm({required this.originalPet});

  final Pet originalPet;

  @override
  ConsumerState<_EditPetForm> createState() => _EditPetFormState();
}

class _EditPetFormState extends ConsumerState<_EditPetForm> {
  final _formKey = GlobalKey<FormState>();
  late final Pet _originalPet;
  late final TextEditingController _nameController;
  late final TextEditingController _breedController;
  late final TextEditingController _metricController;
  late final TextEditingController _notesController;
  late final Map<String, TextEditingController> _speciesDetailControllers;
  late PetGender _gender;
  late PetManagementUnit _managementUnit;
  late DateTime? _birthDate;
  late DateTime? _arrivalDate;
  late bool _breedIsCustom;
  bool _isSubmitting = false;
  bool _isPickingPhoto = false;
  bool _removeExistingPhoto = false;
  String? _submitError;
  String? _photoError;
  PendingPetPhoto? _replacementPhoto;

  @override
  void initState() {
    super.initState();
    _originalPet = widget.originalPet;
    _nameController = TextEditingController(text: _originalPet.name);
    _breedController = TextEditingController(text: _originalPet.breed);
    _metricController = TextEditingController(
      text: editablePetMetric(_originalPet),
    );
    _notesController = TextEditingController(text: _originalPet.notes);
    _speciesDetailControllers = {
      for (final entry in _originalPet.speciesDetails.entries)
        entry.key: TextEditingController(text: entry.value),
    };
    _gender = _originalPet.gender;
    _managementUnit = _originalPet.managementUnit;
    _birthDate = _originalPet.birthDate;
    _arrivalDate = _originalPet.arrivalDate;
    _breedIsCustom = !petBreedOptionsFor(
      _originalPet.species,
    ).any((option) => option.exactlyMatches(_originalPet.breed));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _breedController.dispose();
    _metricController.dispose();
    _notesController.dispose();
    for (final controller in _speciesDetailControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _selectBreed() async {
    if (_isSubmitting) {
      return;
    }
    final selection = await context.push<PetBreedSelection>(
      '/pets/breeds?species=${_originalPet.species.code}',
      extra: PetBreedSelection(
        name: _breedController.text.trim(),
        isCustom: _breedIsCustom,
      ),
    );
    if (!mounted || selection == null) {
      return;
    }
    _breedController.text = selection.name;
    setState(() => _breedIsCustom = selection.isCustom);
  }

  Future<void> _selectBirthDate() async {
    final now = ref.read(petEditClockProvider)();
    final selected = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 1, now.month, now.day),
      firstDate: DateTime(1980),
      lastDate: DateTime(now.year, now.month, now.day),
      helpText: '选择出生日期',
      cancelText: '取消',
      confirmText: '确定',
    );
    if (mounted && selected != null) {
      setState(() => _birthDate = selected);
    }
  }

  Future<void> _selectArrivalDate() async {
    final now = ref.read(petEditClockProvider)();
    final current = _arrivalDate;
    final selected = await showDatePicker(
      context: context,
      initialDate: current == null || current.isAfter(now) ? now : current,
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

  Future<void> _save() async {
    if (_isSubmitting || !(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });
    FocusScope.of(context).unfocus();
    final now = ref.read(petEditClockProvider)();
    final metric = _metricController.text.trim();
    final weight = parsePetWeightMetric(metric, _originalPet.species);
    final updatedPet = _originalPet.copyWith(
      name: _nameController.text.trim(),
      breed: _breedController.text.trim(),
      gender: _gender,
      birthDate: _birthDate,
      clearBirthDate: _birthDate == null,
      arrivalDate: _arrivalDate,
      clearArrivalDate: _arrivalDate == null,
      currentMetric: metric,
      weightValue: weight?.$1,
      weightUnit: weight?.$2,
      clearWeight: metric.isEmpty,
      managementUnit: _managementUnit,
      notes: _notesController.text.trim(),
      speciesDetails: {
        for (final entry in _speciesDetailControllers.entries)
          entry.key: entry.value.text.trim(),
      },
    );
    Pet? saved;
    try {
      saved = await ref
          .read(petMutationProvider.notifier)
          .updatePet(
            operationId:
                'pet-edit-${_originalPet.id}-${now.microsecondsSinceEpoch}',
            pet: updatedPet.copyWith(updatedAt: now),
            replacementPhoto: _replacementPhoto,
            removePhoto: _removeExistingPhoto && _replacementPhoto == null,
          );
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSubmitting = false;
        _submitError = '保存失败，请稍后重试';
      });
      return;
    }
    if (!mounted) {
      return;
    }
    showAppSuccessFeedback(context, '已保存宠物资料');
    context.pop(saved);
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
        if (selected != null) {
          _replacementPhoto = selected;
          _removeExistingPhoto = false;
        }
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

  Future<void> _deletePet() async {
    if (_isSubmitting) {
      return;
    }
    final confirmed = await showAppDestructiveConfirmation(
      context: context,
      title: '删除宠物档案？',
      description:
          '将对“${_originalPet.name}”执行本地软删除：档案从日常界面隐藏，关联提醒停用，待完成照护任务取消。已完成的照护事实和历史记录不会被伪造或撤销。',
      confirmationPhrase: '本人确定删除此档案',
      actionLabel: '删除此档案',
      affectedItems: [_originalPet.name],
    );
    if (confirmed != true || !mounted) {
      return;
    }
    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });
    try {
      await ref
          .read(petMutationProvider.notifier)
          .deletePet(
            id: _originalPet.id,
            operationId: ref.read(idGeneratorProvider).next('pet-delete'),
          );
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSubmitting = false;
        _submitError = '删除失败，原档案没有改变，请稍后重试。';
      });
      return;
    }
    if (mounted && context.canPop()) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final storedBytes = _originalPet.avatarMediaId == null
        ? null
        : ref.watch(petAvatarBytesProvider(_originalPet.avatarMediaId)).value;
    final existingImage = _removeExistingPhoto || storedBytes == null
        ? null
        : MemoryImage(storedBytes);
    return Scaffold(
      key: const Key('edit-pet-page'),
      appBar: AppBar(
        title: const Text('编辑宠物档案'),
        actions: [
          TextButton(
            key: const Key('cancel-edit-pet'),
            onPressed: _isSubmitting ? null : () => context.pop(),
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
                color: Color(
                  _originalPet.avatarColorValue,
                ).withValues(alpha: 0.25),
                child: Text(
                  '正在编辑 ${_originalPet.name}，保存后会更新原档案。',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              PetPhotoSetupCard(
                sectionKey: const Key('edit-pet-photo-section'),
                petName: _nameController.text.trim().isEmpty
                    ? _originalPet.name
                    : _nameController.text.trim(),
                title: '宠物照片',
                description:
                    ref.watch(petPhotoActionServiceProvider).isSupported
                    ? '使用真实照片作为它的身份主视觉。更换时会先保存新照片，再安全清理旧副本。'
                    : '当前 Web 版本暂不支持更换本地照片。',
                photo: _replacementPhoto,
                existingImage: existingImage,
                isPicking: _isPickingPhoto,
                pickerSupported: ref
                    .watch(petPhotoActionServiceProvider)
                    .isSupported,
                errorMessage: _photoError,
                onPick: _pickPhoto,
                onRemove: () => setState(() {
                  _replacementPhoto = null;
                  _removeExistingPhoto = _originalPet.avatarMediaId != null;
                  _photoError = null;
                }),
              ),
              const SizedBox(height: AppSpacing.md),
              AppLabeledField(
                label: '名称 *',
                child: TextFormField(
                  key: const Key('edit-pet-name-field'),
                  controller: _nameController,
                  enabled: !_isSubmitting,
                  maxLength: 30,
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? '请填写宠物名称' : null,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppLabeledField(
                label: '宠物大类',
                child: TextFormField(
                  key: const Key('edit-pet-species-field'),
                  initialValue: _originalPet.species.label,
                  readOnly: true,
                  decoration: const InputDecoration(
                    helperText: '物种大类关系到白名单和照护规则，本页不直接变更。',
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppLabeledField(
                label: '${_originalPet.species.breedFieldLabel} *',
                child: TextFormField(
                  key: const Key('edit-pet-breed-field'),
                  controller: _breedController,
                  readOnly: true,
                  enabled: !_isSubmitting,
                  onTap: _selectBreed,
                  decoration: InputDecoration(
                    suffixIcon: const Icon(Icons.chevron_right_rounded),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? '请选择${_originalPet.species.breedFieldLabel}'
                      : null,
                ),
              ),
              if (_breedIsCustom) ...[
                const SizedBox(height: AppSpacing.xs),
                const Text(
                  '请确认动物来源合法，并遵守所在地野生动物、养犬、检疫和外来物种管理规定。',
                  key: Key('edit-custom-breed-legal-notice'),
                  style: TextStyle(color: AppColors.inkMuted),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              AppSegmentedChoice<PetGender>(
                key: const Key('edit-pet-gender-field'),
                keyPrefix: 'edit-pet-gender',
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
              _DateField(
                key: const Key('edit-pet-birth-date'),
                label: '出生日期或年龄',
                value: _birthDate == null ? '未填写' : _dateLabel(_birthDate!),
                onTap: _isSubmitting ? null : _selectBirthDate,
                onClear: _birthDate == null || _isSubmitting
                    ? null
                    : () => setState(() => _birthDate = null),
              ),
              const SizedBox(height: AppSpacing.md),
              _DateField(
                key: const Key('edit-pet-arrival-date'),
                label: '到家日期',
                value: _arrivalDate == null ? '未填写' : _dateLabel(_arrivalDate!),
                onTap: _isSubmitting ? null : _selectArrivalDate,
                onClear: _arrivalDate == null || _isSubmitting
                    ? null
                    : () => setState(() => _arrivalDate = null),
              ),
              const SizedBox(height: AppSpacing.md),
              AppLabeledField(
                label: _originalPet.species == PetSpecies.aquatic
                    ? '当前管理信息'
                    : '当前体重',
                child: TextFormField(
                  key: const Key('edit-pet-metric-field'),
                  controller: _metricController,
                  enabled: !_isSubmitting,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppSegmentedChoice<PetManagementUnit>(
                key: const Key('edit-pet-management-field'),
                keyPrefix: 'edit-pet-management',
                label: '管理方式',
                value: _managementUnit,
                enabled: !_isSubmitting,
                options: [
                  for (final value in PetManagementUnit.values)
                    AppChoiceOption(
                      id: value.name,
                      value: value,
                      label: value.label,
                    ),
                ],
                onChanged: (value) => setState(() => _managementUnit = value),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                '${_originalPet.species.label}专属资料',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              for (final entry in _speciesDetailControllers.entries) ...[
                if (petDetailChoiceOptions.containsKey(entry.key))
                  AppChoiceField<String>(
                    key: Key('edit-pet-detail-choice-${entry.key}'),
                    label: entry.key,
                    value: entry.value.text,
                    enabled: !_isSubmitting,
                    options: [
                      for (final option in _detailOptions(
                        entry.key,
                        entry.value.text,
                      ))
                        AppChoiceOption(
                          id: Uri.encodeComponent(option),
                          value: option,
                          label: option,
                        ),
                    ],
                    onChanged: (value) {
                      entry.value.text = value;
                      setState(() {});
                    },
                  )
                else
                  AppLabeledField(
                    label: entry.key,
                    child: TextFormField(
                      key: Key('edit-pet-detail-${entry.key}'),
                      controller: entry.value,
                      enabled: !_isSubmitting,
                    ),
                  ),
                const SizedBox(height: AppSpacing.md),
              ],
              AppLabeledField(
                label: '备注（选填）',
                child: TextFormField(
                  key: const Key('edit-pet-notes-field'),
                  controller: _notesController,
                  enabled: !_isSubmitting,
                  maxLines: 3,
                ),
              ),
              if (_submitError != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  _submitError!,
                  key: const Key('edit-pet-submit-error'),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                key: const Key('save-edit-pet'),
                label: _isSubmitting ? '保存中…' : '保存修改',
                icon: Icons.check_rounded,
                expand: true,
                onPressed: _isSubmitting ? null : _save,
              ),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  key: const Key('delete-pet-button'),
                  onPressed: _isSubmitting ? null : _deletePet,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                  ),
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('删除宠物档案'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<String> _detailOptions(String label, String current) {
    final options = [...?petDetailChoiceOptions[label]];
    if (current.isNotEmpty && !options.contains(current)) {
      options.insert(0, current);
    }
    return options;
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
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
              tooltip: '清除$label',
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
