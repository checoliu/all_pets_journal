import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_labeled_field.dart';
import '../../core/widgets/app_tag.dart';
import '../../data/mock/pet_breed_options.dart';
import '../../models/pet.dart';
import '../../models/pet_breed_option.dart';

class PetBreedSelectorPage extends StatefulWidget {
  const PetBreedSelectorPage({
    required this.speciesCode,
    this.initialSelection,
    super.key,
  });

  final String? speciesCode;
  final PetBreedSelection? initialSelection;

  @override
  State<PetBreedSelectorPage> createState() => _PetBreedSelectorPageState();
}

class _PetBreedSelectorPageState extends State<PetBreedSelectorPage> {
  static const _customLegalNotice = '请确认动物来源合法，并遵守所在地野生动物、养犬、检疫和外来物种管理规定。';

  static const _indexLetters = [
    'A',
    'B',
    'C',
    'D',
    'E',
    'F',
    'G',
    'H',
    'I',
    'J',
    'K',
    'L',
    'M',
    'N',
    'O',
    'P',
    'Q',
    'R',
    'S',
    'T',
    'U',
    'V',
    'W',
    'X',
    'Y',
    'Z',
    '#',
  ];

  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  final _scrollController = ScrollController();
  late final Map<String, GlobalKey> _groupKeys = {
    for (final letter in _indexLetters)
      letter: GlobalKey(debugLabel: 'breed-group-$letter'),
  };

  String _query = '';
  String? _customError;
  String? _activeLetter;
  bool _isCompleting = false;

  PetSpecies get _species => PetSpecies.values.firstWhere(
    (value) => value.code == widget.speciesCode,
    orElse: () => PetSpecies.other,
  );

  List<PetBreedOption> get _allOptions => petBreedOptionsFor(_species);

  List<PetBreedOption> get _reviewOnlyMatches {
    final normalizedQuery = normalizeBreedSearch(_query);
    if (normalizedQuery.length < 2) {
      return const [];
    }
    return petBreedReviewOptionsFor(_species)
        .where(
          (option) =>
              !option.isSelectableInDefaultList && option.matches(_query),
        )
        .toList(growable: false);
  }

  List<PetBreedOption> get _filteredOptions {
    final options = _allOptions
        .where((option) => option.matches(_query))
        .toList(growable: false);
    options.sort((a, b) {
      final groupCompare = _letterOrder(
        a.firstLetter,
      ).compareTo(_letterOrder(b.firstLetter));
      if (groupCompare != 0) {
        return groupCompare;
      }
      return a.pinyin.compareTo(b.pinyin);
    });
    return options;
  }

  Map<String, List<PetBreedOption>> get _groupedOptions {
    final groups = <String, List<PetBreedOption>>{};
    for (final option in _filteredOptions) {
      groups.putIfAbsent(option.firstLetter, () => []).add(option);
    }
    return groups;
  }

  bool get _showCustomPrompt {
    final value = _query.trim();
    return value.isNotEmpty &&
        _reviewOnlyMatches.isEmpty &&
        !_allOptions.any((option) => option.exactlyMatches(value));
  }

  @override
  void initState() {
    super.initState();
    _activeLetter = _firstAvailableLetter(_groupedOptions);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final groups = _groupedOptions;
    final commonOptions = _allOptions
        .where((option) => option.isCommon && option.firstLetter != '#')
        .toList(growable: false);
    final hasApprovedRegularOptions = _allOptions.any(
      (option) => option.firstLetter != '#',
    );

    return Scaffold(
      key: const Key('pet-breed-selector-page'),
      appBar: AppBar(
        title: Text(_species.breedSelectionTitle),
        actions: [
          TextButton(
            key: const Key('cancel-breed-selection'),
            onPressed: _cancel,
            child: const Text('取消'),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.xs,
                AppSpacing.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.xs),
                    child: AppLabeledField(
                      label: '搜索${_species.breedFieldLabel}',
                      child: TextField(
                        key: const Key('breed-search-field'),
                        controller: _searchController,
                        focusNode: _searchFocusNode,
                        textInputAction: TextInputAction.search,
                        onChanged: _onQueryChanged,
                        decoration: InputDecoration(
                          hintText: '中文、简称、拼音、首字母或英文',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: _query.isEmpty
                              ? null
                              : IconButton(
                                  key: const Key('clear-breed-search'),
                                  tooltip: '清除搜索',
                                  onPressed: () {
                                    _searchController.clear();
                                    _onQueryChanged('');
                                    _searchFocusNode.requestFocus();
                                  },
                                  icon: const Icon(Icons.close_rounded),
                                ),
                        ),
                      ),
                    ),
                  ),
                  if ((widget.initialSelection?.name ?? '')
                      .trim()
                      .isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    AppTag(
                      label: '当前选择：${widget.initialSelection!.name.trim()}',
                      icon: Icons.check_circle_outline_rounded,
                      color: AppColors.greenSoft,
                    ),
                  ],
                  if (_query.isEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.xs),
                      child: AppCard(
                        key: const Key('breed-legal-notice'),
                        color: hasApprovedRegularOptions
                            ? AppColors.cream
                            : AppColors.orangeSoft,
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.info_outline_rounded,
                              size: 20,
                              color: AppColors.inkMuted,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Text(
                                _legalNotice(hasApprovedRegularOptions),
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: AppColors.inkMuted),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  if (_reviewOnlyMatches.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.xs),
                      child: AppCard(
                        key: const Key('breed-unsupported-prompt'),
                        color: AppColors.orangeSoft,
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.gpp_maybe_outlined,
                              size: 20,
                              color: AppColors.inkMuted,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Text(
                                '该名称尚未完成合法状态、来源和所在地规定核验。'
                                '当前不提供普通建档，请咨询所在地主管部门。',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: AppColors.inkMuted),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  if (_query.isEmpty && commonOptions.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      '常见${_species.breedFieldLabel}',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    SizedBox(
                      height: 42,
                      child: ListView.separated(
                        key: const Key('common-breed-list'),
                        scrollDirection: Axis.horizontal,
                        itemCount: commonOptions.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: AppSpacing.xs),
                        itemBuilder: (context, index) {
                          final option = commonOptions[index];
                          final selected = _isSelected(option.displayName);
                          return ChoiceChip(
                            key: Key('common-breed-${option.id}'),
                            label: Text(option.displayName),
                            selected: selected,
                            onSelected: (_) => _completeSelection(
                              PetBreedSelection(
                                name: option.displayName,
                                isCustom: false,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                  if (_showCustomPrompt) ...[
                    const SizedBox(height: AppSpacing.md),
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.xs),
                      child: AppCard(
                        key: const Key('custom-breed-prompt'),
                        color: AppColors.blueSoft,
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '未找到‘${_query.trim()}’，使用此文字作为自定义品种',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              _customLegalNotice,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: AppColors.inkMuted),
                            ),
                            if (_customError != null) ...[
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                _customError!,
                                key: const Key('custom-breed-error'),
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: AppColors.danger),
                              ),
                            ],
                            const SizedBox(height: AppSpacing.xs),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                key: const Key('use-custom-breed-query'),
                                onPressed: _useQueryAsCustom,
                                child: const Text('使用此文字'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: _buildBreedList(context, groups)),
                        const SizedBox(width: AppSpacing.xxs),
                        SizedBox(
                          width: 36,
                          child: _BreedLetterIndex(
                            letters: _indexLetters,
                            availableLetters: groups.keys.toSet(),
                            activeLetter: _activeLetter,
                            onLetterSelected: (letter) =>
                                _jumpToLetter(letter, groups),
                          ),
                        ),
                      ],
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

  Widget _buildBreedList(
    BuildContext context,
    Map<String, List<PetBreedOption>> groups,
  ) {
    if (groups.isEmpty) {
      return Center(
        child: Text(
          '没有匹配的本地选项',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
        ),
      );
    }

    return Scrollbar(
      controller: _scrollController,
      child: SingleChildScrollView(
        key: const Key('breed-options-list'),
        controller: _scrollController,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.only(right: AppSpacing.xs),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final letter in _indexLetters)
              if (groups[letter] case final options?) ...[
                Container(
                  key: _groupKeys[letter],
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.sm,
                    AppSpacing.sm,
                    AppSpacing.sm,
                    AppSpacing.xs,
                  ),
                  child: Text(
                    letter,
                    key: Key('breed-group-label-$letter'),
                    style: Theme.of(
                      context,
                    ).textTheme.titleMedium?.copyWith(color: AppColors.orange),
                  ),
                ),
                for (final option in options) _buildOptionTile(context, option),
              ],
          ],
        ),
      ),
    );
  }

  Widget _buildOptionTile(BuildContext context, PetBreedOption option) {
    final selected = _isSelected(option.displayName);
    final isCustomAction =
        option.id.endsWith('-special-custom') ||
        option.id.endsWith('-special-other');
    final secondary = [
      if (option.standardChineseName != option.displayName)
        option.standardChineseName,
      ?option.scientificName,
      if (option.englishName.isNotEmpty) option.englishName,
    ].join(' · ');
    final showLegalStatus =
        option.firstLetter != '#' &&
        option.legalStatus != PetLegalStatus.ordinaryCompanion;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
      child: ListTile(
        key: Key('breed-option-${option.id}'),
        selected: selected,
        selectedTileColor: AppColors.orangeSoft,
        tileColor: AppColors.warmSurface,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.medium),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xxs,
        ),
        title: Text(
          option.displayName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: secondary.isEmpty && !showLegalStatus
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (secondary.isNotEmpty)
                    Text(
                      secondary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  if (showLegalStatus)
                    Text(
                      option.legalStatus.label,
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: AppColors.orange),
                    ),
                ],
              ),
        trailing: selected
            ? const Icon(Icons.check_circle_rounded, color: AppColors.orange)
            : isCustomAction
            ? const Icon(Icons.edit_outlined)
            : const Icon(Icons.chevron_right_rounded),
        onTap: isCustomAction
            ? _openCustomDialog
            : () => _completeSelection(
                PetBreedSelection(name: option.displayName, isCustom: false),
              ),
      ),
    );
  }

  void _onQueryChanged(String value) {
    setState(() {
      _query = value;
      _customError = null;
      _activeLetter = _firstAvailableLetter(_groupedOptions);
    });
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _jumpToLetter(String letter, Map<String, List<PetBreedOption>> groups) {
    if (!groups.containsKey(letter)) {
      return;
    }
    setState(() => _activeLetter = letter);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final groupContext = _groupKeys[letter]?.currentContext;
      if (groupContext == null) {
        return;
      }
      Scrollable.ensureVisible(
        groupContext,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        alignment: 0,
      );
    });
  }

  void _useQueryAsCustom() {
    final error = validateCustomBreedName(_query);
    if (error != null) {
      setState(() => _customError = error);
      return;
    }
    _completeSelection(PetBreedSelection(name: _query.trim(), isCustom: true));
  }

  Future<void> _openCustomDialog() async {
    _searchFocusNode.unfocus();
    final formKey = GlobalKey<FormState>();
    var customValue = _query.trim();
    var isSubmitting = false;
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          void submit() {
            if (isSubmitting || !formKey.currentState!.validate()) {
              return;
            }
            setDialogState(() => isSubmitting = true);
            Navigator.of(dialogContext).pop(customValue.trim());
          }

          return AlertDialog(
            title: Text('自定义${_species.breedFieldLabel}'),
            content: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppLabeledField(
                    label: '自定义名称',
                    child: TextFormField(
                      key: const Key('custom-breed-field'),
                      initialValue: customValue,
                      autofocus: true,
                      maxLength: 40,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(hintText: '只保存到当前宠物资料'),
                      validator: validateCustomBreedName,
                      onChanged: (value) => customValue = value,
                      onFieldSubmitted: (value) {
                        customValue = value;
                        submit();
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _customLegalNotice,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: AppColors.inkMuted),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: isSubmitting
                    ? null
                    : () => Navigator.of(dialogContext).pop(),
                child: const Text('取消'),
              ),
              FilledButton(
                key: const Key('confirm-custom-breed'),
                onPressed: isSubmitting ? null : submit,
                child: const Text('使用'),
              ),
            ],
          );
        },
      ),
    );
    if (result != null && mounted) {
      _completeSelection(PetBreedSelection(name: result, isCustom: true));
    }
  }

  void _completeSelection(PetBreedSelection selection) {
    if (_isCompleting) {
      return;
    }
    final name = selection.name.trim();
    if (name.isEmpty) {
      return;
    }
    _isCompleting = true;
    FocusManager.instance.primaryFocus?.unfocus();
    context.pop(PetBreedSelection(name: name, isCustom: selection.isCustom));
  }

  void _cancel() {
    FocusManager.instance.primaryFocus?.unfocus();
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/pets/add?species=${_species.code}');
    }
  }

  bool _isSelected(String value) {
    return normalizeBreedSearch(widget.initialSelection?.name ?? '') ==
        normalizeBreedSearch(value);
  }

  String _legalNotice(bool hasApprovedRegularOptions) {
    if (!hasApprovedRegularOptions) {
      return '当前不提供普通建档，请咨询所在地主管部门。你仍可使用“其他／自定义”，但系统不会认定其合法状态。';
    }
    if (_species == PetSpecies.dog) {
      return '犬种仅用于资料分类；当地禁养范围、登记、体型和活动规定可能不同，请以所在地现行规定为准。';
    }
    return '当前列表仅为第一版审核白名单，不代表在所有地区均可饲养；动物来源、检疫和所在地规定仍需用户核验。';
  }

  static int _letterOrder(String letter) {
    final index = _indexLetters.indexOf(letter);
    return index < 0 ? _indexLetters.length : index;
  }

  static String? _firstAvailableLetter(
    Map<String, List<PetBreedOption>> groups,
  ) {
    for (final letter in _indexLetters) {
      if (groups.containsKey(letter)) {
        return letter;
      }
    }
    return null;
  }
}

class _BreedLetterIndex extends StatelessWidget {
  const _BreedLetterIndex({
    required this.letters,
    required this.availableLetters,
    required this.activeLetter,
    required this.onLetterSelected,
  });

  final List<String> letters;
  final Set<String> availableLetters;
  final String? activeLetter;
  final ValueChanged<String> onLetterSelected;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        void selectFromPosition(Offset position) {
          if (constraints.maxHeight <= 0) {
            return;
          }
          final rawIndex =
              (position.dy / constraints.maxHeight * letters.length).floor();
          final index = rawIndex.clamp(0, letters.length - 1);
          final letter = letters[index];
          if (availableLetters.contains(letter)) {
            onLetterSelected(letter);
          }
        }

        return GestureDetector(
          key: const Key('breed-letter-index'),
          behavior: HitTestBehavior.opaque,
          onTapDown: (details) => selectFromPosition(details.localPosition),
          onVerticalDragStart: (details) =>
              selectFromPosition(details.localPosition),
          onVerticalDragUpdate: (details) =>
              selectFromPosition(details.localPosition),
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.warmSurface,
              borderRadius: AppRadius.pill,
            ),
            child: Column(
              children: [
                for (final letter in letters)
                  Expanded(
                    child: Semantics(
                      button: true,
                      enabled: availableLetters.contains(letter),
                      selected: activeLetter == letter,
                      label: '跳转到 $letter 分组',
                      onTap: availableLetters.contains(letter)
                          ? () => onLetterSelected(letter)
                          : null,
                      child: InkWell(
                        key: Key(
                          activeLetter == letter
                              ? 'breed-index-active-$letter'
                              : 'breed-index-$letter',
                        ),
                        borderRadius: AppRadius.pill,
                        onTap: availableLetters.contains(letter)
                            ? () => onLetterSelected(letter)
                            : null,
                        child: Center(
                          child: AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 120),
                            style: Theme.of(context).textTheme.labelSmall!
                                .copyWith(
                                  color: availableLetters.contains(letter)
                                      ? activeLetter == letter
                                            ? AppColors.orange
                                            : AppColors.inkMuted
                                      : AppColors.outline,
                                  fontWeight: activeLetter == letter
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                            child: Text(letter),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
