import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/app_failure.dart';
import '../../../auth/data/models/auth_models.dart';
import '../../../auth/presentation/providers/session_provider.dart';
import '../../../../core/network/dio_factory.dart';
import '../../data/models/crop_models.dart';
import '../../data/photo_picker_service.dart';
import '../../data/repositories/crop_repository.dart';
import '../../data/repositories/fake_crop_repository.dart';
import '../../data/repositories/http_crop_repository.dart';

final cropRepositoryProvider = Provider<CropRepository>((ref) {
  // Recreate on session identity changes so _photoCache never crosses accounts.
  ref.watch(activeUserProvider);
  final config = ref.watch(appConfigProvider);
  return config.useMocks
      ? FakeCropRepository(now: ref.watch(clockProvider))
      : HttpCropRepository(ref.watch(cropDioProvider));
});

final photoPickerServiceProvider = Provider<PhotoPickerService>(
  (ref) => PlatformPhotoPickerService(),
);

final adminAreasProvider = FutureProvider<List<LookupItem>>((ref) async {
  final page = await ref
      .watch(cropRepositoryProvider)
      .listAdminAreas(limit: 100);
  return page.items;
});

final assignedLocationsProvider = FutureProvider<List<AssignedLocation>>((
  ref,
) async {
  if (ref.watch(activeUserProvider) == null) return [];
  return ref.watch(cropRepositoryProvider).listAssignedLocations();
});

final cropsProvider = FutureProvider<List<LookupItem>>((ref) async {
  final repo = ref.watch(cropRepositoryProvider);
  final items = <LookupItem>[];
  String? cursor;
  do {
    final page = await repo.listCrops(cursor: cursor, limit: 100);
    items.addAll(page.items);
    cursor = page.nextCursor;
  } while (cursor != null && cursor.isNotEmpty);
  return items;
});

final farmerCasesProvider =
    AsyncNotifierProvider<FarmerCasesController, List<CropCase>>(
      FarmerCasesController.new,
    );

class FarmerCasesController extends AsyncNotifier<List<CropCase>> {
  static const pageSize = 20;

  String? _nextCursor;
  int _generation = 0;

  /// True while the server has more cases after the loaded ones.
  bool get hasMore => _nextCursor != null && _nextCursor!.isNotEmpty;

  @override
  Future<List<CropCase>> build() async {
    _generation++;
    _nextCursor = null;
    if (ref.watch(activeUserProvider)?.role != UserRole.farmer) return [];
    final page = await ref
        .watch(cropRepositoryProvider)
        .listCases(limit: pageSize);
    _nextCursor = page.nextCursor;
    return page.items;
  }

  /// Appends the next page. Throws on failure and keeps the loaded cases.
  /// A refresh or sign-out while loading drops the late page.
  Future<void> loadMore() async {
    final current = state.asData?.value;
    final cursor = _nextCursor;
    if (current == null || !hasMore) return;
    final generation = _generation;
    final page = await ref
        .read(cropRepositoryProvider)
        .listCases(cursor: cursor, limit: pageSize);
    if (generation != _generation) return;
    final seen = {for (final c in current) c.id};
    _nextCursor = page.nextCursor;
    state = AsyncData([
      ...current,
      for (final c in page.items)
        if (!seen.contains(c.id)) c,
    ]);
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  void removeCase(String caseId) {
    final current = state.asData?.value;
    if (current == null) return;
    state = AsyncData([
      for (final c in current)
        if (c.id != caseId) c,
    ]);
  }

  void upsertCase(CropCase updated) {
    final current = state.asData?.value;
    if (current == null) return;
    final idx = current.indexWhere((c) => c.id == updated.id);
    if (idx >= 0) {
      final next = [...current];
      next[idx] = updated;
      state = AsyncData(next);
    } else {
      state = AsyncData([updated, ...current]);
    }
  }
}

final caseDetailProvider = FutureProvider.family<CropCase, String>((
  ref,
  caseId,
) async {
  if (ref.watch(activeUserProvider)?.role != UserRole.farmer) {
    throw const AppFailure(FailureKind.unauthorized);
  }
  return ref.watch(cropRepositoryProvider).getCase(caseId);
});

final casePhotoProvider =
    FutureProvider.family<Uint8List?, ({String caseId, String photoId})>((
      ref,
      args,
    ) async {
      if (ref.watch(activeUserProvider) == null) return null;
      return ref
          .watch(cropRepositoryProvider)
          .fetchPhotoBytes(args.caseId, args.photoId);
    });

enum NewReportStep { idle, savingCase, uploadingPhoto, checkingSaved, saved }

class NewReportState {
  const NewReportState({
    required this.caseId,
    required this.photoKey,
    this.regionId,
    this.zoneId,
    this.woredaId,
    this.cropId,
    this.photo,
    this.symptoms = '',
    this.step = NewReportStep.idle,
    this.savedCase,
    this.failure,
    this.photoError,
  });

  final String caseId;
  final String photoKey;
  final String? regionId;
  final String? zoneId;
  final String? woredaId;
  final String? cropId;
  final PhotoSelection? photo;
  final String symptoms;
  final NewReportStep step;
  final CropCase? savedCase;
  final AppFailure? failure;
  final String? photoError;

  bool get isSubmitting =>
      step == NewReportStep.savingCase ||
      step == NewReportStep.uploadingPhoto ||
      step == NewReportStep.checkingSaved;

  bool get hasEdits =>
      cropId != null || photo != null || symptoms.trim().isNotEmpty;

  bool get photoStillPending =>
      savedCase != null &&
      savedCase!.photoId == null &&
      step == NewReportStep.idle;

  NewReportState copyWith({
    String? caseId,
    String? photoKey,
    String? regionId,
    bool clearRegion = false,
    String? zoneId,
    bool clearZone = false,
    String? woredaId,
    bool clearWoreda = false,
    String? cropId,
    PhotoSelection? photo,
    bool clearPhoto = false,
    String? symptoms,
    NewReportStep? step,
    CropCase? savedCase,
    AppFailure? failure,
    bool clearFailure = false,
    String? photoError,
    bool clearPhotoError = false,
  }) => NewReportState(
    caseId: caseId ?? this.caseId,
    photoKey: photoKey ?? this.photoKey,
    regionId: clearRegion ? null : (regionId ?? this.regionId),
    zoneId: clearZone ? null : (zoneId ?? this.zoneId),
    woredaId: clearWoreda ? null : (woredaId ?? this.woredaId),
    cropId: cropId ?? this.cropId,
    photo: clearPhoto ? null : (photo ?? this.photo),
    symptoms: symptoms ?? this.symptoms,
    step: step ?? this.step,
    savedCase: savedCase ?? this.savedCase,
    failure: clearFailure ? null : (failure ?? this.failure),
    photoError: clearPhotoError ? null : (photoError ?? this.photoError),
  );
}

final newReportProvider = NotifierProvider<NewReportController, NewReportState>(
  NewReportController.new,
);

class NewReportController extends Notifier<NewReportState> {
  static const _uuid = Uuid();

  CropRepository get _repo => ref.read(cropRepositoryProvider);

  @override
  NewReportState build() {
    ref.watch(activeUserProvider);
    return NewReportState(caseId: _uuid.v4(), photoKey: _uuid.v4());
  }

  void reset() {
    state = NewReportState(caseId: _uuid.v4(), photoKey: _uuid.v4());
  }

  void syncAssignedLocations(List<AssignedLocation> locations) {
    if (locations.isEmpty) return;
    final current = locations.cast<AssignedLocation?>().firstWhere(
      (loc) => loc!.woredaId == state.woredaId,
      orElse: () => null,
    );
    final selected = current ?? locations.first;
    if (state.regionId == selected.regionId &&
        state.zoneId == selected.zoneId &&
        state.woredaId == selected.woredaId) {
      return;
    }
    state = state.copyWith(
      regionId: selected.regionId,
      zoneId: selected.zoneId,
      woredaId: selected.woredaId,
      clearFailure: true,
    );
  }

  void selectRegion(String regionId, List<AssignedLocation> locations) {
    final matching = locations.where((l) => l.regionId == regionId).toList();
    final first = matching.isNotEmpty ? matching.first : null;
    state = state.copyWith(
      regionId: regionId,
      zoneId: first?.zoneId,
      clearZone: first?.zoneId == null,
      woredaId: first?.woredaId,
      clearWoreda: first == null,
      clearFailure: true,
    );
  }

  void selectZone(String zoneId, List<AssignedLocation> locations) {
    final matching = locations.where((l) => l.zoneId == zoneId).toList();
    final first = matching.isNotEmpty ? matching.first : null;
    state = state.copyWith(
      zoneId: zoneId,
      woredaId: first?.woredaId,
      clearWoreda: first == null,
      clearFailure: true,
    );
  }

  void setWoreda(String id) {
    state = state.copyWith(woredaId: id, clearFailure: true);
  }

  void setCrop(String id) {
    state = state.copyWith(cropId: id, clearFailure: true);
  }

  void setSymptoms(String value) {
    state = state.copyWith(symptoms: value, clearFailure: true);
  }

  void setPhoto(PhotoSelection photo) {
    state = state.copyWith(
      photo: photo,
      clearPhotoError: true,
      clearFailure: true,
    );
  }

  void setPhotoError(String message) {
    state = state.copyWith(photoError: message);
  }

  void removePhoto() {
    state = state.copyWith(clearPhoto: true, clearPhotoError: true);
  }

  /// Saves case first (PUT), then uploads photo (POST with Idempotency-Key).
  /// Returns the resulting [CropCase] on success or null on failure.
  Future<CropCase?> submit() async {
    final submission = ref;
    final woredaId = state.woredaId;
    final cropId = state.cropId;
    final photo = state.photo;
    if (woredaId == null || cropId == null || photo == null) {
      return null;
    }

    state = state.copyWith(step: NewReportStep.savingCase, clearFailure: true);

    CropCase? currentCase = state.savedCase;
    if (currentCase == null) {
      try {
        currentCase = await _repo.createCase(
          CaseInput(
            cropId: cropId,
            symptoms: state.symptoms.trim(),
            woredaId: woredaId,
          ),
          idempotencyKey: state.caseId,
        );
        if (!submission.mounted) return null;
        state = state.copyWith(savedCase: currentCase);
        ref.read(farmerCasesProvider.notifier).upsertCase(currentCase);
      } on AppFailure catch (e) {
        if (!submission.mounted) return null;
        state = state.copyWith(step: NewReportStep.idle, failure: e);
        return null;
      }
    }

    state = state.copyWith(step: NewReportStep.uploadingPhoto);
    try {
      final uploaded = await _repo.uploadPhoto(
        currentCase.id,
        photo,
        state.photoKey,
      );
      if (!submission.mounted) return null;
      state = state.copyWith(step: NewReportStep.saved, savedCase: uploaded);
      ref.read(farmerCasesProvider.notifier).upsertCase(uploaded);
      return uploaded;
    } on AppFailure catch (e) {
      if (!submission.mounted) return null;
      if (e.kind == FailureKind.unavailable || e.kind == FailureKind.conflict) {
        final reconciled = await _tryReconcileCase(currentCase.id);
        if (!submission.mounted) return null;
        if (reconciled != null && reconciled.photoId != null) {
          state = state.copyWith(
            step: NewReportStep.saved,
            savedCase: reconciled,
          );
          ref.read(farmerCasesProvider.notifier).upsertCase(reconciled);
          return reconciled;
        }
      }
      state = state.copyWith(step: NewReportStep.idle, failure: e);
      return null;
    }
  }

  Future<CropCase?> _tryReconcileCase(String caseId) async {
    state = state.copyWith(step: NewReportStep.checkingSaved);
    try {
      return await _repo.getCase(caseId);
    } on Object {
      return null;
    }
  }
}
