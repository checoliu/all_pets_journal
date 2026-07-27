import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_choice.dart';
import '../../core/widgets/responsive_page.dart';
import '../../data/mock/mock_providers.dart';
import '../../data/mock/pet_breed_options.dart';
import '../../models/pet.dart';
import '../../models/pet_breed_option.dart';
import 'pet_detail_choices.dart';

class EditPetPage extends ConsumerStatefulWidget {
  const EditPetPage({required this.petId, super.key});

  final String petId;

  @override
  ConsumerState<EditPetPage> createState() => _EditPetPageState();
}

class _EditPetPageState extends ConsumerState<EditPetPage> {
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
  late DateTime _arrivalDate;
  late bool _breedIsCustom;
  bool _isSubmitting = false;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    _originalPet = ref
        .read(petsProvider)
        .firstWhere((pet) => pet.id == widget.petId);
    _nameController = TextEditingController(text: _originalPet.name);
    _breedController = TextEditingController(text: _originalPet.breed);
    _metricController = TextEditingController(text: _originalPet.currentMetric);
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
    final selected = await showDatePicker(
      context: context,
      initialDate: _arrivalDate.isAfter(now) ? now : _arrivalDate,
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
    final updatedPet = _originalPet.copyWith(
      name: _nameController.text.trim(),
      breed: _breedController.text.trim(),
      gender: _gender,
      birthDate: _birthDate,
      clearBirthDate: _birthDate == null,
      arrivalDate: _arrivalDate,
      currentMetric: _metricController.text.trim(),
      managementUnit: _managementUnit,
      notes: _notesController.text.trim(),
      speciesDetails: {
        for (final entry in _speciesDetailControllers.entries)
          entry.key: entry.value.text.trim(),
      },
    );
    bool saved;
    try {
      saved = ref
          .read(petsProvider.notifier)
          .update(
            operationId:
                'pet-edit-${widget.petId}-${now.microsecondsSinceEpoch}',
            pet: updatedPet,
          );
    } on Exception {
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
    if (!saved) {
      setState(() {
        _isSubmitting = false;
        _submitError = '保存失败，请稍后重试';
      });
      return;
    }
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('已保存宠物资料'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    context.pop(updatedPet);
  }

  @override
  Widget build(BuildContext context) {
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
              TextFormField(
                key: const Key('edit-pet-name-field'),
                controller: _nameController,
                enabled: !_isSubmitting,
                maxLength: 30,
                decoration: const InputDecoration(labelText: '名称 *'),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? '请填写宠物名称' : null,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                key: const Key('edit-pet-species-field'),
                initialValue: _originalPet.species.label,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: '宠物大类',
                  helperText: '物种大类关系到白名单和照护规则，本页不直接变更。',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                key: const Key('edit-pet-breed-field'),
                controller: _breedController,
                readOnly: true,
                enabled: !_isSubmitting,
                onTap: _selectBreed,
                decoration: InputDecoration(
                  labelText: '${_originalPet.species.breedFieldLabel} *',
                  suffixIcon: const Icon(Icons.chevron_right_rounded),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? '请选择${_originalPet.species.breedFieldLabel}'
                    : null,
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
              ),
              const SizedBox(height: AppSpacing.md),
              _DateField(
                key: const Key('edit-pet-arrival-date'),
                label: '到家日期',
                value: _dateLabel(_arrivalDate),
                onTap: _isSubmitting ? null : _selectArrivalDate,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                key: const Key('edit-pet-metric-field'),
                controller: _metricController,
                enabled: !_isSubmitting,
                decoration: InputDecoration(
                  labelText: _originalPet.species == PetSpecies.aquatic
                      ? '当前管理信息'
                      : '当前体重',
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
                  TextFormField(
                    key: Key('edit-pet-detail-${entry.key}'),
                    controller: entry.value,
                    enabled: !_isSubmitting,
                    decoration: InputDecoration(labelText: entry.key),
                  ),
                const SizedBox(height: AppSpacing.md),
              ],
              TextFormField(
                key: const Key('edit-pet-notes-field'),
                controller: _notesController,
                enabled: !_isSubmitting,
                maxLines: 3,
                decoration: const InputDecoration(labelText: '备注'),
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
    super.key,
  });

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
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
          const Icon(Icons.calendar_today_outlined, size: 20),
        ],
      ),
    );
  }
}

String _dateLabel(DateTime value) =>
    '${value.year}年${value.month}月${value.day}日';
