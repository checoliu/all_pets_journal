import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_labeled_field.dart';
import '../../core/widgets/app_choice.dart';
import '../../core/widgets/app_feedback.dart';
import '../../core/widgets/app_scaled_icon.dart';
import '../../core/widgets/app_tag.dart';
import '../../core/widgets/demo_data_notice.dart';
import '../../core/widgets/responsive_page.dart';
import '../../core/widgets/status_views.dart';
import '../../data/mock/mock_providers.dart';
import '../../models/pet.dart';
import '../../models/pet_record.dart';
import '../../models/pet_record_media.dart';
import '../../models/weight_unit.dart';
import '../pets/media/pending_pet_photo.dart';
import '../pets/media/pet_photo_picker.dart';
import '../pets/media/pet_photo_picker_provider.dart';
import '../pets/widgets/persisted_pet_avatar.dart';
import 'providers/record_providers.dart';
import 'services/weight_unit_resolver.dart';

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
  final _customTypeController = TextEditingController();
  final _weightValueController = TextEditingController();
  final _customTypeFocusNode = FocusNode();
  late String _selectedType;
  late DateTime _occurredAt;
  WeightUnit? _selectedWeightUnit;
  bool _weightDefaultInitialized = false;
  bool _showWeightUnitError = false;
  bool _isSubmitting = false;
  bool _isPickingPhoto = false;
  final List<PendingPetPhoto> _photos = [];

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialType ?? '日常';
    _occurredAt = ref.read(recordClockProvider)();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _customTypeController.dispose();
    _weightValueController.dispose();
    _customTypeFocusNode.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) {
      return;
    }
    final recordType = recordTypeFromLabel(_selectedType);
    if (recordType == PetRecordType.weight && _selectedWeightUnit == null) {
      setState(() => _showWeightUnitError = true);
      return;
    }
    setState(() => _isSubmitting = true);
    FocusScope.of(context).unfocus();
    final now = ref.read(recordClockProvider)();
    if (_occurredAt.isAfter(now)) {
      setState(() => _isSubmitting = false);
      _showMessage('发生时间不能晚于当前时间');
      return;
    }
    final operationId = now.microsecondsSinceEpoch.toString();
    final petId = ref.read(currentPetIdProvider);
    if (petId == null) {
      setState(() => _isSubmitting = false);
      _showMessage('请先添加宠物档案');
      return;
    }
    PetRecord? record;
    try {
      record = await ref
          .read(recordListProvider.notifier)
          .create(
            operationId: operationId,
            petId: petId,
            type: recordType,
            title: _titleController.text,
            content: _contentController.text,
            occurredAt: _occurredAt,
            customTypeName: _selectedType == '自定义'
                ? _customTypeController.text.trim()
                : null,
            weightValue: recordType == PetRecordType.weight
                ? double.tryParse(
                    _weightValueController.text.trim().replaceAll(',', '.'),
                  )
                : null,
            weightUnit: recordType == PetRecordType.weight
                ? _selectedWeightUnit
                : null,
            photos: List.unmodifiable(_photos),
          );
    } on Exception {
      if (!mounted) {
        return;
      }
      setState(() => _isSubmitting = false);
      _showMessage('保存失败，请稍后重试');
      return;
    }
    if (!mounted) {
      return;
    }
    if (record == null) {
      setState(() => _isSubmitting = false);
      _showMessage('保存失败，请稍后重试');
      return;
    }
    showAppSuccessFeedback(context, '本次记录已添加');
    if (context.canPop()) {
      context.pop(record);
    } else {
      context.go('/home');
    }
  }

  Future<void> _pickPhoto() async {
    if (_isSubmitting || _isPickingPhoto || _photos.length >= maxRecordPhotos) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _isPickingPhoto = true);
    try {
      final selected = await ref.read(petPhotoPickerProvider).pickFromGallery();
      if (!mounted || selected == null) return;
      setState(() => _photos.add(selected));
    } on PetPhotoPickerException catch (error) {
      if (mounted) _showMessage(error.message);
    } on Object {
      if (mounted) _showMessage('照片没有读取成功，请换一张重试');
    } finally {
      if (mounted) setState(() => _isPickingPhoto = false);
    }
  }

  void _removePhoto(int index) {
    if (_isSubmitting || _isPickingPhoto) return;
    setState(() => _photos.removeAt(index));
  }

  Future<void> _selectOccurredAt() async {
    FocusScope.of(context).unfocus();
    final now = ref.read(recordClockProvider)();
    final selectedDate = await ref.read(recordDatePickerProvider)(
      context,
      _dateOnly(_occurredAt.isAfter(now) ? now : _occurredAt),
      _dateOnly(now),
    );
    if (!mounted || selectedDate == null) {
      return;
    }
    final selectedTime = await ref.read(recordTimePickerProvider)(
      context,
      TimeOfDay.fromDateTime(_occurredAt),
    );
    if (!mounted || selectedTime == null) {
      return;
    }
    final candidate = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      selectedTime.hour,
      selectedTime.minute,
    );
    if (candidate.isAfter(ref.read(recordClockProvider)())) {
      _showMessage('发生时间不能晚于当前时间');
      return;
    }
    setState(() => _occurredAt = candidate);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  void _changeRecordType(String value) {
    if (value == _selectedType) {
      return;
    }
    if (value != '自定义') {
      _customTypeFocusNode.unfocus();
      _customTypeController.clear();
    }
    setState(() {
      _selectedType = value;
      _showWeightUnitError = false;
      if (recordTypeFromLabel(value) == PetRecordType.weight) {
        _weightDefaultInitialized = false;
      } else {
        _weightValueController.clear();
        _selectedWeightUnit = null;
      }
    });
    if (value == '自定义') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _customTypeFocusNode.requestFocus();
        }
      });
    }
  }

  WeightUnit? _resolveDefaultWeightUnit({
    Pet? pet,
    WeightUnitPreference? preference,
  }) {
    pet ??= ref.read(currentPetProvider);
    if (pet == null) {
      return null;
    }
    return resolveDefaultWeightUnit(
      preference: preference ?? ref.read(weightUnitPreferenceProvider),
      pet: pet,
      records: ref.read(currentPetRecordsProvider),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pet = ref.watch(currentPetProvider);
    final preferences = ref.watch(userPreferencesProvider).value;
    final quickActions = ref.watch(currentQuickActionsProvider);
    final typeOptions = <String>{
      _selectedType,
      ...quickActions,
      '日常',
      '健康',
      '体重',
      '疫苗',
      '驱虫',
      '用药',
      '自定义',
    }.toList();
    if (recordTypeFromLabel(_selectedType) == PetRecordType.weight &&
        !_weightDefaultInitialized &&
        pet != null &&
        preferences != null) {
      _selectedWeightUnit = _resolveDefaultWeightUnit(
        pet: pet,
        preference: preferences.weightUnitPreference,
      );
      _weightDefaultInitialized = true;
    }
    if (pet == null) {
      return const Scaffold(
        key: Key('add-record-page'),
        body: AppEmptyState(
          title: '还没有记录对象',
          message: '请先添加宠物档案。',
          icon: Icons.pets_outlined,
        ),
      );
    }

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
                    PersistedPetAvatar(pet: pet, size: 54),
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
              const SizedBox(height: AppSpacing.sm),
              const DemoDataNotice(
                key: Key('record-demo-data-notice'),
                message: '记录与所选照片保存在当前设备，不会自动上传。',
              ),
              const SizedBox(height: AppSpacing.lg),
              AppChoiceField<String>(
                key: const Key('record-type-choice'),
                label: '记录类型',
                sheetTitle: '选择记录类型',
                value: _selectedType,
                options: [
                  for (final type in typeOptions)
                    AppChoiceOption(
                      id: Uri.encodeComponent(type),
                      value: type,
                      label: type,
                    ),
                ],
                enabled: !_isSubmitting,
                onChanged: _changeRecordType,
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: _selectedType == '自定义'
                    ? Padding(
                        key: const Key('custom-record-type-container'),
                        padding: const EdgeInsets.only(top: AppSpacing.md),
                        child: AppLabeledField(
                          label: '自定义类型名称 *',
                          child: TextFormField(
                            key: const Key('custom-record-type-field'),
                            controller: _customTypeController,
                            focusNode: _customTypeFocusNode,
                            enabled: !_isSubmitting,
                            maxLength: 20,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              hintText: '例如：剪指甲、洗澡、换水、梳毛',
                            ),
                            validator: (value) {
                              if (_selectedType != '自定义') {
                                return null;
                              }
                              final name = value?.trim() ?? '';
                              if (name.isEmpty) {
                                return '请填写自定义类型名称';
                              }
                              if (name.length > 20) {
                                return '自定义类型名称不能超过 20 个字符';
                              }
                              return null;
                            },
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child:
                    recordTypeFromLabel(_selectedType) == PetRecordType.weight
                    ? Padding(
                        key: const Key('weight-record-fields'),
                        padding: const EdgeInsets.only(top: AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppLabeledField(
                              label: '重量数值 *',
                              child: TextFormField(
                                key: const Key('weight-value-field'),
                                controller: _weightValueController,
                                enabled: !_isSubmitting,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: const InputDecoration(
                                  hintText: '请输入称重结果',
                                ),
                                validator: (value) {
                                  if (recordTypeFromLabel(_selectedType) !=
                                      PetRecordType.weight) {
                                    return null;
                                  }
                                  final weight = double.tryParse(
                                    (value ?? '').trim().replaceAll(',', '.'),
                                  );
                                  if (weight == null || weight <= 0) {
                                    return '请输入有效的重量数值';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AppSegmentedChoice<WeightUnit?>(
                              key: const Key('record-weight-unit-choice'),
                              keyPrefix: 'record-weight-unit',
                              label: '重量单位 *',
                              value: _selectedWeightUnit,
                              options: const [
                                AppChoiceOption(
                                  id: 'kg',
                                  value: WeightUnit.kg,
                                  label: 'kg',
                                ),
                                AppChoiceOption(
                                  id: 'g',
                                  value: WeightUnit.g,
                                  label: 'g',
                                ),
                              ],
                              enabled: !_isSubmitting,
                              onChanged: (value) {
                                setState(() {
                                  _selectedWeightUnit = value;
                                  _showWeightUnitError = false;
                                });
                              },
                            ),
                            if (_showWeightUnitError) ...[
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                '请选择 kg 或 g',
                                key: const Key('weight-unit-required'),
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.error,
                                    ),
                              ),
                            ],
                          ],
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              const SizedBox(height: AppSpacing.md),
              AppLabeledField(
                label: '标题 *',
                child: TextFormField(
                  key: const Key('record-title-field'),
                  controller: _titleController,
                  decoration: const InputDecoration(hintText: '简短写下发生了什么'),
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? '请填写记录标题' : null,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppLabeledField(
                label: '详细内容（选填）',
                child: TextFormField(
                  key: const Key('record-content-field'),
                  controller: _contentController,
                  minLines: 4,
                  maxLines: 8,
                  decoration: const InputDecoration(
                    hintText: '可以记录数量、状态、环境和你的观察',
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppCard(
                key: const Key('record-occurred-at'),
                semanticLabel: '修改记录发生时间',
                onTap: _isSubmitting ? null : _selectOccurredAt,
                child: Row(
                  children: [
                    const AppScaledIcon(
                      Icons.schedule_rounded,
                      color: AppColors.blueText,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('发生时间'),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            formatRecordOccurredAt(
                              _occurredAt,
                              ref.watch(recordClockProvider)(),
                            ),
                            key: const Key('record-occurred-at-label'),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    const AppScaledIcon(
                      Icons.chevron_right_rounded,
                      baseSize: 20,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _RecordPhotoDraftSection(
                photos: _photos,
                isPicking: _isPickingPhoto,
                enabled: !_isSubmitting,
                onAdd: _pickPhoto,
                onRemove: _removePhoto,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                key: const Key('save-record-button'),
                label: _isSubmitting ? '保存中…' : '保存记录',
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
}

class _RecordPhotoDraftSection extends StatelessWidget {
  const _RecordPhotoDraftSection({
    required this.photos,
    required this.isPicking,
    required this.enabled,
    required this.onAdd,
    required this.onRemove,
  });

  final List<PendingPetPhoto> photos;
  final bool isPicking;
  final bool enabled;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    final canAdd = enabled && !isPicking && photos.length < maxRecordPhotos;
    return AppCard(
      key: const Key('record-photo-draft'),
      color: AppColors.cream,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const AppScaledIcon(
                Icons.photo_library_outlined,
                color: AppColors.orangeText,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '记录照片',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      photos.isEmpty
                          ? '可以逐张添加，最多 $maxRecordPhotos 张'
                          : '${photos.length}/$maxRecordPhotos 张 · 保存记录后一起保留',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (var index = 0; index < photos.length; index++)
                _DraftPhotoTile(
                  key: Key('record-photo-$index'),
                  photo: photos[index],
                  index: index,
                  enabled: enabled && !isPicking,
                  onRemove: onRemove,
                ),
              if (photos.length < maxRecordPhotos)
                Semantics(
                  button: true,
                  label: '添加照片',
                  enabled: canAdd,
                  child: InkWell(
                    key: const Key('add-record-photo'),
                    borderRadius: BorderRadius.circular(18),
                    onTap: canAdd ? onAdd : null,
                    child: Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        color: AppColors.warmSurface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AppColors.orange.withValues(alpha: 0.22),
                        ),
                      ),
                      alignment: Alignment.center,
                      child: isPicking
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.add_photo_alternate_outlined,
                                  color: AppColors.orangeText,
                                  size: 24,
                                ),
                                SizedBox(height: AppSpacing.xxs),
                                Text(
                                  '添加照片',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
            ],
          ),
          if (photos.length >= maxRecordPhotos) ...[
            const SizedBox(height: AppSpacing.sm),
            const Text(
              '已达到最多 $maxRecordPhotos 张照片',
              key: Key('record-photo-limit'),
              style: TextStyle(color: AppColors.inkMuted),
            ),
          ],
        ],
      ),
    );
  }
}

class _DraftPhotoTile extends StatelessWidget {
  const _DraftPhotoTile({
    super.key,
    required this.photo,
    required this.index,
    required this.enabled,
    required this.onRemove,
  });

  final PendingPetPhoto photo;
  final int index;
  final bool enabled;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: '待保存照片 ${index + 1}',
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.memory(
              photo.bytes,
              width: 88,
              height: 88,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const ColoredBox(
                color: AppColors.blueSoft,
                child: SizedBox(
                  width: 88,
                  height: 88,
                  child: AppScaledIcon(
                    Icons.broken_image_outlined,
                    color: AppColors.inkMuted,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: -8,
            top: -8,
            child: Semantics(
              button: true,
              label: '移除照片 ${index + 1}',
              child: IconButton.filled(
                key: Key('remove-record-photo-$index'),
                onPressed: enabled ? () => onRemove(index) : null,
                icon: const Icon(Icons.close_rounded, size: 17),
                tooltip: '移除照片',
                visualDensity: VisualDensity.compact,
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.warmSurface,
                  foregroundColor: AppColors.ink,
                  minimumSize: const Size(32, 32),
                  padding: EdgeInsets.zero,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

DateTime _dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

String formatRecordOccurredAt(DateTime value, DateTime now) {
  final time =
      '${value.hour.toString().padLeft(2, '0')}:'
      '${value.minute.toString().padLeft(2, '0')}';
  final day = _dateOnly(value);
  final today = _dateOnly(now);
  final yesterday = today.subtract(const Duration(days: 1));
  if (day == today) {
    return '${value.month}月${value.day}日（今天）$time';
  }
  if (day == yesterday) {
    return '${value.month}月${value.day}日（昨天）$time';
  }
  if (value.year == now.year) {
    return '${value.month}月${value.day}日 $time';
  }
  return '${value.year}年${value.month}月${value.day}日 $time';
}
