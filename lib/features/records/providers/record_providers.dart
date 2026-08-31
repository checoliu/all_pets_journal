import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/app_time_picker.dart';
import '../../../models/pet_record.dart';
import '../../../models/weight_unit.dart';
import '../../../core/persistence/mappers/pet_record_row_mapper.dart';
import '../../../core/persistence/persistence_providers.dart';
import '../data/drift_record_repository.dart';
import '../data/record_repository.dart';

final recordClockProvider = Provider<DateTime Function()>((ref) {
  return () => DateTime.now().toLocal();
});

typedef RecordDatePicker =
    Future<DateTime?> Function(
      BuildContext context,
      DateTime initialDate,
      DateTime lastDate,
    );

typedef RecordTimePicker =
    Future<TimeOfDay?> Function(BuildContext context, TimeOfDay initialTime);

final recordDatePickerProvider = Provider<RecordDatePicker>((ref) {
  return (context, initialDate, lastDate) => showDatePicker(
    context: context,
    initialDate: initialDate,
    firstDate: DateTime(2000),
    lastDate: lastDate,
    helpText: '选择发生日期',
    cancelText: '取消',
    confirmText: '确定',
  );
});

final recordTimePickerProvider = Provider<RecordTimePicker>((ref) {
  return (context, initialTime) => showAppTimePicker(
    context: context,
    initialTime: initialTime,
    title: '选择发生时间',
  );
});

final recordRepositoryProvider = Provider<RecordRepository>((ref) {
  return DriftRecordRepository(
    ref.watch(appDatabaseProvider),
    const PetRecordRowMapper(),
  );
});

class RecordListNotifier extends Notifier<List<PetRecord>> {
  late RecordRepository _repository;

  @override
  List<PetRecord> build() {
    _repository = ref.watch(recordRepositoryProvider);
    if (_repository case final PersistedRecordRepository persisted) {
      final subscription = persisted.watchAll().listen((records) {
        state = records;
      });
      ref.onDispose(subscription.cancel);
    }
    return _snapshot();
  }

  Future<PetRecord?> create({
    required String operationId,
    required String petId,
    required PetRecordType type,
    required String title,
    required String content,
    required DateTime occurredAt,
    String? customTypeName,
    double? weightValue,
    WeightUnit? weightUnit,
  }) async {
    final cleanOperationId = operationId.trim();
    final cleanTitle = title.trim();
    if (cleanOperationId.isEmpty || cleanTitle.isEmpty) {
      return null;
    }
    final cleanCustomTypeName = customTypeName?.trim();
    if (type == PetRecordType.custom &&
        (cleanCustomTypeName == null ||
            cleanCustomTypeName.isEmpty ||
            cleanCustomTypeName.length > 20)) {
      return null;
    }
    if (type == PetRecordType.weight &&
        (weightValue == null || weightValue <= 0 || weightUnit == null)) {
      return null;
    }
    final id = 'record-local-$cleanOperationId';
    final existing = _repository is PersistedRecordRepository
        ? await (_repository as PersistedRecordRepository).fetchById(id)
        : _repository.getById(id);
    if (existing != null) {
      return existing;
    }
    final record = PetRecord(
      id: id,
      petId: petId,
      type: type,
      title: cleanTitle,
      content: content.trim(),
      occurredAt: occurredAt,
      customTypeName: type == PetRecordType.custom ? cleanCustomTypeName : null,
      valueLabel: type == PetRecordType.weight
          ? '${formatWeightValue(weightValue!)} ${weightUnit!.label}'
          : null,
      weightValue: type == PetRecordType.weight ? weightValue : null,
      weightUnit: type == PetRecordType.weight ? weightUnit : null,
    );
    if (_repository case final PersistedRecordRepository persisted) {
      final created = await persisted.create(record);
      state = _snapshot();
      return created;
    }
    if (!_repository.addIfAbsent(record)) return _repository.getById(id);
    state = _snapshot();
    return record;
  }

  List<PetRecord> _snapshot() => List.unmodifiable(_repository.getAll());
}

String formatWeightValue(double value) {
  if (value == value.roundToDouble()) {
    return value.toStringAsFixed(0);
  }
  return value
      .toStringAsFixed(3)
      .replaceFirst(RegExp(r'0+$'), '')
      .replaceFirst(RegExp(r'\.$'), '');
}

final recordListProvider =
    NotifierProvider<RecordListNotifier, List<PetRecord>>(
      RecordListNotifier.new,
    );

PetRecordType recordTypeFromLabel(String label) {
  for (final type in PetRecordType.values) {
    if (type.label == label) {
      return type;
    }
  }
  return label == '日常' ? PetRecordType.dailyNote : PetRecordType.custom;
}
