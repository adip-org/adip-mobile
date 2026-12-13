import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/app_failure.dart';
import '../../../../core/network/dio_factory.dart';
import '../../data/models/crop_models.dart';
import '../../data/photo_picker_service.dart';
import '../../data/repositories/crop_repository.dart';
import '../../data/repositories/fake_crop_repository.dart';
import '../../data/repositories/http_crop_repository.dart';

final cropRepositoryProvider = Provider<CropRepository>((ref) {
  final config = ref.watch(appConfigProvider);
  return config.useMocks
      ? FakeCropRepository()
      : HttpCropRepository(ref.watch(cropDioProvider));
});

final photoPickerServiceProvider = Provider<PhotoPickerService>(
  (ref) => SyntheticPhotoPickerService(),
);

final adminAreasProvider = FutureProvider<List<LookupItem>>((ref) async {
  final page = await ref.watch(cropRepositoryProvider).listAdminAreas(limit: 100);
  return page.items;
});

final cropsProvider = FutureProvider<List<LookupItem>>((ref) async {
  final page = await ref.watch(cropRepositoryProvider).listCrops(limit: 100);
  return page.items;
});

final farmerCasesProvider =
    AsyncNotifierProvider<FarmerCasesController, List<CropCase>>(
      FarmerCasesController.new,
    );

class FarmerCasesController extends AsyncNotifier<List<CropCase>> {
  CropRepository get _repo => ref.read(cropRepositoryProvider);

  @override
  Future<List<CropCase>> build() async {
    final page = await _repo.listCases(limit: 50);
    return page.items;
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final page = await _repo.listCases(limit: 50);
      return page.items;
    });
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

final caseDetailProvider =
    FutureProvider.family<CropCase, String>((ref, caseId) async {
      return ref.watch(cropRepositoryProvider).getCase(caseId);
    });

final casePhotoProvider = FutureProvider.family<
  Uint8List?,
  ({String caseId, String photoId})
>((ref, args) async {
  return ref
      .watch(cropRepositoryProvider)
      .fetchPhotoBytes(args.caseId, args.photoId);
});

enum NewReportStep { idle, savingCase, uploadingPhoto, checkingSaved, saved }

class NewReportState {
  const NewReportState({
    required this.caseId,
    required this.photoKey,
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
      savedCase != null && savedCase!.photoId == null && step == NewReportStep.idle;

  NewReportState copyWith({
    String? caseId,
    String? photoKey,
    String? woredaId,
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
    woredaId: woredaId ?? this.woredaId,
    cropId: cropId ?? this.cropId,
    photo: clearPhoto ? null : (photo ?? this.photo),
    symptoms: symptoms ?? this.symptoms,
    step: step ?? this.step,
    savedCase: savedCase ?? this.savedCase,
    failure: clearFailure ? null : (failure ?? this.failure),
    photoError: clearPhotoError ? null : (photoError ?? this.photoError),
  );
}

final newReportProvider =
    NotifierProvider<NewReportController, NewReportState>(
      NewReportController.new,
    );

class NewReportController extends Notifier<NewReportState> {
  static const _uuid = Uuid();

  CropRepository get _repo => ref.read(cropRepositoryProvider);

  @override
  NewReportState build() {
    return NewReportState(caseId: _uuid.v4(), photoKey: _uuid.v4());
  }

  void reset() {
    state = NewReportState(caseId: _uuid.v4(), photoKey: _uuid.v4());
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
    final woredaId = state.woredaId;
    final cropId = state.cropId;
    final photo = state.photo;
    if (woredaId == null ||
        cropId == null ||
        photo == null ||
        state.symptoms.trim().isEmpty) {
      return null;
    }

    state = state.copyWith(
      step: NewReportStep.savingCase,
      clearFailure: true,
    );

    CropCase? currentCase = state.savedCase;
    if (currentCase == null) {
      try {
        currentCase = await _repo.saveCase(
          state.caseId,
          CaseInput(
            cropId: cropId,
            symptoms: state.symptoms.trim(),
            woredaId: woredaId,
          ),
        );
        state = state.copyWith(savedCase: currentCase);
        ref.read(farmerCasesProvider.notifier).upsertCase(currentCase);
      } on AppFailure catch (e) {
        if (e.kind == FailureKind.unavailable || e.kind == FailureKind.conflict) {
          final reconciled = await _tryReconcileCase(state.caseId);
          if (reconciled != null) {
            currentCase = reconciled;
            state = state.copyWith(savedCase: reconciled);
          } else {
            state = state.copyWith(step: NewReportStep.idle, failure: e);
            return null;
          }
        } else {
          state = state.copyWith(step: NewReportStep.idle, failure: e);
          return null;
        }
      }
    }

    state = state.copyWith(step: NewReportStep.uploadingPhoto);
    try {
      final uploaded = await _repo.uploadPhoto(
        currentCase.id,
        photo,
        state.photoKey,
      );
      state = state.copyWith(step: NewReportStep.saved, savedCase: uploaded);
      ref.read(farmerCasesProvider.notifier).upsertCase(uploaded);
      return uploaded;
    } on AppFailure catch (e) {
      if (e.kind == FailureKind.unavailable || e.kind == FailureKind.conflict) {
        final reconciled = await _tryReconcileCase(currentCase.id);
        if (reconciled != null && reconciled.photoId != null) {
          state = state.copyWith(step: NewReportStep.saved, savedCase: reconciled);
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
