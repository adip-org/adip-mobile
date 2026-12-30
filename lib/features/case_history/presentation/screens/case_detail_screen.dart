import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_radius.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../core/image_processing/crop_image_optimizer.dart';
import '../../../../core/network/app_failure.dart';
import '../../../../core/widgets/fw_centered_empty_state.dart';
import '../../../../core/widgets/fw_message_banner.dart';
import '../../../../core/widgets/fw_state_card.dart';
import '../../../../core/widgets/fw_status_pill.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../crop_reporting/data/models/crop_models.dart';
import '../../../crop_reporting/data/photo_picker_service.dart';
import '../../../crop_reporting/presentation/providers/crop_providers.dart';
import '../../../crop_reporting/presentation/widgets/case_photo_image.dart';
import '../../../crop_reporting/presentation/widgets/crop_camera_capture_dialog.dart';
import '../../../crop_reporting/presentation/widgets/case_presentation.dart';
import '../../../crop_reporting/presentation/widgets/zoomable_case_photo.dart';
import '../widgets/ai_result_tips.dart';

enum _DetailTab { overview, aiFeedback, expert }

/// F04 Case detail and preliminary AI / expert reply screen (owner: Henok).
class CaseDetailScreen extends ConsumerStatefulWidget {
  const CaseDetailScreen({super.key, required this.caseId});

  final String caseId;

  @override
  ConsumerState<CaseDetailScreen> createState() => _CaseDetailScreenState();
}

class _CaseDetailScreenState extends ConsumerState<CaseDetailScreen> {
  static const _uuid = Uuid();

  _DetailTab _tab = _DetailTab.overview;
  bool _requestingReview = false;
  String? _referKey;
  AppFailure? _referFailure;
  bool _editDeleteBusy = false;
  AppFailure? _editDeleteFailure;
  bool _sendingPhoto = false;
  bool _photoFailure = false;
  PhotoSelection? _pendingPhoto;
  String? _resubmitKey;
  bool _addingPhoto = false;
  String? _addPhotoKey;
  AppFailure? _addPhotoFailure;
  Timer? _pollTimer;

  int _pollAttempt = 0;

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  void _syncPolling(CropCase? c, {required bool isRefreshing}) {
    final shouldPoll =
        c != null &&
        c.status == CaseStatus.submitted &&
        c.photoId != null &&
        !c.referralPending;
    if (!shouldPoll) {
      _pollTimer?.cancel();
      _pollTimer = null;
      _pollAttempt = 0;
      return;
    }
    if (isRefreshing || (_pollTimer?.isActive ?? false)) return;
    const delays = [2, 3, 5];
    final delaySecs = delays[_pollAttempt.clamp(0, delays.length - 1)];
    _pollAttempt++;
    _pollTimer = Timer(Duration(seconds: delaySecs), () {
      _pollTimer = null;
      if (mounted) {
        ref.invalidate(caseDetailProvider(widget.caseId));
      }
    });
  }

  Future<void> _requestReview(CropCase c) async {
    setState(() {
      _requestingReview = true;
      _referFailure = null;
      _referKey ??= _uuid.v4();
    });
    try {
      final updated = await ref
          .read(cropRepositoryProvider)
          .referCase(c.id, _referKey!);
      ref.read(farmerCasesProvider.notifier).upsertCase(updated);
      ref.invalidate(caseDetailProvider(widget.caseId));
    } on AppFailure catch (e) {
      if (e.kind == FailureKind.conflict || e.kind == FailureKind.unavailable) {
        ref.invalidate(caseDetailProvider(widget.caseId));
      }
      if (mounted) setState(() => _referFailure = e);
    } finally {
      if (mounted) setState(() => _requestingReview = false);
    }
  }

  Future<void> _editSymptoms(CropCase c) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(text: c.symptoms);
    final symptoms = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.f04EditDescription),
        content: TextField(
          controller: controller,
          autofocus: true,
          minLines: 3,
          maxLines: 6,
          maxLength: 2000,
          decoration: InputDecoration(labelText: l10n.f04YourDescription),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: Text(l10n.f04SaveDescription),
          ),
        ],
      ),
    );
    controller.dispose();
    if (symptoms == null || symptoms == c.symptoms.trim() || !mounted) return;
    setState(() {
      _editDeleteBusy = true;
      _editDeleteFailure = null;
    });
    try {
      final updated = await ref
          .read(cropRepositoryProvider)
          .updateSymptoms(c.id, symptoms);
      ref.read(farmerCasesProvider.notifier).upsertCase(updated);
      ref.invalidate(caseDetailProvider(widget.caseId));
    } on AppFailure catch (e) {
      if (e.kind == FailureKind.conflict) {
        ref.invalidate(caseDetailProvider(widget.caseId));
      }
      if (mounted) setState(() => _editDeleteFailure = e);
    } finally {
      if (mounted) setState(() => _editDeleteBusy = false);
    }
  }

  Future<void> _deleteReport(CropCase c) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.f04DeleteTitle),
        content: Text(l10n.f04DeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.f04DeleteConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      _editDeleteBusy = true;
      _editDeleteFailure = null;
    });
    try {
      await ref.read(cropRepositoryProvider).deleteCase(c.id);
      ref.read(farmerCasesProvider.notifier).removeCase(c.id);
      if (mounted) context.go(Routes.cases);
    } on AppFailure catch (e) {
      if (e.kind == FailureKind.conflict) {
        ref.invalidate(caseDetailProvider(widget.caseId));
      }
      if (mounted) {
        setState(() {
          _editDeleteFailure = e;
          _editDeleteBusy = false;
        });
      }
    }
  }

  /// CR-006: pick a replacement photo and send it for a case the worker
  /// marked photo_requested. A failed send keeps the picked photo and its
  /// idempotency key, so retrying never uploads a duplicate.
  Future<void> _sendClearerPhoto(CropCase c) async {
    if (_sendingPhoto) return;
    final l10n = AppLocalizations.of(context);
    var photo = _pendingPhoto;
    if (photo == null) {
      photo = await _pickPhoto(
        title: l10n.f04SendClearerPhoto,
        onError: (_) => _photoFailure = true,
      );
      if (photo == null || !mounted) return;
      _pendingPhoto = photo;
      _resubmitKey = _uuid.v4();
    }
    setState(() {
      _sendingPhoto = true;
      _photoFailure = false;
    });
    try {
      final updated = await ref
          .read(cropRepositoryProvider)
          .uploadPhoto(c.id, photo, _resubmitKey!);
      _pendingPhoto = null;
      _resubmitKey = null;
      ref.read(farmerCasesProvider.notifier).upsertCase(updated);
      ref.invalidate(caseDetailProvider(widget.caseId));
    } on AppFailure catch (e) {
      if (e.kind == FailureKind.conflict) {
        // The case moved on (for example the photo already landed);
        // reload instead of offering the same upload again.
        _pendingPhoto = null;
        _resubmitKey = null;
        ref.invalidate(caseDetailProvider(widget.caseId));
      }
      if (mounted) setState(() => _photoFailure = true);
    } finally {
      if (mounted) setState(() => _sendingPhoto = false);
    }
  }

  /// Shared camera/gallery sheet for CR-006 (clearer photo) and CR-013
  /// (add photo). Returns an optimized, size-checked photo, or null when
  /// the farmer cancels or the photo cannot be used (onError is called).
  Future<PhotoSelection?> _pickPhoto({
    required String title,
    String? subtitle,
    required void Function(AppFailure failure) onError,
  }) async {
    final l10n = AppLocalizations.of(context);
    final source = await showModalBottomSheet<PhotoPickSource>(
      context: context,
      backgroundColor: FwColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: FwRadius.sheetTop),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(FwSpacing.page),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              if (subtitle != null) ...[
                const SizedBox(height: FwSpacing.s1),
                Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
              ],
              const SizedBox(height: FwSpacing.s4),
              FilledButton.icon(
                onPressed: () => Navigator.pop(context, PhotoPickSource.camera),
                icon: const Icon(Icons.photo_camera_outlined),
                label: Text(l10n.f02TakePhoto),
              ),
              const SizedBox(height: FwSpacing.s2),
              OutlinedButton.icon(
                onPressed: () =>
                    Navigator.pop(context, PhotoPickSource.gallery),
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(l10n.f02ChooseGallery),
              ),
              const SizedBox(height: FwSpacing.s2),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.cancel),
              ),
            ],
          ),
        ),
      ),
    );
    if (source == null || !mounted) return null;
    PhotoSelection? picked;
    if (source == PhotoPickSource.camera) {
      picked = await Navigator.of(context).push<PhotoSelection>(
        MaterialPageRoute<PhotoSelection>(
          fullscreenDialog: true,
          builder: (_) => const CropCameraCaptureDialog(),
        ),
      );
    } else {
      try {
        picked = await ref.read(photoPickerServiceProvider).pickPhoto(source);
      } on PhotoPickerUnavailableException {
        if (mounted) {
          setState(() => onError(const AppFailure(FailureKind.unavailable)));
        }
        return null;
      }
    }
    if (picked == null) return null;
    final optimized = await CropImageOptimizer.optimize(picked);
    final mime = PhotoSelection.detectMime(optimized.bytes);
    if (mime == null || optimized.bytes.length > PhotoSelection.maxBytes) {
      if (mounted) {
        setState(() => onError(const AppFailure(FailureKind.validation)));
      }
      return null;
    }
    return PhotoSelection(
      bytes: optimized.bytes,
      fileName: optimized.fileName,
      mimeType: mime,
    );
  }

  /// CR-013: add another photo (up to CropCase.maxPhotos). One idempotency
  /// key per chosen photo, so retrying replays instead of adding it twice.
  Future<void> _addPhoto(CropCase c) async {
    if (_addingPhoto) return;
    final l10n = AppLocalizations.of(context);
    final photo = await _pickPhoto(
      title: l10n.f04AddPhoto,
      subtitle: l10n.f04PhotoCount,
      onError: (failure) => _addPhotoFailure = failure,
    );
    if (photo == null || !mounted) return;
    setState(() {
      _addingPhoto = true;
      _addPhotoFailure = null;
      _addPhotoKey ??= _uuid.v4();
    });
    try {
      final updated = await ref
          .read(cropRepositoryProvider)
          .uploadPhoto(c.id, photo, _addPhotoKey!);
      _addPhotoKey = null;
      ref.read(farmerCasesProvider.notifier).upsertCase(updated);
      ref.invalidate(caseDetailProvider(widget.caseId));
    } on AppFailure catch (e) {
      if (e.kind == FailureKind.conflict) {
        _addPhotoKey = null;
        ref.invalidate(caseDetailProvider(widget.caseId));
      }
      if (mounted) setState(() => _addPhotoFailure = e);
    } finally {
      if (mounted) setState(() => _addingPhoto = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen<AsyncValue<CropCase>>(caseDetailProvider(widget.caseId), (
      _,
      next,
    ) {
      if (next case AsyncData(:final value)) {
        ref.read(farmerCasesProvider.notifier).upsertCase(value);
      }
    });
    final caseAsync = ref.watch(caseDetailProvider(widget.caseId));
    _syncPolling(caseAsync.asData?.value, isRefreshing: caseAsync.isRefreshing);

    return caseAsync.when(
      loading: () => Scaffold(
        backgroundColor: FwColors.mist,
        appBar: AppBar(
          backgroundColor: FwColors.mist,
          leading: BackButton(onPressed: () => _goBack(context)),
        ),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (err, _) {
        final unavailable =
            err is AppFailure &&
            (err.kind == FailureKind.notFound ||
                err.kind == FailureKind.forbidden);
        return Scaffold(
          backgroundColor: FwColors.mist,
          appBar: AppBar(
            backgroundColor: FwColors.mist,
            surfaceTintColor: Colors.transparent,
            leading: BackButton(onPressed: () => _goBack(context)),
          ),
          body: unavailable
              ? FwCenteredEmptyState(
                  icon: const Icon(Icons.warning_amber_rounded),
                  title: l10n.f04UnavailableTitle,
                  body: l10n.f04UnavailableBody,
                  actionLabel: l10n.f04BackToCases,
                  secondaryAction: true,
                  onAction: () => context.go(Routes.cases),
                )
              : Padding(
                  padding: const EdgeInsets.all(FwSpacing.page),
                  child: FwStateCard(
                    title: l10n.f01LoadError,
                    body: l10n.a01ErrorUnavailable,
                    actionLabel: l10n.f01Retry,
                    onAction: () =>
                        ref.invalidate(caseDetailProvider(widget.caseId)),
                    icon: Icons.info_outline,
                    isDanger: true,
                  ),
                ),
        );
      },
      data: (c) => _buildLoaded(context, c, l10n),
    );
  }

  void _goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.cases);
    }
  }

  Widget _buildLoaded(BuildContext context, CropCase c, AppLocalizations l10n) {
    final (statusLabel, tone, showSpinner) = caseStatusDisplay(c, l10n);
    final subtitleParts = [
      formatCaseTimestamp(c.createdAt),
      if (c.woredaName != null) c.woredaName!,
    ];

    final topInset = MediaQuery.viewPaddingOf(context).top;

    return Scaffold(
      backgroundColor: FwColors.mist,
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(caseDetailProvider(widget.caseId).future),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: SizedBox(
                height: 256 + topInset,
                child: ClipRect(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CasePhotoImage(cropCase: c, cacheWidth: 1024),
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 0,
                        height: topInset + 92,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                FwColors.forest.withValues(alpha: 0.72),
                                FwColors.forest.withValues(alpha: 0.42),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                      const Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: 112,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, FwColors.photoScrim],
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          FwSpacing.page,
                          topInset + FwSpacing.s3,
                          FwSpacing.page,
                          FwSpacing.s8 + FwSpacing.s1,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                IconButton(
                                  tooltip: l10n.back,
                                  onPressed: () => _goBack(context),
                                  style: IconButton.styleFrom(
                                    backgroundColor: FwColors.forest.withValues(
                                      alpha: 0.65,
                                    ),
                                    foregroundColor: FwColors.surface,
                                  ),
                                  icon: const Icon(Icons.arrow_back),
                                ),
                                Expanded(
                                  child: Column(
                                    children: [
                                      Text(
                                        '${c.cropName} ${c.shortRef}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              color: FwColors.surface,
                                              shadows: const [
                                                Shadow(
                                                  blurRadius: 6,
                                                  color: FwColors.photoScrim,
                                                  offset: Offset(0, 1),
                                                ),
                                              ],
                                            ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        subtitleParts.join(', '),
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: FwColors.mist,
                                              shadows: const [
                                                Shadow(
                                                  blurRadius: 6,
                                                  color: FwColors.photoScrim,
                                                  offset: Offset(0, 1),
                                                ),
                                              ],
                                            ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                if (c.photoId != null)
                                  IconButton(
                                    tooltip: l10n.f04PhotoZoom,
                                    onPressed: () =>
                                        showCasePhotoZoom(context, c),
                                    style: IconButton.styleFrom(
                                      backgroundColor: FwColors.forest
                                          .withValues(alpha: 0.65),
                                      foregroundColor: FwColors.surface,
                                    ),
                                    icon: const Icon(Icons.zoom_in),
                                  )
                                else
                                  const SizedBox(width: FwSpacing.touchTarget),
                              ],
                            ),
                            const Spacer(),
                            FwStatusPill(
                              label: statusLabel,
                              tone: tone,
                              showSpinner: showSpinner,
                            ),
                          ],
                        ),
                      ),
                      const Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: 24,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: FwColors.mist,
                            borderRadius: FwRadius.sheetTop,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  FwSpacing.page,
                  FwSpacing.s1,
                  FwSpacing.page,
                  FwSpacing.s8,
                ),
                child: _TabbedBody(
                  cropCase: c,
                  tab: _tab,
                  onTabChanged: (t) => setState(() => _tab = t),
                  requestingReview: _requestingReview,
                  referFailure: _referFailure,
                  onRequestReview: () => _requestReview(c),
                  sendingPhoto: _sendingPhoto,
                  photoFailure: _photoFailure,
                  onSendClearerPhoto: () => _sendClearerPhoto(c),
                  editDeleteBusy: _editDeleteBusy,
                  editDeleteFailure: _editDeleteFailure,
                  onEditSymptoms: () => _editSymptoms(c),
                  onDeleteReport: () => _deleteReport(c),
                  addingPhoto: _addingPhoto,
                  addPhotoFailure: _addPhotoFailure,
                  onAddPhoto: () => _addPhoto(c),
                  onRefresh: () =>
                      ref.invalidate(caseDetailProvider(widget.caseId)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckingPhotoCard extends StatelessWidget {
  const _CheckingPhotoCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;

    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: FwColors.fieldTint,
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: FwColors.field,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: FwSpacing.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.f04StatusCheckingPhoto,
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.f04CheckingPhotoBody,
                      style: textTheme.bodySmall?.copyWith(
                        color: FwColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: FwSpacing.s3),
            child: Divider(height: 1, color: FwColors.line),
          ),
          _NextStepRow(
            icon: Icons.auto_awesome_outlined,
            text: l10n.f04PreliminaryHeading,
          ),
          const SizedBox(height: FwSpacing.s2),
          _NextStepRow(
            icon: Icons.chat_bubble_outline,
            text: l10n.f04NextStepExpert,
          ),
        ],
      ),
    );
  }
}

class _RefreshCaseButton extends StatelessWidget {
  const _RefreshCaseButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: FwColors.surface,
        foregroundColor: FwColors.forest,
        side: const BorderSide(color: FwColors.line),
        minimumSize: const Size(double.infinity, 52),
        shape: const RoundedRectangleBorder(borderRadius: FwRadius.controlAll),
      ),
      icon: const Icon(Icons.refresh),
      label: Text(l10n.f04Refresh),
    );
  }
}

class _TabbedBody extends StatelessWidget {
  const _TabbedBody({
    required this.cropCase,
    required this.tab,
    required this.onTabChanged,
    required this.requestingReview,
    required this.referFailure,
    required this.onRequestReview,
    required this.onRefresh,
    required this.sendingPhoto,
    required this.photoFailure,
    required this.onSendClearerPhoto,
    required this.editDeleteBusy,
    required this.editDeleteFailure,
    required this.onEditSymptoms,
    required this.onDeleteReport,
    required this.addingPhoto,
    required this.addPhotoFailure,
    required this.onAddPhoto,
  });

  final CropCase cropCase;
  final _DetailTab tab;
  final ValueChanged<_DetailTab> onTabChanged;
  final bool requestingReview;
  final AppFailure? referFailure;
  final VoidCallback onRequestReview;
  final VoidCallback onRefresh;
  final bool sendingPhoto;
  final bool photoFailure;
  final VoidCallback onSendClearerPhoto;
  final bool editDeleteBusy;
  final AppFailure? editDeleteFailure;
  final VoidCallback onEditSymptoms;
  final VoidCallback onDeleteReport;
  final bool addingPhoto;
  final AppFailure? addPhotoFailure;
  final VoidCallback onAddPhoto;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DetailTabs(active: tab, onChanged: onTabChanged),
        const SizedBox(height: FwSpacing.s4),
        if (referFailure != null) ...[
          FwMessageBanner(message: l10n.a01ErrorUnavailable),
          const SizedBox(height: FwSpacing.s3),
        ],
        switch (tab) {
          _DetailTab.overview => _buildOverview(context, l10n),
          _DetailTab.aiFeedback => _AiFeedbackSection(
            cropCase: cropCase,
            requestingReview: requestingReview,
            onRequestReview: onRequestReview,
            onRefresh: onRefresh,
          ),
          _DetailTab.expert => _ExpertSection(cropCase: cropCase),
        },
      ],
    );
  }

  Widget _buildOverview(BuildContext context, AppLocalizations l10n) {
    final isChecking =
        cropCase.status == CaseStatus.submitted && !cropCase.referralPending;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (cropCase.workerReply != null) ...[
          _ExpertReplyCard(
            reply: cropCase.workerReply!,
            woredaName: cropCase.woredaName,
          ),
          const SizedBox(height: FwSpacing.s3),
        ],
        if (cropCase.needsClearerPhoto) ...[
          if (photoFailure) ...[
            FwMessageBanner(message: l10n.f04ClearerPhotoError),
            const SizedBox(height: FwSpacing.s3),
          ],
          _InfoHighlightCard(
            icon: Icons.photo_camera_outlined,
            title: l10n.f04StatusPhotoRequested,
            body: l10n.f04ClearerPhotoBody,
          ),
          const SizedBox(height: FwSpacing.s3),
          FilledButton.icon(
            key: const Key('f04-send-clearer-photo'),
            onPressed: sendingPhoto ? null : onSendClearerPhoto,
            icon: const Icon(Icons.photo_camera_outlined),
            label: Text(
              sendingPhoto
                  ? l10n.f04SendingClearerPhoto
                  : l10n.f04SendClearerPhoto,
            ),
          ),
          const SizedBox(height: FwSpacing.s3),
        ] else if (cropCase.workerReply == null &&
            cropCase.referralPending) ...[
          if (cropCase.assessment?.outcome == AssessmentOutcome.failed) ...[
            _FailedBannerCard(
              title: l10n.f04AiFailedTitle,
              body: l10n.f04AiFailedSaved,
            ),
            const SizedBox(height: FwSpacing.s3),
          ],
          _InfoHighlightCard(
            icon: Icons.person_outline,
            title: l10n.f04StatusArrangingReview,
            body: l10n.f04ArrangingReview,
          ),
          const SizedBox(height: FwSpacing.s3),
        ] else if (cropCase.status == CaseStatus.referred) ...[
          _InfoHighlightCard(
            icon: Icons.person_outline,
            title: l10n.f04StatusSentToExpert,
            body: l10n.f04SentToExpertBody,
          ),
          const SizedBox(height: FwSpacing.s3),
        ] else if (isChecking) ...[
          const _CheckingPhotoCard(),
          const SizedBox(height: FwSpacing.s3),
        ],
        if (cropCase.assessment != null) ...[
          _AiSummaryCard(
            assessment: cropCase.assessment!,
            isEarlier: cropCase.workerReply != null,
            onTap: cropCase.workerReply == null
                ? () => onTabChanged(_DetailTab.aiFeedback)
                : null,
          ),
          const SizedBox(height: FwSpacing.s3),
        ],
        if (cropCase.symptoms.trim().isNotEmpty)
          _DescriptionCard(symptoms: cropCase.symptoms),
        if (cropCase.photoIds.isNotEmpty) ...[
          const SizedBox(height: FwSpacing.s3),
          _PhotoGridCard(cropCase: cropCase),
        ],
        // CR-013 add photo. Hidden while the worker has asked for a clearer
        // photo: that request has its own "Send clearer photo" action.
        if (cropCase.canAddPhoto && !cropCase.needsClearerPhoto) ...[
          const SizedBox(height: FwSpacing.s3),
          if (addPhotoFailure != null) ...[
            FwMessageBanner(
              message: addPhotoFailure!.kind == FailureKind.conflict
                  ? l10n.f04PhotoLimitReached
                  : l10n.f04AddPhotoFailed,
            ),
            const SizedBox(height: FwSpacing.s3),
          ],
          OutlinedButton.icon(
            onPressed: addingPhoto ? null : onAddPhoto,
            icon: const Icon(Icons.add_a_photo_outlined),
            label: Text(l10n.f04AddPhoto),
          ),
        ],
        if (isChecking) ...[
          if (cropCase.symptoms.trim().isNotEmpty)
            const SizedBox(height: FwSpacing.s4),
          _RefreshCaseButton(onPressed: onRefresh),
        ],
        if (cropCase.canRequestReview) ...[
          const SizedBox(height: FwSpacing.s4),
          FilledButton(
            onPressed: requestingReview ? null : onRequestReview,
            child: Text(
              requestingReview
                  ? l10n.f04RequestingReview
                  : l10n.f04RequestExpertReview,
            ),
          ),
        ],
        if (cropCase.canEditOrDelete) ...[
          const SizedBox(height: FwSpacing.s4),
          if (editDeleteFailure != null) ...[
            FwMessageBanner(
              message: editDeleteFailure!.kind == FailureKind.conflict
                  ? l10n.f04EditDeleteLocked
                  : l10n.f04EditDeleteFailed,
            ),
            const SizedBox(height: FwSpacing.s3),
          ],
          Text(
            l10n.f04EditDeleteHint,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: FwColors.inkSoft),
          ),
          const SizedBox(height: FwSpacing.s2),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: editDeleteBusy ? null : onEditSymptoms,
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(l10n.f04EditDescription),
                ),
              ),
              const SizedBox(width: FwSpacing.s3),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: editDeleteBusy ? null : onDeleteReport,
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l10n.f04DeleteReport),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _DetailTabs extends StatelessWidget {
  const _DetailTabs({required this.active, required this.onChanged});

  final _DetailTab active;
  final ValueChanged<_DetailTab> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = [
      (_DetailTab.overview, Icons.grid_view_outlined, l10n.f04TabOverview),
      (
        _DetailTab.aiFeedback,
        Icons.auto_awesome_outlined,
        l10n.f04TabAiFeedback,
      ),
      (_DetailTab.expert, Icons.chat_bubble_outline, l10n.f04TabExpert),
    ];
    return Container(
      decoration: BoxDecoration(
        color: FwColors.surface,
        borderRadius: FwRadius.cardAll,
        border: Border.all(color: FwColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          for (final (tab, icon, label) in items)
            Expanded(
              child: InkWell(
                onTap: () => onChanged(tab),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: FwSpacing.s3),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: active == tab
                            ? FwColors.field
                            : Colors.transparent,
                        width: 2.5,
                      ),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        icon,
                        size: 20,
                        color: active == tab
                            ? FwColors.field
                            : FwColors.inkSoft,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        label,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: active == tab
                              ? FwColors.field
                              : FwColors.inkSoft,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AiFeedbackSection extends StatelessWidget {
  const _AiFeedbackSection({
    required this.cropCase,
    required this.requestingReview,
    required this.onRequestReview,
    required this.onRefresh,
  });

  final CropCase cropCase;
  final bool requestingReview;
  final VoidCallback onRequestReview;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final assessment = cropCase.assessment;
    if (assessment == null) {
      if (cropCase.status == CaseStatus.submitted &&
          !cropCase.referralPending) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _CheckingPhotoCard(),
            const SizedBox(height: FwSpacing.s4),
            _RefreshCaseButton(onPressed: onRefresh),
          ],
        );
      }
      return FwStateCard(
        title: l10n.f04PreliminaryHeading,
        body: l10n.f04NoAiFeedbackYet,
      );
    }

    final confidence = assessment.confidence;
    final segments = confidence == null
        ? 0
        : (confidence >= 0.8 ? 3 : (confidence >= 0.5 ? 2 : 1));
    final confidenceLabel = switch (segments) {
      3 => l10n.f04ConfidenceHigh,
      2 => l10n.f04ConfidenceFair,
      _ => l10n.f04ConfidenceLow,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.f04PossibleIssue,
                style: textTheme.labelSmall?.copyWith(color: FwColors.inkSoft),
              ),
              const SizedBox(height: FwSpacing.s1),
              Text(switch (assessment.outcome) {
                AssessmentOutcome.successful =>
                  assessment.label ?? l10n.f04StatusEarlyAnswer,
                AssessmentOutcome.uncertain => l10n.f04AiUncertain,
                AssessmentOutcome.unsupported => l10n.f04AiUnsupported,
                AssessmentOutcome.failed => l10n.f04AiFailedTitle,
                AssessmentOutcome.pending ||
                AssessmentOutcome.unknown => l10n.f04StatusCheckingPhoto,
              }, style: textTheme.titleLarge),
              if (confidence != null) ...[
                const SizedBox(height: FwSpacing.s3),
                Row(
                  children: [
                    Text(l10n.f04HowSure, style: textTheme.bodySmall),
                    const SizedBox(width: FwSpacing.s2),
                    for (var i = 1; i <= 3; i++) ...[
                      Container(
                        width: 22,
                        height: 6,
                        decoration: BoxDecoration(
                          color: i <= segments
                              ? FwColors.sprout
                              : FwColors.line,
                          borderRadius: BorderRadius.circular(FwRadius.pill),
                        ),
                      ),
                      if (i < 3) const SizedBox(width: 4),
                    ],
                    const SizedBox(width: FwSpacing.s2),
                    Expanded(
                      child: Text(
                        confidenceLabel,
                        style: textTheme.bodySmall?.copyWith(
                          color: FwColors.forest,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: FwSpacing.s1),
                Text(
                  l10n.f04ConfidenceHint,
                  style: textTheme.bodySmall?.copyWith(color: FwColors.inkSoft),
                ),
              ],
            ],
          ),
        ),
        if (assessment.outcome == AssessmentOutcome.successful) ...[
          const SizedBox(height: FwSpacing.s3),
          // D5: static per-label tips, labelled preliminary and kept in
          // the AI tab, apart from the expert reply section.
          AiResultTips(label: assessment.label),
          const SizedBox(height: FwSpacing.s3),
          _SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.f04NextStepsHeading, style: textTheme.titleMedium),
                const SizedBox(height: FwSpacing.s3),
                _NextStepRow(
                  icon: Icons.visibility_outlined,
                  text: l10n.f04NextStepNearby,
                ),
                const SizedBox(height: FwSpacing.s2),
                _NextStepRow(
                  icon: Icons.chat_bubble_outline,
                  text: l10n.f04NextStepExpert,
                ),
              ],
            ),
          ),
          const SizedBox(height: FwSpacing.s3),
          Row(
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                size: 18,
                color: FwColors.inkSoft,
              ),
              const SizedBox(width: FwSpacing.s2),
              Expanded(
                child: Text(
                  l10n.f04EarlyAssessmentNote,
                  style: textTheme.bodySmall?.copyWith(color: FwColors.inkSoft),
                ),
              ),
            ],
          ),
        ],
        if (cropCase.canRequestReview) ...[
          const SizedBox(height: FwSpacing.s4),
          FilledButton(
            onPressed: requestingReview ? null : onRequestReview,
            child: Text(
              requestingReview
                  ? l10n.f04RequestingReview
                  : l10n.f04RequestExpertReview,
            ),
          ),
        ],
      ],
    );
  }
}

class _NextStepRow extends StatelessWidget {
  const _NextStepRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: const BoxDecoration(
            color: FwColors.fieldTint,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 16, color: FwColors.field),
        ),
        const SizedBox(width: FwSpacing.s3),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
        ),
      ],
    );
  }
}

class _ExpertSection extends StatelessWidget {
  const _ExpertSection({required this.cropCase});

  final CropCase cropCase;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (cropCase.workerReply != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ExpertReplyCard(
            reply: cropCase.workerReply!,
            woredaName: cropCase.woredaName,
          ),
          if (cropCase.assessment != null) ...[
            const SizedBox(height: FwSpacing.s3),
            _AiSummaryCard(assessment: cropCase.assessment!, isEarlier: true),
          ],
          const SizedBox(height: FwSpacing.s3),
          _DescriptionCard(symptoms: cropCase.symptoms),
        ],
      );
    }
    if (cropCase.referralPending) {
      return _InfoHighlightCard(
        icon: Icons.person_outline,
        title: l10n.f04StatusArrangingReview,
        body: l10n.f04ArrangingReview,
      );
    }
    if (cropCase.status == CaseStatus.referred) {
      return _InfoHighlightCard(
        icon: Icons.person_outline,
        title: l10n.f04StatusSentToExpert,
        body: l10n.f04SentToExpertBody,
      );
    }
    return FwStateCard(
      title: l10n.f04ExtensionWorker,
      body: l10n.f04NoExpertReplyYet,
    );
  }
}

class _AiSummaryCard extends StatelessWidget {
  const _AiSummaryCard({
    required this.assessment,
    this.isEarlier = false,
    this.onTap,
  });

  final AssessmentSnapshot assessment;
  final bool isEarlier;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final heading = isEarlier
        ? l10n.f04EarlierAiHeading
        : l10n.f04PreliminaryHeading;

    final body = switch (assessment.outcome) {
      AssessmentOutcome.successful =>
        assessment.label ?? l10n.f04StatusEarlyAnswer,
      AssessmentOutcome.uncertain => l10n.f04AiUncertain,
      AssessmentOutcome.unsupported => l10n.f04AiUnsupported,
      AssessmentOutcome.failed => l10n.f04AiFailedTitle,
      AssessmentOutcome.pending ||
      AssessmentOutcome.unknown => l10n.f04StatusCheckingPhoto,
    };

    return Material(
      color: FwColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: FwRadius.cardAll,
        side: const BorderSide(color: FwColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(FwSpacing.s4),
          child: Row(
            children: [
              if (!isEarlier) ...[
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: FwColors.fieldTint,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.auto_awesome_outlined,
                    color: FwColors.field,
                    size: 20,
                  ),
                ),
                const SizedBox(width: FwSpacing.s3),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      heading,
                      style: textTheme.labelSmall?.copyWith(
                        color: FwColors.inkSoft,
                      ),
                    ),
                    const SizedBox(height: FwSpacing.s1),
                    Text(body, style: textTheme.titleMedium),
                    if (assessment.outcome == AssessmentOutcome.successful) ...[
                      const SizedBox(height: 2),
                      Text(
                        l10n.f04EarlyAssessmentNote,
                        style: textTheme.bodySmall?.copyWith(
                          color: FwColors.inkSoft,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (onTap != null) ...[
                const SizedBox(width: FwSpacing.s2),
                const Icon(Icons.chevron_right, color: FwColors.inkSoft),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FailedBannerCard extends StatelessWidget {
  const _FailedBannerCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(FwSpacing.s4),
      decoration: BoxDecoration(
        color: FwColors.dangerTint,
        borderRadius: FwRadius.cardAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                size: 22,
                color: FwColors.danger,
              ),
              const SizedBox(width: FwSpacing.s2),
              Expanded(
                child: Text(
                  title,
                  style: textTheme.titleMedium?.copyWith(
                    color: FwColors.danger,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: FwSpacing.s1),
          Text(body, style: textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _ExpertReplyCard extends StatelessWidget {
  const _ExpertReplyCard({required this.reply, this.woredaName});

  final WorkerReplySnapshot reply;
  final String? woredaName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final actionText = reply.action == ReplyAction.requestClearerPhoto
        ? l10n.f04ActionClearerPhoto
        : l10n.f04ActionAdvice;
    final meta = [?woredaName, formatCaseTimestamp(reply.createdAt)].join(', ');

    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: FwColors.sprout,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person_outline, color: FwColors.forest),
              ),
              const SizedBox(width: FwSpacing.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.f04ExtensionWorker, style: textTheme.titleMedium),
                    Text(
                      meta,
                      style: textTheme.bodySmall?.copyWith(
                        color: FwColors.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
              FwStatusPill(label: actionText, tone: FwStatusTone.done),
            ],
          ),
          const SizedBox(height: FwSpacing.s3),
          Text(reply.message, style: textTheme.bodyLarge),
          if (reply.correctedLabel case final corrected?) ...[
            const SizedBox(height: FwSpacing.s3),
            Text(
              l10n.f04CorrectedIssue,
              style: textTheme.labelSmall?.copyWith(color: FwColors.inkSoft),
            ),
            const SizedBox(height: FwSpacing.s1),
            Text(corrected, style: textTheme.titleMedium),
            const SizedBox(height: FwSpacing.s1),
            Text(
              l10n.f04CorrectedByWorker,
              style: textTheme.bodySmall?.copyWith(color: FwColors.inkMuted),
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoHighlightCard extends StatelessWidget {
  const _InfoHighlightCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: FwColors.sprout,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: FwColors.forest, size: 20),
              ),
              const SizedBox(width: FwSpacing.s3),
              Expanded(child: Text(title, style: textTheme.titleMedium)),
            ],
          ),
          const SizedBox(height: FwSpacing.s2),
          Text(body, style: textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _DescriptionCard extends StatelessWidget {
  const _DescriptionCard({required this.symptoms});

  final String symptoms;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.f04YourDescription,
            style: textTheme.labelSmall?.copyWith(color: FwColors.inkSoft),
          ),
          const SizedBox(height: FwSpacing.s1),
          Text(symptoms, style: textTheme.bodyLarge),
        ],
      ),
    );
  }
}

class _SurfaceCard extends StatelessWidget {
  const _SurfaceCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(FwSpacing.s4),
      decoration: BoxDecoration(
        color: FwColors.surface,
        borderRadius: FwRadius.cardAll,
        border: Border.all(color: FwColors.line),
      ),
      child: child,
    );
  }
}

/// CR-013: every photo on the case, oldest first. Tapping a photo opens
/// it full-screen (zoom is D11, not included here).
class _PhotoGridCard extends StatelessWidget {
  const _PhotoGridCard({required this.cropCase});

  final CropCase cropCase;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${l10n.f04PhotosHeading} (${cropCase.photoIds.length}/${CropCase.maxPhotos})',
            style: textTheme.labelSmall?.copyWith(color: FwColors.inkSoft),
          ),
          const SizedBox(height: FwSpacing.s2),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: cropCase.photoIds.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: FwSpacing.s2,
              mainAxisSpacing: FwSpacing.s2,
            ),
            itemBuilder: (context, index) {
              final photoId = cropCase.photoIds[index];
              return ClipRRect(
                borderRadius: FwRadius.cardAll,
                child: InkWell(
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (dialogContext) => Dialog(
                      child: CasePhotoImage.byId(
                        caseId: cropCase.id,
                        photoId: photoId,
                        fit: BoxFit.contain,
                        cacheWidth: 1024,
                      ),
                    ),
                  ),
                  child: CasePhotoImage.byId(
                    caseId: cropCase.id,
                    photoId: photoId,
                    fit: BoxFit.cover,
                    cacheWidth: 360,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
