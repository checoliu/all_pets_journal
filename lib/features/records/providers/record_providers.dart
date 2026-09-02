import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/app_time_picker.dart';
import '../../../models/pet_record.dart';
import '../../../models/pet_record_media.dart';
import '../../../models/weight_unit.dart';
import '../../../core/persistence/mappers/pet_record_row_mapper.dart';
import '../../../core/persistence/persistence_providers.dart';
import '../../pets/media/pending_pet_photo.dart';
import '../data/drift_record_media_repository.dart';
import '../data/drift_record_repository.dart';
import '../data/record_media_repository.dart';
import '../data/record_repository.dart';
import '../services/record_media_service.dart';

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

final recordMediaRepositoryProvider = Provider<RecordMediaRepository>((ref) {
  return DriftRecordMediaRepository(ref.watch(appDatabaseProvider));
});

final recordMediaServiceProvider = Provider<RecordMediaService?>((ref) {
  final repository = ref.watch(recordRepositoryProvider);
  if (repository is! PersistedRecordRepository) return null;
  return RecordMediaService(
    database: ref.watch(appDatabaseProvider),
    recordRepository: repository,
    recordMediaRepository: ref.watch(recordMediaRepositoryProvider),
    mediaAssetRepository: ref.watch(mediaAssetRepositoryProvider),
    mediaStorage: ref.watch(mediaStorageServiceProvider),
    createMediaId: () => ref.read(idGeneratorProvider).next('record-media'),
  );
});

final recordMediaForRecordProvider =
    StreamProvider.family<List<PetRecordMedia>, String>((ref, recordId) {
      return ref.watch(recordMediaRepositoryProvider).watchForRecord(recordId);
    });

final recordMediaBytesProvider = FutureProvider.family<Uint8List?, String>((
  ref,
  mediaId,
) async {
  final asset = await ref.watch(mediaAssetRepositoryProvider).getById(mediaId);
  if (asset == null) return null;
  return ref.watch(mediaStorageServiceProvider).read(asset.localStorageKey);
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
    List<PendingPetPhoto> photos = const [],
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
    if (_repository is PersistedRecordRepository) {
      final service = ref.read(recordMediaServiceProvider);
      if (service == null) {
        throw StateError('记录媒体服务不可用');
      }
      final created = await service.createRecord(
        record: record,
        photos: photos,
      );
      state = _snapshot();
      return created;
    }
    if (photos.isNotEmpty) {
      throw StateError('当前记录仓储不支持照片持久化');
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
