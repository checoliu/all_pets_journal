import '../../../models/media_asset.dart';
import '../../../models/pet.dart';
import '../data/media_asset_repository.dart';
import '../data/pet_repository.dart';
import '../media/media_storage_service.dart';
import '../media/pending_pet_photo.dart';

class PetMediaMutationResult {
  const PetMediaMutationResult({required this.pet, this.cleanupWarning});

  final Pet pet;
  final String? cleanupWarning;
}

class PetMediaService {
  PetMediaService({
    required this.petRepository,
    required this.mediaAssetRepository,
    required this.mediaStorage,
    required this.createMediaId,
    DateTime Function()? clock,
  }) : clock = clock ?? DateTime.now;

  final PetRepository petRepository;
  final MediaAssetRepository mediaAssetRepository;
  final MediaStorageService mediaStorage;
  final String Function() createMediaId;
  final DateTime Function() clock;

  Future<PetMediaMutationResult> createPet({
    required String operationId,
    required Pet pet,
    PendingPetPhoto? photo,
  }) async {
    if (photo == null) {
      final created = await petRepository.createPet(
        operationId: operationId,
        pet: pet.copyWith(clearAvatarMediaId: true),
      );
      return PetMediaMutationResult(pet: created);
    }
    final prepared = await _prepare(photo);
    try {
      final created = await petRepository.createPet(
        operationId: operationId,
        pet: pet.copyWith(avatarMediaId: prepared.asset.id),
      );
      return PetMediaMutationResult(pet: created);
    } on Object {
      await _compensatePrepared(prepared);
      rethrow;
    }
  }

  Future<PetMediaMutationResult> updatePet({
    required String operationId,
    required Pet pet,
    PendingPetPhoto? replacementPhoto,
    bool removePhoto = false,
  }) async {
    if (replacementPhoto != null && removePhoto) {
      throw ArgumentError('不能同时更换和移除宠物照片');
    }
    if (replacementPhoto == null && !removePhoto) {
      final updated = await petRepository.updatePet(
        operationId: operationId,
        pet: pet,
      );
      return PetMediaMutationResult(pet: updated);
    }

    final previousAssetId = pet.avatarMediaId;
    _PreparedMedia? prepared;
    if (replacementPhoto != null) {
      prepared = await _prepare(replacementPhoto);
    }
    Pet updated;
    try {
      updated = await petRepository.updatePet(
        operationId: operationId,
        pet: prepared == null
            ? pet.copyWith(clearAvatarMediaId: true)
            : pet.copyWith(avatarMediaId: prepared.asset.id),
      );
    } on Object {
      if (prepared != null) await _compensatePrepared(prepared);
      rethrow;
    }

    final warning = await _cleanupIfUnreferenced(previousAssetId);
    return PetMediaMutationResult(pet: updated, cleanupWarning: warning);
  }

  Future<_PreparedMedia> _prepare(PendingPetPhoto photo) async {
    final assetId = createMediaId();
    final managed = await mediaStorage.importImage(
      assetId: assetId,
      photo: photo,
    );
    final asset = MediaAsset(
      id: assetId,
      mediaType: MediaType.image,
      localStorageKey: managed.localStorageKey,
      mimeType: photo.mimeType,
      width: photo.width,
      height: photo.height,
      createdAt: clock().toUtc(),
    );
    try {
      await mediaAssetRepository.create(asset);
      return _PreparedMedia(asset);
    } on Object {
      var fileDeleted = false;
      try {
        await mediaStorage.delete(managed.localStorageKey);
        fileDeleted = true;
      } on Object {
        // 文件未确认删除时保留元数据，避免制造不可诊断的孤立文件。
      }
      if (fileDeleted) {
        try {
          await mediaAssetRepository.deleteIfUnreferenced(asset.id);
        } on Object {
          // 原始写入错误优先返回；遗留元数据仍可在后续诊断中识别。
        }
      }
      rethrow;
    }
  }

  Future<void> _compensatePrepared(_PreparedMedia prepared) async {
    try {
      if (await mediaAssetRepository.countPetReferences(prepared.asset.id) !=
          0) {
        return;
      }
    } on Object {
      // 无法确认引用状态时保留文件，不能冒险破坏已经提交的 Pet 头像。
      return;
    }
    try {
      await mediaStorage.delete(prepared.asset.localStorageKey);
    } on Object {
      // 保留 MediaAsset 元数据，避免把未清理文件伪装成已经清理。
      return;
    }
    await mediaAssetRepository.deleteIfUnreferenced(prepared.asset.id);
  }

  Future<String?> _cleanupIfUnreferenced(String? assetId) async {
    if (assetId == null ||
        await mediaAssetRepository.countPetReferences(assetId) != 0) {
      return null;
    }
    final asset = await mediaAssetRepository.getById(assetId);
    if (asset == null) return null;
    try {
      await mediaStorage.delete(asset.localStorageKey);
      await mediaAssetRepository.deleteIfUnreferenced(assetId);
      return null;
    } on Object {
      return '宠物照片已更新，但旧照片的本地副本暂未清理。';
    }
  }
}

class _PreparedMedia {
  const _PreparedMedia(this.asset);

  final MediaAsset asset;
}
