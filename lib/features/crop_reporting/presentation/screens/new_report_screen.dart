import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_radius.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../core/image_processing/crop_image_optimizer.dart';
import '../../../../core/network/app_failure.dart';
import '../../../../core/widgets/fw_message_banner.dart';
import '../../../../core/widgets/fw_select_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/providers/session_provider.dart';
import '../../data/models/crop_models.dart';
import '../../data/photo_picker_service.dart';
import '../providers/crop_providers.dart';
import '../widgets/crop_camera_capture_dialog.dart';

/// F02 New crop report screen (owner: Henok).
class NewReportScreen extends ConsumerStatefulWidget {
  const NewReportScreen({super.key});

  @override
  ConsumerState<NewReportScreen> createState() => _NewReportScreenState();
}

class _NewReportScreenState extends ConsumerState<NewReportScreen> {
  final _symptomsController = TextEditingController();
  bool _showValidation = false;
  bool _hadSymptoms = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(newReportProvider.notifier).reset();
      final locations = ref.read(assignedLocationsProvider).asData?.value;
      if (locations != null && locations.isNotEmpty) {
        ref.read(newReportProvider.notifier).syncAssignedLocations(locations);
      } else {
        final session = ref.read(sessionProvider);
        if (session is Authenticated && session.user.woredaIds.isNotEmpty) {
          ref
              .read(newReportProvider.notifier)
              .setWoreda(session.user.woredaIds.first);
        }
      }
    });
  }

  @override
  void dispose() {
    _symptomsController.dispose();
    super.dispose();
  }

  Future<void> _handleBack() async {
    final state = ref.read(newReportProvider);
    if (state.isSubmitting) return;
    if (state.savedCase != null || !state.hasEdits) {
      if (mounted) context.pop();
      return;
    }
    final l10n = AppLocalizations.of(context);
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.f02DiscardTitle),
        content: Text(l10n.f02DiscardBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.f02KeepEditing),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.f02DiscardConfirm),
          ),
        ],
      ),
    );
    if (discard == true && mounted) {
      ref.read(newReportProvider.notifier).reset();
      context.pop();
    }
  }

  Future<void> _pickPhoto(PhotoPickSource source) async {
    final l10n = AppLocalizations.of(context);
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
          ref
              .read(newReportProvider.notifier)
              .setPhotoError(l10n.f02PickerUnavailable);
        }
        return;
      }
    }
    if (picked == null) return;
    final optimized = await CropImageOptimizer.optimize(picked);
    final mime = PhotoSelection.detectMime(optimized.bytes);
    if (mime == null) {
      ref
          .read(newReportProvider.notifier)
          .setPhotoError(l10n.f02InvalidImageType);
      return;
    }
    if (optimized.bytes.length > PhotoSelection.maxBytes) {
      ref.read(newReportProvider.notifier).setPhotoError(l10n.f02ImageTooLarge);
      return;
    }
    ref
        .read(newReportProvider.notifier)
        .setPhoto(
          PhotoSelection(
            bytes: optimized.bytes,
            fileName: optimized.fileName,
            mimeType: mime,
          ),
        );
  }

  Future<void> _showPhotoSheet() async {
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
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: FwColors.line,
                    borderRadius: BorderRadius.circular(FwRadius.pill),
                  ),
                ),
              ),
              const SizedBox(height: FwSpacing.s4),
              Text(
                l10n.f02AddPhoto,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: FwSpacing.s1),
              Text(
                l10n.f02PhotoPrivacy,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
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
    if (source != null) {
      await _pickPhoto(source);
    }
  }

  Future<void> _submit() async {
    setState(() => _showValidation = true);
    ref.read(newReportProvider.notifier).setSymptoms(_symptomsController.text);
    final s = ref.read(newReportProvider);
    if (s.woredaId == null || s.cropId == null || s.photo == null) {
      return;
    }
    final saved = await ref.read(newReportProvider.notifier).submit();
    if (saved != null && mounted) {
      ref.read(newReportProvider.notifier).reset();
      context.pushReplacement(Routes.caseDetailPath(saved.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    ref.listen<AsyncValue<List<AssignedLocation>>>(assignedLocationsProvider, (
      _,
      next,
    ) {
      if (next case AsyncData(:final value) when value.isNotEmpty) {
        ref.read(newReportProvider.notifier).syncAssignedLocations(value);
      }
    });
    final state = ref.watch(newReportProvider);
    final locationsAsync = ref.watch(assignedLocationsProvider);
    final cropsAsync = ref.watch(cropsProvider);

    final woredaError = _showValidation && state.woredaId == null
        ? l10n.f02ChooseWoredaError
        : null;
    final cropError = _showValidation && state.cropId == null
        ? l10n.f02ChooseCropError
        : null;
    final photoError =
        state.photoError ??
        (_showValidation && state.photo == null ? l10n.f02AddPhotoError : null);

    final submitLabel = switch (state.step) {
      NewReportStep.savingCase => l10n.f02SavingReport,
      NewReportStep.uploadingPhoto => l10n.f02UploadingPhoto,
      NewReportStep.checkingSaved => l10n.f02CheckingSaved,
      _ when state.photoStillPending => l10n.f02RetryUpload,
      _ => l10n.f02SubmitReport,
    };

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack();
      },
      child: Scaffold(
        backgroundColor: FwColors.mist,
        appBar: AppBar(
          backgroundColor: FwColors.mist,
          surfaceTintColor: Colors.transparent,
          centerTitle: true,
          leading: IconButton(
            tooltip: l10n.back,
            icon: const Icon(Icons.arrow_back),
            onPressed: _handleBack,
          ),
          title: Column(
            children: [
              Text(l10n.f02Title, style: textTheme.titleMedium),
              Text(
                l10n.f02Subtitle,
                style: textTheme.bodySmall?.copyWith(color: FwColors.inkSoft),
              ),
            ],
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            FwSpacing.page,
            FwSpacing.s2,
            FwSpacing.page,
            FwSpacing.s8,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _StepBar(
                hasArea: state.woredaId != null,
                hasCrop: state.cropId != null,
                hasPhoto: state.photo != null,
                hasSymptoms: state.symptoms.trim().isNotEmpty,
              ),
              const SizedBox(height: FwSpacing.s4),
              if (state.photoStillPending) ...[
                FwMessageBanner(
                  message: l10n.f02PhotoPendingBody,
                  tone: FwBannerTone.info,
                ),
                const SizedBox(height: FwSpacing.s3),
              ],
              if (state.failure != null) ...[
                FwMessageBanner(message: _failureText(state.failure!, l10n)),
                const SizedBox(height: FwSpacing.s3),
              ],
              _AssignedLocationSection(
                locationsAsync: locationsAsync,
                state: state,
                enabled: !state.isSubmitting && state.savedCase == null,
                woredaError: woredaError,
                onRetry: () => ref.invalidate(assignedLocationsProvider),
                onRegionChanged: (regionId, locations) => ref
                    .read(newReportProvider.notifier)
                    .selectRegion(regionId, locations),
                onZoneChanged: (zoneId, locations) => ref
                    .read(newReportProvider.notifier)
                    .selectZone(zoneId, locations),
              ),
              const SizedBox(height: FwSpacing.s4),
              _CropSelectField(
                label: l10n.f02CropLabel,
                hint: l10n.f02CropHint,
                cropId: state.cropId,
                cropsAsync: cropsAsync,
                enabled: !state.isSubmitting && state.savedCase == null,
                errorText: cropError,
                onChanged: (v) =>
                    ref.read(newReportProvider.notifier).setCrop(v.id),
              ),
              const SizedBox(height: FwSpacing.s4),
              Text(l10n.f02PhotoLabel, style: textTheme.labelMedium),
              const SizedBox(height: FwSpacing.s1),
              _PhotoPanel(
                photo: state.photo,
                errorText: photoError,
                enabled: !state.isSubmitting,
                onPick: _showPhotoSheet,
                onRemove: () =>
                    ref.read(newReportProvider.notifier).removePhoto(),
              ),
              const SizedBox(height: FwSpacing.s4),
              Text(l10n.f02SymptomsLabel, style: textTheme.labelMedium),
              const SizedBox(height: FwSpacing.s1),
              TextField(
                controller: _symptomsController,
                enabled: !state.isSubmitting && state.savedCase == null,
                maxLines: 4,
                maxLength: 2000,
                onChanged: (v) {
                  final hasText = v.trim().isNotEmpty;
                  if (hasText != _hadSymptoms) {
                    _hadSymptoms = hasText;
                    ref.read(newReportProvider.notifier).setSymptoms(v);
                  }
                },
                decoration: InputDecoration(hintText: l10n.f02SymptomsHint),
              ),
              const SizedBox(height: FwSpacing.s5),
              FilledButton(
                onPressed: state.isSubmitting ? null : _submit,
                child: state.isSubmitting
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: FwColors.surface,
                            ),
                          ),
                          const SizedBox(width: FwSpacing.s2),
                          Text(submitLabel),
                        ],
                      )
                    : Text(submitLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _failureText(AppFailure f, AppLocalizations l10n) {
    return switch (f.kind) {
      FailureKind.tooLarge => l10n.f02ImageTooLarge,
      FailureKind.unsupportedMedia => l10n.f02InvalidImageType,
      FailureKind.unavailable => l10n.a01ErrorUnavailable,
      FailureKind.forbidden =>
        (f.message != null && f.message!.isNotEmpty)
            ? f.message!
            : l10n.a01ErrorUnknown,
      FailureKind.validation =>
        f.fieldErrors.values.expand((e) => e).firstOrNull ??
            l10n.a01ErrorUnknown,
      _ => l10n.a01ErrorUnknown,
    };
  }
}

class _StepBar extends StatelessWidget {
  const _StepBar({
    required this.hasArea,
    required this.hasCrop,
    required this.hasPhoto,
    required this.hasSymptoms,
  });

  final bool hasArea;
  final bool hasCrop;
  final bool hasPhoto;
  final bool hasSymptoms;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final steps = [
      (l10n.f02StepArea, hasArea),
      (l10n.f02StepCrop, hasCrop),
      (l10n.f02StepPhoto, hasPhoto),
      (l10n.f02StepSymptoms, hasSymptoms),
    ];
    return Row(
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: steps[i].$2 ? FwColors.sprout : FwColors.line,
                    borderRadius: BorderRadius.circular(FwRadius.pill),
                  ),
                ),
                const SizedBox(height: FwSpacing.s1),
                Text(
                  steps[i].$1,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: steps[i].$2 ? FwColors.field : FwColors.inkSoft,
                  ),
                ),
              ],
            ),
          ),
          if (i < steps.length - 1) const SizedBox(width: FwSpacing.s2),
        ],
      ],
    );
  }
}

class _AssignedLocationSection extends StatelessWidget {
  const _AssignedLocationSection({
    required this.locationsAsync,
    required this.state,
    required this.enabled,
    required this.onRetry,
    required this.onRegionChanged,
    required this.onZoneChanged,
    this.woredaError,
  });

  final AsyncValue<List<AssignedLocation>> locationsAsync;
  final NewReportState state;
  final bool enabled;
  final VoidCallback onRetry;
  final void Function(String regionId, List<AssignedLocation> locations)
  onRegionChanged;
  final void Function(String zoneId, List<AssignedLocation> locations)
  onZoneChanged;
  final String? woredaError;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;

    return locationsAsync.when(
      loading: () => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.f02WoredaLabel, style: textTheme.labelMedium),
          const SizedBox(height: FwSpacing.s1),
          const InputDecorator(
            decoration: InputDecoration(
              prefixIcon: Icon(
                Icons.location_on_outlined,
                color: FwColors.field,
              ),
            ),
            child: SizedBox(
              height: 20,
              child: Align(
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
          ),
        ],
      ),
      error: (_, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.f02WoredaLabel, style: textTheme.labelMedium),
          const SizedBox(height: FwSpacing.s1),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.a03AreasLoadFailed,
                  style: textTheme.bodySmall?.copyWith(color: FwColors.danger),
                ),
              ),
              TextButton(onPressed: onRetry, child: Text(l10n.f01Retry)),
            ],
          ),
        ],
      ),
      data: (locations) {
        if (locations.isEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.f02WoredaLabel, style: textTheme.labelMedium),
              const SizedBox(height: FwSpacing.s1),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      woredaError ?? l10n.a03AreasLoadFailed,
                      style: textTheme.bodySmall?.copyWith(
                        color: FwColors.danger,
                      ),
                    ),
                  ),
                  TextButton(onPressed: onRetry, child: Text(l10n.f01Retry)),
                ],
              ),
            ],
          );
        }

        final selected = locations.firstWhere(
          (loc) => loc.woredaId == state.woredaId,
          orElse: () => locations.first,
        );
        final activeRegionId = state.regionId ?? selected.regionId;
        final activeZoneId = state.zoneId ?? selected.zoneId;

        final regions = <String, String>{};
        for (final loc in locations) {
          if (loc.regionId != null && loc.regionName != null) {
            regions[loc.regionId!] = loc.regionName!;
          }
        }

        final zones = <String, String>{};
        for (final loc in locations) {
          if (loc.regionId == activeRegionId &&
              loc.zoneId != null &&
              loc.zoneName != null) {
            zones[loc.zoneId!] = loc.zoneName!;
          }
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (regions.isNotEmpty) ...[
              if (regions.length == 1) ...[
                Text(l10n.a03RegionLabel, style: textTheme.labelMedium),
                const SizedBox(height: FwSpacing.s1),
                _ReadOnlyLocationField(
                  fieldKey: const Key('f02-region-readonly'),
                  value: regions.values.first,
                  icon: Icons.public_outlined,
                ),
              ] else
                _MapSelectField(
                  tapKey: const Key('f02-region-dropdown'),
                  label: l10n.a03RegionLabel,
                  hint: l10n.a03RegionHint,
                  entries: regions,
                  selectedId: activeRegionId,
                  enabled: enabled,
                  onChanged: (v) => onRegionChanged(v, locations),
                ),
              const SizedBox(height: FwSpacing.s4),
            ],
            if (zones.isNotEmpty) ...[
              if (zones.length == 1) ...[
                Text(l10n.a03ZoneLabel, style: textTheme.labelMedium),
                const SizedBox(height: FwSpacing.s1),
                _ReadOnlyLocationField(
                  fieldKey: const Key('f02-zone-readonly'),
                  value: zones.values.first,
                  icon: Icons.map_outlined,
                ),
              ] else
                _MapSelectField(
                  tapKey: const Key('f02-zone-dropdown'),
                  label: l10n.a03ZoneLabel,
                  hint: l10n.a03ZoneHint,
                  entries: zones,
                  selectedId: activeZoneId,
                  enabled: enabled,
                  onChanged: (v) => onZoneChanged(v, locations),
                ),
              const SizedBox(height: FwSpacing.s4),
            ],
            Text(l10n.f02WoredaLabel, style: textTheme.labelMedium),
            const SizedBox(height: FwSpacing.s1),
            _ReadOnlyLocationField(
              fieldKey: const Key('f02-woreda-readonly'),
              value: selected.woredaName,
              icon: Icons.location_on_outlined,
              errorText: woredaError,
            ),
          ],
        );
      },
    );
  }
}

class _ReadOnlyLocationField extends StatelessWidget {
  const _ReadOnlyLocationField({
    required this.fieldKey,
    required this.value,
    required this.icon,
    this.errorText,
  });

  final Key fieldKey;
  final String value;
  final IconData icon;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return InputDecorator(
      key: fieldKey,
      decoration: InputDecoration(
        filled: true,
        fillColor: FwColors.surface,
        prefixIcon: Icon(icon, color: FwColors.field),
        suffixIcon: const Icon(
          Icons.lock_outline,
          size: 18,
          color: FwColors.inkSoft,
        ),
        errorText: errorText,
      ),
      child: Text(
        value,
        style: textTheme.bodyLarge?.copyWith(color: FwColors.forest),
      ),
    );
  }
}

class _MapSelectField extends StatelessWidget {
  const _MapSelectField({
    required this.tapKey,
    required this.label,
    required this.hint,
    required this.entries,
    required this.selectedId,
    required this.enabled,
    required this.onChanged,
  });

  final Key tapKey;
  final String label;
  final String hint;
  final Map<String, String> entries;
  final String? selectedId;
  final bool enabled;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = entries.entries.toList();
    MapEntry<String, String>? selected;
    if (selectedId != null) {
      for (final entry in items) {
        if (entry.key == selectedId) {
          selected = entry;
          break;
        }
      }
    }

    return FwSelectField<MapEntry<String, String>>(
      tapKey: tapKey,
      label: label,
      hint: hint,
      value: selected,
      enabled: enabled,
      itemLabel: (e) => e.value,
      onChanged: (e) => onChanged(e.key),
      sheetBuilder: (_) => FwSelectSheet<MapEntry<String, String>>(
        title: hint,
        items: items,
        selected: selected,
        itemLabel: (e) => e.value,
        searchHint: l10n.a03Search,
        noMatchesText: l10n.a03NoMatches,
      ),
    );
  }
}

class _CropSelectField extends StatelessWidget {
  const _CropSelectField({
    required this.label,
    required this.hint,
    required this.cropId,
    required this.cropsAsync,
    required this.enabled,
    required this.onChanged,
    this.errorText,
  });

  final String label;
  final String hint;
  final String? cropId;
  final AsyncValue<List<LookupItem>> cropsAsync;
  final bool enabled;
  final ValueChanged<LookupItem> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final items = cropsAsync.asData?.value;
    LookupItem? selected;
    if (cropId != null && items != null) {
      for (final item in items) {
        if (item.id == cropId) {
          selected = item;
          break;
        }
      }
    }

    return FwSelectField<LookupItem>(
      tapKey: const Key('f02-crop-select'),
      label: label,
      hint: hint,
      value: selected,
      enabled: enabled,
      externalErrorText: errorText,
      itemLabel: (item) => item.name,
      onChanged: onChanged,
      sheetBuilder: (_) => _CropSheet(title: hint, selectedId: cropId),
    );
  }
}

class _CropSheet extends ConsumerWidget {
  const _CropSheet({required this.title, this.selectedId});

  final String title;
  final String? selectedId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final cropsAsync = ref.watch(cropsProvider);

    return cropsAsync.when(
      loading: () => FwSelectSheet<LookupItem>(
        title: title,
        itemLabel: (item) => item.name,
        searchHint: l10n.a03Search,
        noMatchesText: l10n.a03NoMatches,
        isLoading: true,
      ),
      error: (_, _) => FwSelectSheet<LookupItem>(
        title: title,
        itemLabel: (item) => item.name,
        searchHint: l10n.a03Search,
        noMatchesText: l10n.a03NoMatches,
        errorText: l10n.a03AreasLoadFailed,
        retryLabel: l10n.f01Retry,
        onRetry: () => ref.invalidate(cropsProvider),
      ),
      data: (items) {
        LookupItem? selected;
        if (selectedId != null) {
          for (final item in items) {
            if (item.id == selectedId) {
              selected = item;
              break;
            }
          }
        }
        return FwSelectSheet<LookupItem>(
          title: title,
          itemLabel: (item) => item.name,
          searchHint: l10n.a03Search,
          noMatchesText: l10n.a03NoMatches,
          items: items,
          selected: selected,
        );
      },
    );
  }
}

class _PhotoPanel extends StatelessWidget {
  const _PhotoPanel({
    required this.photo,
    required this.enabled,
    required this.onPick,
    required this.onRemove,
    this.errorText,
  });

  final PhotoSelection? photo;
  final bool enabled;
  final VoidCallback onPick;
  final VoidCallback onRemove;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final borderColor = errorText != null ? FwColors.danger : FwColors.inkSoft;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (photo == null)
          CustomPaint(
            painter: _DashedBorderPainter(
              color: borderColor,
              radius: FwRadius.card,
            ),
            child: Material(
              color: FwColors.surface,
              borderRadius: FwRadius.cardAll,
              child: InkWell(
                onTap: enabled ? onPick : null,
                borderRadius: FwRadius.cardAll,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 140),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: FwSpacing.s5,
                        horizontal: FwSpacing.s4,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: const BoxDecoration(
                              color: FwColors.sprout,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.photo_camera_outlined,
                              color: FwColors.forest,
                              size: 24,
                            ),
                          ),
                          const SizedBox(height: FwSpacing.s2),
                          Text(l10n.f02AddPhoto, style: textTheme.titleMedium),
                          const SizedBox(height: FwSpacing.s1),
                          Text(
                            l10n.f02AddPhotoHint,
                            style: textTheme.bodySmall?.copyWith(
                              color: FwColors.inkSoft,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: FwRadius.cardAll,
                child: SizedBox(
                  height: 168,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.memory(
                        photo!.bytes,
                        fit: BoxFit.cover,
                        cacheWidth: 1024,
                      ),
                      Positioned(
                        right: FwSpacing.s2,
                        top: FwSpacing.s2,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: l10n.f02ReplacePhoto,
                              onPressed: enabled ? onPick : null,
                              style: IconButton.styleFrom(
                                backgroundColor: FwColors.photoScrim,
                                foregroundColor: FwColors.surface,
                                minimumSize: const Size(
                                  FwSpacing.touchTarget,
                                  FwSpacing.touchTarget,
                                ),
                              ),
                              icon: const Icon(Icons.refresh),
                            ),
                            const SizedBox(width: FwSpacing.s2),
                            IconButton(
                              tooltip: l10n.f02RemovePhoto,
                              onPressed: enabled ? onRemove : null,
                              style: IconButton.styleFrom(
                                backgroundColor: FwColors.photoScrim,
                                foregroundColor: FwColors.surface,
                                minimumSize: const Size(
                                  FwSpacing.touchTarget,
                                  FwSpacing.touchTarget,
                                ),
                              ),
                              icon: const Icon(Icons.close),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: FwSpacing.s1),
              Text(
                l10n.f02PhotoGuidance,
                style: textTheme.bodySmall?.copyWith(color: FwColors.inkSoft),
              ),
            ],
          ),
        if (errorText != null) ...[
          const SizedBox(height: FwSpacing.s1),
          Padding(
            padding: const EdgeInsets.only(left: FwSpacing.s3),
            child: Text(
              errorText!,
              style: textTheme.bodySmall?.copyWith(color: FwColors.danger),
            ),
          ),
        ],
      ],
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    const dash = 6.0;
    const gap = 5.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dash).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
