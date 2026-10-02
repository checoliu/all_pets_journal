import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import 'app_labeled_field.dart';

Future<TimeOfDay?> showAppTimePicker({
  required BuildContext context,
  required TimeOfDay initialTime,
  required String title,
}) {
  FocusScope.of(context).unfocus();
  return showModalBottomSheet<TimeOfDay>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.28),
    builder: (context) =>
        _AppTimePickerSheet(initialTime: initialTime, title: title),
  );
}

class _AppTimePickerSheet extends StatefulWidget {
  const _AppTimePickerSheet({required this.initialTime, required this.title});

  final TimeOfDay initialTime;
  final String title;

  @override
  State<_AppTimePickerSheet> createState() => _AppTimePickerSheetState();
}

class _AppTimePickerSheetState extends State<_AppTimePickerSheet> {
  late DateTime _wheelValue;
  late final TextEditingController _manualController;
  final FocusNode _manualFocusNode = FocusNode();
  bool _manualMode = false;
  String? _manualError;

  @override
  void initState() {
    super.initState();
    _wheelValue = DateTime(
      2000,
      1,
      1,
      widget.initialTime.hour,
      widget.initialTime.minute,
    );
    _manualController = TextEditingController(text: _formatted(_wheelValue));
  }

  @override
  void dispose() {
    _manualController.dispose();
    _manualFocusNode.dispose();
    super.dispose();
  }

  void _toggleMode() {
    FocusScope.of(context).unfocus();
    setState(() {
      _manualMode = !_manualMode;
      _manualError = null;
      _manualController.text = _formatted(_wheelValue);
    });
    if (_manualMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _manualFocusNode.requestFocus();
      });
    }
  }

  void _confirm() {
    var value = _wheelValue;
    if (_manualMode) {
      final match = RegExp(
        r'^(\d{1,2}):(\d{2})$',
      ).firstMatch(_manualController.text.trim());
      final hour = int.tryParse(match?.group(1) ?? '');
      final minute = int.tryParse(match?.group(2) ?? '');
      if (hour == null || minute == null || hour > 23 || minute > 59) {
        setState(() => _manualError = '请输入 00:00–23:59 之间的时间');
        return;
      }
      value = DateTime(2000, 1, 1, hour, minute);
    }
    FocusScope.of(context).unfocus();
    Navigator.of(
      context,
    ).pop(TimeOfDay(hour: value.hour, minute: value.minute));
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.sm,
        0,
        AppSpacing.sm,
        AppSpacing.sm + bottomInset,
      ),
      child: Material(
        key: const Key('app-time-picker-sheet'),
        color: AppColors.warmSurface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(28),
          bottom: Radius.circular(22),
        ),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.title,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      key: const Key('app-time-picker-close'),
                      tooltip: '取消',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 160),
                  child: _manualMode
                      ? AppLabeledField(
                          label: '24 小时制时间',
                          child: TextField(
                            key: const Key('app-time-manual-field'),
                            controller: _manualController,
                            focusNode: _manualFocusNode,
                            keyboardType: TextInputType.datetime,
                            textInputAction: TextInputAction.done,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[0-9:]'),
                              ),
                              LengthLimitingTextInputFormatter(5),
                            ],
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineMedium,
                            onSubmitted: (_) => _confirm(),
                            decoration: InputDecoration(
                              hintText: '08:30',
                              errorText: _manualError,
                            ),
                          ),
                        )
                      : SizedBox(
                          key: const Key('app-time-wheel'),
                          height: 210,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              DecoratedBox(
                                key: const Key(
                                  'app-time-picker-selection-band',
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.cream.withValues(
                                    alpha: 0.78,
                                  ),
                                  border: Border.all(
                                    color: AppColors.orange.withValues(
                                      alpha: 0.14,
                                    ),
                                  ),
                                  borderRadius: AppRadius.large,
                                ),
                                child: const SizedBox(height: 44, width: 214),
                              ),
                              CupertinoDatePicker(
                                mode: CupertinoDatePickerMode.time,
                                use24hFormat: true,
                                minuteInterval: 1,
                                initialDateTime: _wheelValue,
                                selectionOverlayBuilder:
                                    (
                                      context, {
                                      required selectedIndex,
                                      required columnCount,
                                    }) => null,
                                onDateTimeChanged: (value) {
                                  _wheelValue = value;
                                  _manualController.text = _formatted(value);
                                },
                              ),
                            ],
                          ),
                        ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    TextButton.icon(
                      key: const Key('app-time-manual-toggle'),
                      onPressed: _toggleMode,
                      icon: Icon(
                        _manualMode
                            ? Icons.swap_vert_rounded
                            : Icons.keyboard_alt_outlined,
                      ),
                      label: Text(_manualMode ? '轮盘选择' : '键盘输入'),
                    ),
                    const Spacer(),
                    TextButton(
                      key: const Key('app-time-picker-cancel'),
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('取消'),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    FilledButton(
                      key: const Key('app-time-picker-confirm'),
                      onPressed: _confirm,
                      child: const Text('确定'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _formatted(DateTime value) =>
    '${value.hour.toString().padLeft(2, '0')}:'
    '${value.minute.toString().padLeft(2, '0')}';
