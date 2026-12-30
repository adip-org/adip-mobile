import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/fw_status_pill.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/crop_models.dart';

/// Shared presentation helpers for [CropCase] across F01, F03, and F04.
(String label, FwStatusTone tone, bool showSpinner) caseStatusDisplay(
  CropCase c,
  AppLocalizations l10n,
) {
  if (c.referralPending) {
    return (l10n.f04StatusArrangingReview, FwStatusTone.pending, true);
  }
  return switch (c.status) {
    CaseStatus.submitted => (
      c.photoId == null
          ? l10n.f04StatusPhotoNeeded
          : l10n.f04StatusCheckingPhoto,
      FwStatusTone.pending,
      c.photoId != null,
    ),
    CaseStatus.assessed => (
      l10n.f04StatusEarlyAnswer,
      FwStatusTone.attention,
      false,
    ),
    CaseStatus.referred => (
      l10n.f04StatusSentToExpert,
      FwStatusTone.attention,
      false,
    ),
    CaseStatus.answered => (
      l10n.f04StatusExpertReplied,
      FwStatusTone.done,
      false,
    ),
    CaseStatus.photoRequested => (
      l10n.f04StatusPhotoRequested,
      FwStatusTone.attention,
      false,
    ),
    CaseStatus.unknown => (
      l10n.f04StatusCheckingPhoto,
      FwStatusTone.neutral,
      false,
    ),
  };
}

String formatCaseTimestamp(DateTime utcTime) {
  final local = utcTime.toLocal();
  return DateFormat('d MMM, HH:mm').format(local);
}

/// Builds a case photo widget from the authenticated binary endpoint, or a
/// clean fallback icon if not yet uploaded or loading.
Widget buildCaseThumbnail({
  required BuildContext context,
  required CropCase cropCase,
}) {
  return DecoratedBox(
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
    ),
    child: const Center(child: Icon(Icons.eco_outlined, size: 32)),
  );
}
