import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_labeled_field.dart';
import '../../../core/widgets/app_tag.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/pet_portrait.dart';
import '../../../core/widgets/responsive_page.dart';
import '../../../data/mock/mock_providers.dart';
import '../../../models/pet.dart';
import '../../../models/weight_unit.dart';
import '../media/pending_pet_photo.dart';
import '../media/pet_photo_picker.dart';
import 'pet_profile_draft.dart';
import 'pet_vision_client.dart';
import 'pet_vision_providers.dart';

class PetProfileDraftReviewPage extends ConsumerStatefulWidget {
  const PetProfileDraftReviewPage({
    this.draft,
    this.photo,
    this.initialPhoto,
    this.onHumanConfirm,
    super.key,
  });

  final PetProfileDraft? draft;
  final ImageProvider<Object>? photo;
  final PendingPetPhoto? initialPhoto;
  final ValueChanged<PetProfileDraft>? onHumanConfirm;

  @override
  ConsumerState<PetProfileDraftReviewPage> createState() =>
      _PetProfileDraftReviewPageState();
}

class _PetProfileDraftReviewPageState
    extends ConsumerState<PetProfileDraftReviewPage> {
  PendingPetPhoto? _selectedPhoto;
  PetProfileDraft? _generatedDraft;
  bool _isPicking = false;
  bool _isRequesting = false;
  String? _photoError;

  @override
  void initState() {
    super.initState();
    _selectedPhoto = widget.initialPhoto;
    _generatedDraft = widget.draft;
  }

  Future<void> _requestVision() async {
    final selectedPhoto = _selectedPhoto;
    if (_isRequesting || selectedPhoto == null) return;
    final client = ref.read(petVisionClientProvider);
    if (!client.isAvailable) return;
    setState(() {
      _isRequesting = true;
      _photoError = null;
    });
    try {
      final response = await client.createDraft(
        PetVisionRequest(
          photo: PetVisionPhotoInput.pending(selectedPhoto),
          locale: Localizations.localeOf(context).toLanguageTag(),
        ),
      );
      if (!mounted) return;
      final now = DateTime.now().toLocal();
      setState(() {
        _generatedDraft = response.toDraft(
          draftId: ref.read(idGeneratorProvider).next('pet-profile-draft'),
          createdAt: now,
        );
      });
    } on PetVisionUnavailableException {
      if (mounted) setState(() => _photoError = '小万还在准备中。');
    } on Object {
      if (mounted) setState(() => _photoError = '这次没看清，可以再试一次。');
    } finally {
      if (mounted) setState(() => _isRequesting = false);
    }
  }

  Future<void> _pickPhoto() async {
    if (_isPicking) return;
    final action = ref.read(petPhotoActionServiceProvider);
    if (!action.isSupported) return;
    setState(() {
      _isPicking = true;
      _photoError = null;
    });
    try {
      final selected = await action.selectPhoto();
      if (!mounted || selected == null) return;
      setState(() => _selectedPhoto = selected);
    } on PetPhotoPickerException catch (error) {
      if (!mounted) return;
      setState(() => _photoError = error.message);
    } on Object {
      if (!mounted) return;
      setState(() => _photoError = '照片没有读取成功，请稍后重试');
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  void _leave() {
    if (context.canPop()) {
      context.pop(_selectedPhoto);
    } else {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final draft = _generatedDraft;
    final isPreview = draft == null;
    final canReview =
        draft?.status == PetProfileDraftStatus.readyForReview &&
        widget.onHumanConfirm != null;
    final pickerSupported = isPreview
        ? ref.watch(petPhotoActionServiceProvider).isSupported
        : false;
    final visionAvailable = isPreview
        ? ref.watch(petVisionClientProvider).isAvailable
        : false;
    final resolvedPhoto = _selectedPhoto == null
        ? widget.photo
        : MemoryImage(_selectedPhoto!.bytes);
    return Scaffold(
      key: const Key('pet-profile-draft-review-page'),
      backgroundColor: AppColors.warmWhite,
      appBar: AppBar(
        title: const Text('照片建档'),
        leading: IconButton(
          tooltip: '返回宠物资料',
          onPressed: _leave,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: ResponsivePage(
        maxWidth: 720,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageHeader(
              title: isPreview ? '小万帮你整理档案' : '小万先帮你整理了一份档案',
              subtitle: isPreview
                  ? _selectedPhoto == null
                        ? '先选一张它的照片。'
                        : '照片选好了，你来决定下一步。'
                  : '看看有没有认错，确认后再保存。',
              trailing: PetPortrait(
                key: Key(
                  _selectedPhoto == null
                      ? 'draft-pet-portrait'
                      : 'draft-selected-photo-preview',
                ),
                petName: draft?.name?.trim().isNotEmpty == true
                    ? draft!.name!.trim()
                    : '新伙伴',
                image: resolvedPhoto,
                size: 88,
                onAddPhoto: isPreview && pickerSupported && !_isPicking
                    ? _pickPhoto
                    : null,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTag(
              key: const Key('draft-preview-status'),
              label: isPreview ? '功能预览' : '等待你的确认',
              color: isPreview ? AppColors.blueSoft : AppColors.orangeSoft,
            ),
            const SizedBox(height: AppSpacing.lg),
            if (isPreview)
              _PreviewFlow(
                selectedPhoto: _selectedPhoto,
                isPicking: _isPicking,
                pickerSupported: pickerSupported,
                visionAvailable: visionAvailable,
                isRequesting: _isRequesting,
                errorMessage: _photoError,
                onPick: _pickPhoto,
                onRequestVision: _requestVision,
              )
            else
              _ReviewFields(
                draft: draft,
                canReview: canReview,
                onHumanConfirm: widget.onHumanConfirm,
              ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              key: const Key('leave-draft-preview'),
              label: isPreview ? '返回继续手动填写' : '暂不确认',
              style: AppButtonStyle.text,
              expand: true,
              onPressed: _leave,
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewFlow extends StatelessWidget {
  const _PreviewFlow({
    required this.selectedPhoto,
    required this.isPicking,
    required this.pickerSupported,
    required this.visionAvailable,
    required this.isRequesting,
    required this.errorMessage,
    required this.onPick,
    required this.onRequestVision,
  });

  final PendingPetPhoto? selectedPhoto;
  final bool isPicking;
  final bool pickerSupported;
  final bool visionAvailable;
  final bool isRequesting;
  final String? errorMessage;
  final VoidCallback onPick;
  final VoidCallback onRequestVision;

  @override
  Widget build(BuildContext context) {
    final hasPhoto = selectedPhoto != null;
    return AppCard(
      color: AppColors.cream,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            hasPhoto ? '用这张照片整理资料' : '从一张照片开始',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            hasPhoto
                ? '照片只会在你明确确认后用于后续建档流程。当前不会上传或自动识别。'
                : '照片是可选的。你也可以返回，继续手动填写宠物资料。',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            key: const Key('draft-select-photo'),
            label: isPicking
                ? '正在读取照片…'
                : hasPhoto
                ? '重新选择照片'
                : '从相册选择照片',
            icon: Icons.photo_library_outlined,
            expand: true,
            onPressed: pickerSupported && !isPicking ? onPick : null,
          ),
          if (!pickerSupported) ...[
            const SizedBox(height: AppSpacing.sm),
            const Text('当前平台暂不支持选择本地照片，你仍可继续手动填写。'),
          ],
          if (errorMessage != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              errorMessage!,
              key: const Key('draft-photo-error'),
              style: const TextStyle(color: AppColors.danger),
            ),
          ],
          if (hasPhoto) ...[
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              key: const Key('request-xiaowan-vision'),
              label: isRequesting ? '小万正在看看…' : '让小万帮我看看',
              icon: Icons.auto_awesome_rounded,
              expand: true,
              onPressed: visionAvailable && !isRequesting
                  ? onRequestVision
                  : null,
            ),
            const SizedBox(height: AppSpacing.sm),
            if (!visionAvailable)
              const AppTag(label: '小万还在准备中', color: AppColors.orangeSoft)
            else
              Text(
                '只有你主动点击后，照片才会进入未来的智能建档流程。',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppColors.inkMuted),
              ),
          ],
        ],
      ),
    );
  }
}

class _ReviewFields extends StatelessWidget {
  const _ReviewFields({
    required this.draft,
    required this.canReview,
    required this.onHumanConfirm,
  });

  final PetProfileDraft draft;
  final bool canReview;
  final ValueChanged<PetProfileDraft>? onHumanConfirm;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('逐项检查', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '候选信息不是事实，你可以修改每一项。',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
              ),
              const SizedBox(height: AppSpacing.md),
              _DraftTextField(
                key: const Key('draft-name-field'),
                label: '名字',
                value: draft.name,
                enabled: canReview,
              ),
              _DraftTextField(
                key: const Key('draft-species-field'),
                label: '物种',
                value: draft.speciesCandidate?.value?.label,
                candidate: draft.speciesCandidate,
                enabled: canReview,
              ),
              _DraftTextField(
                key: const Key('draft-breed-field'),
                label: '可能品种',
                value: draft.breedCandidate?.value,
                candidate: draft.breedCandidate,
                enabled: canReview,
              ),
              _DraftTextField(
                key: const Key('draft-color-field'),
                label: '毛色或外观',
                value: draft.colorCandidate?.value,
                candidate: draft.colorCandidate,
                enabled: canReview,
              ),
              _DraftTextField(
                key: const Key('draft-age-stage-field'),
                label: '年龄阶段',
                value: draft.ageStageCandidate?.value?.label,
                candidate: draft.ageStageCandidate,
                enabled: canReview,
              ),
              _DraftTextField(
                key: const Key('draft-sex-field'),
                label: '性别',
                value: draft.sexCandidate?.value?.label,
                candidate: draft.sexCandidate,
                enabled: canReview,
              ),
              _DraftTextField(
                key: const Key('draft-birth-date-field'),
                label: '生日',
                value: draft.birthDate == null
                    ? null
                    : '${draft.birthDate!.year}年${draft.birthDate!.month}月${draft.birthDate!.day}日',
                enabled: canReview,
              ),
              _DraftTextField(
                key: const Key('draft-weight-field'),
                label: '体重',
                value: draft.weightValue == null
                    ? null
                    : '${draft.weightValue} ${draft.weightUnit?.label ?? ''}'
                          .trim(),
                enabled: canReview,
                showBottomSpacing: false,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        const AppCard(
          color: AppColors.greenSoft,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.verified_user_outlined, color: AppColors.greenText),
              SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text('单张照片不会用于诊断，也不会硬猜生日或性别。只有你明确确认后，草稿才可以进入正式保存流程。'),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        AppButton(
          key: const Key('confirm-pet-profile-draft'),
          label: '确认这份档案',
          icon: Icons.check_rounded,
          expand: true,
          onPressed: canReview
              ? () => onHumanConfirm!(draft.confirm(humanConfirmed: true))
              : null,
        ),
      ],
    );
  }
}

class _DraftTextField extends StatelessWidget {
  const _DraftTextField({
    required this.label,
    required this.enabled,
    this.value,
    this.candidate,
    this.showBottomSpacing = true,
    super.key,
  });

  final String label;
  final String? value;
  final PetProfileCandidate<Object?>? candidate;
  final bool enabled;
  final bool showBottomSpacing;

  @override
  Widget build(BuildContext context) {
    final resolvedValue = value?.trim();
    final displayValue = resolvedValue == null || resolvedValue.isEmpty
        ? ''
        : resolvedValue;
    return Padding(
      padding: EdgeInsets.only(bottom: showBottomSpacing ? AppSpacing.md : 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppLabeledField(
            label: label,
            child: TextFormField(
              initialValue: displayValue,
              enabled: enabled,
              decoration: InputDecoration(hintText: '暂时无法可靠判断，请你填写'),
            ),
          ),
          if (candidate != null) ...[
            const SizedBox(height: AppSpacing.xs),
            AppTag(
              label: candidate!.confidence.label,
              color: switch (candidate!.confidence) {
                PetProfileDraftConfidence.high => AppColors.greenSoft,
                PetProfileDraftConfidence.medium => AppColors.blueSoft,
                PetProfileDraftConfidence.low ||
                PetProfileDraftConfidence.unknown => AppColors.cream,
              },
            ),
          ],
        ],
      ),
    );
  }
}
