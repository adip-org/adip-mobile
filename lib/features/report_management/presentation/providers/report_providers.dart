import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/app_failure.dart';
import '../../../../core/network/dio_factory.dart';
import '../../../auth/data/models/auth_models.dart';
import '../../../auth/presentation/providers/session_provider.dart';
import '../../data/models/report_models.dart';
import '../../data/platform/android_report_file_sharer.dart';
import '../../data/repositories/fake_report_repository.dart';
import '../../data/repositories/http_report_repository.dart';
import '../../data/repositories/report_repository.dart';

final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  ref.watch(activeUserProvider);
  final config = ref.watch(appConfigProvider);
  return config.useMocks
      ? FakeReportRepository(now: ref.watch(clockProvider))
      : HttpReportRepository(ref.watch(reportDioProvider));
});

final reportFileSharerProvider = Provider<ReportFileSharer>(
  (ref) => PlatformReportFileSharer(),
);

final reportFilterProvider =
    NotifierProvider<ReportFilterController, ReportFilter>(
      ReportFilterController.new,
    );

class ReportFilterController extends Notifier<ReportFilter> {
  @override
  ReportFilter build() {
    final clock = ref.watch(clockProvider);
    ref.listen<AuthUser?>(activeUserProvider, (prev, next) {
      if (prev?.id != next?.id) {
        ref.read(reportFileSharerProvider).clearCachedReports().ignore();
        state = ReportFilter.defaultLast30Days(clock());
      }
    });
    return ReportFilter.defaultLast30Days(clock());
  }

  void apply(ReportFilter next) {
    state = next;
  }

  void reset() {
    state = ReportFilter.defaultLast30Days(ref.read(clockProvider)());
  }
}

/// Independent 30-day summary feed for E01 Expert Home integration readiness.
final expertHomeSummaryProvider = FutureProvider<ReportSummary>((ref) async {
  if (ref.watch(activeUserProvider)?.role != UserRole.extensionWorker) {
    return const ReportSummary(
      pending: 0,
      answered: 0,
      averageReplySeconds: null,
    );
  }
  final repo = ref.watch(reportRepositoryProvider);
  final filter = ReportFilter.defaultLast30Days(ref.watch(clockProvider)());
  return repo.getSummary(filter);
});

class ReportDashboardData {
  const ReportDashboardData({
    required this.filter,
    required this.summary,
    required this.rows,
    required this.nextCursor,
    required this.cropBreakdown,
    this.isLoadingMore = false,
    this.loadMoreFailure,
  });

  final ReportFilter filter;
  final ReportSummary summary;
  final List<ReportRow> rows;
  final String? nextCursor;
  final List<CropCaseBreakdown> cropBreakdown;
  final bool isLoadingMore;
  final AppFailure? loadMoreFailure;

  ReportDashboardData copyWith({
    ReportSummary? summary,
    List<ReportRow>? rows,
    String? nextCursor,
    bool clearNextCursor = false,
    List<CropCaseBreakdown>? cropBreakdown,
    bool? isLoadingMore,
    AppFailure? loadMoreFailure,
    bool clearLoadMoreFailure = false,
  }) => ReportDashboardData(
    filter: filter,
    summary: summary ?? this.summary,
    rows: rows ?? this.rows,
    nextCursor: clearNextCursor ? null : (nextCursor ?? this.nextCursor),
    cropBreakdown: cropBreakdown ?? this.cropBreakdown,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    loadMoreFailure: clearLoadMoreFailure
        ? null
        : (loadMoreFailure ?? this.loadMoreFailure),
  );
}

final reportDashboardProvider =
    AsyncNotifierProvider<ReportDashboardController, ReportDashboardData>(
      ReportDashboardController.new,
    );

class ReportDashboardController extends AsyncNotifier<ReportDashboardData> {
  int _generation = 0;

  @override
  Future<ReportDashboardData> build() async {
    final user = ref.watch(activeUserProvider);
    final filter = ref.watch(reportFilterProvider);
    final repo = ref.watch(reportRepositoryProvider);
    final gen = ++_generation;
    if (user?.role != UserRole.extensionWorker) {
      return ReportDashboardData(
        filter: filter,
        summary: const ReportSummary(
          pending: 0,
          answered: 0,
          averageReplySeconds: null,
        ),
        rows: const [],
        nextCursor: null,
        cropBreakdown: const [],
      );
    }
    return _fetch(repo, filter, gen);
  }

  Future<ReportDashboardData> _fetch(
    ReportRepository repo,
    ReportFilter filter,
    int gen,
  ) async {
    if (!filter.isValid) {
      throw const AppFailure(
        FailureKind.validation,
        fieldErrors: {
          'to': ['End date cannot be earlier than start date.'],
        },
      );
    }
    final results = await Future.wait<Object>([
      repo.getSummary(filter),
      repo.listCases(filter, limit: 50),
    ]);
    final summary = results[0] as ReportSummary;
    final page = results[1] as ReportRowPage;
    if (gen != _generation) {
      return ReportDashboardData(
        filter: filter,
        summary: const ReportSummary(
          pending: 0,
          answered: 0,
          averageReplySeconds: null,
        ),
        rows: const [],
        nextCursor: null,
        cropBreakdown: const [],
      );
    }

    return ReportDashboardData(
      filter: filter,
      summary: summary,
      rows: page.items,
      nextCursor: page.nextCursor,
      cropBreakdown: buildCropBreakdown(page.items),
    );
  }

  Future<void> refresh() async {
    final filter = ref.read(reportFilterProvider);
    final repo = ref.read(reportRepositoryProvider);
    final gen = ++_generation;
    state = const AsyncLoading();
    final nextState = await AsyncValue.guard(() => _fetch(repo, filter, gen));
    if (gen == _generation) {
      state = nextState;
    }
  }

  Future<void> loadMore() async {
    final current = state.asData?.value;
    if (current == null ||
        current.isLoadingMore ||
        current.nextCursor == null) {
      return;
    }
    final gen = _generation;
    final repo = ref.read(reportRepositoryProvider);
    state = AsyncData(
      current.copyWith(isLoadingMore: true, clearLoadMoreFailure: true),
    );
    try {
      final page = await repo.listCases(
        current.filter,
        cursor: current.nextCursor,
        limit: 50,
      );
      if (gen != _generation) return;
      final merged = [...current.rows, ...page.items];
      state = AsyncData(
        current.copyWith(
          rows: merged,
          nextCursor: page.nextCursor,
          clearNextCursor: page.nextCursor == null,
          cropBreakdown: buildCropBreakdown(merged),
          isLoadingMore: false,
        ),
      );
    } on AppFailure catch (f) {
      if (gen != _generation) return;
      state = AsyncData(
        current.copyWith(isLoadingMore: false, loadMoreFailure: f),
      );
    }
  }
}

class ReportExportState {
  const ReportExportState({
    this.isExporting = false,
    this.isSharing = false,
    this.failure,
    this.lastFile,
    this.savedPath,
  });

  final bool isExporting;
  final bool isSharing;
  final AppFailure? failure;
  final ReportExportFile? lastFile;
  final String? savedPath;

  ReportExportState copyWith({
    bool? isExporting,
    bool? isSharing,
    AppFailure? failure,
    bool clearFailure = false,
    ReportExportFile? lastFile,
    String? savedPath,
    bool clearSavedPath = false,
  }) => ReportExportState(
    isExporting: isExporting ?? this.isExporting,
    isSharing: isSharing ?? this.isSharing,
    failure: clearFailure ? null : (failure ?? this.failure),
    lastFile: lastFile ?? this.lastFile,
    savedPath: clearSavedPath ? null : (savedPath ?? this.savedPath),
  );
}

final reportExportProvider =
    NotifierProvider<ReportExportController, ReportExportState>(
      ReportExportController.new,
    );

class ReportExportController extends Notifier<ReportExportState> {
  @override
  ReportExportState build() {
    ref.watch(activeUserProvider);
    return const ReportExportState();
  }

  Future<ReportExportFile?> downloadExport(ReportFilter filter) async {
    if (state.isExporting || !filter.isValid) return null;
    final activeRef = ref;
    final userId = ref.read(activeUserProvider)?.id;
    state = state.copyWith(
      isExporting: true,
      clearFailure: true,
      clearSavedPath: true,
    );
    try {
      final file = await ref.read(reportRepositoryProvider).exportExcel(filter);
      if (!activeRef.mounted || ref.read(activeUserProvider)?.id != userId) {
        return null;
      }
      state = state.copyWith(isExporting: false, lastFile: file);
      return file;
    } on AppFailure catch (f) {
      if (!activeRef.mounted || ref.read(activeUserProvider)?.id != userId) {
        return null;
      }
      state = state.copyWith(isExporting: false, failure: f);
      return null;
    }
  }

  Future<String?> shareExport(ReportExportFile file) async {
    if (state.isSharing) return null;
    final activeRef = ref;
    final userId = ref.read(activeUserProvider)?.id;
    state = state.copyWith(isSharing: true, clearFailure: true);
    try {
      final path = await ref.read(reportFileSharerProvider).saveAndShare(file);
      if (!activeRef.mounted || ref.read(activeUserProvider)?.id != userId) {
        return null;
      }
      state = state.copyWith(isSharing: false, savedPath: path);
      return path;
    } on AppFailure catch (f) {
      if (!activeRef.mounted || ref.read(activeUserProvider)?.id != userId) {
        return null;
      }
      state = state.copyWith(isSharing: false, failure: f);
      return null;
    }
  }

  void clearMessages() {
    state = state.copyWith(clearFailure: true, clearSavedPath: true);
  }
}
