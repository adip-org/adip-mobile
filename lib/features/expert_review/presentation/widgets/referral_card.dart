import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_radius.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../core/widgets/fw_status_pill.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../crop_reporting/presentation/providers/crop_providers.dart';
import '../../../crop_reporting/presentation/widgets/case_photo_image.dart';
import '../../data/models/referral.dart';

/// Shared short label for a referral's reason code across E01, E02, and E03.
String referralReasonLabel(String? reason, AppLocalizations l10n) {
  return switch (reason) {
    'farmer_requested' => l10n.e02ReasonFarmerRequested,
    'ai_uncertain' => l10n.e02ReasonAiUncertain,
    'ai_unsupported' => l10n.e02ReasonAiUnsupported,
    'ai_failed' => l10n.e02ReasonAiFailed,
    _ => l10n.e03ReasonUnknown,
  };
}

/// Resolves the active worker's woreda display name, falling back safely.
String expertWoredaLabel(WidgetRef ref, AppLocalizations l10n) {
  final names = ref
      .watch(assignedLocationsProvider)
      .maybeWhen(
        data: (locations) => [for (final l in locations) l.woredaName],
        orElse: () => const <String>[],
      );
  return names.isEmpty ? l10n.e04AssignedWoreda : names.join(', ');
}

/// Shared referral photo card matching E01.dc.html and E02.dc.html.
class ReferralCard extends StatelessWidget {
  const ReferralCard({super.key, required this.item, required this.onTap});

  final ReferralSummary item;
  final VoidCallback onTap;

  static final _timeFormat = DateFormat('HH:mm');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final referredTime = _timeFormat.format(item.createdAt.toLocal());
    final reasonText = referralReasonLabel(item.reason, l10n);

    return Card(
      color: FwColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: FwRadius.cardAll,
        side: const BorderSide(color: FwColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 100,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 120),
                  child: ClipRect(
                    child: CasePhotoImage.byId(
                      caseId: item.caseId,
                      photoId: item.photoId,
                      fit: BoxFit.cover,
                      cacheWidth: 400,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(FwSpacing.s3),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${item.cropName}, ${item.shortRef}',
                        style: textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: FwSpacing.s2),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.e02ReferredLabel,
                                  style: textTheme.labelSmall?.copyWith(
                                    color: FwColors.inkSoft,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  referredTime,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: FwColors.forest,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const VerticalDivider(
                            width: FwSpacing.s4,
                            thickness: 1,
                            color: FwColors.line,
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.e02ReasonLabel,
                                  style: textTheme.labelSmall?.copyWith(
                                    color: FwColors.inkSoft,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  reasonText,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: FwColors.forest,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: FwSpacing.s2),
                      FwStatusPill(
                        label: item.isAnswered
                            ? l10n.e01Answered
                            : l10n.e02PendingReview,
                        tone: item.isAnswered
                            ? FwStatusTone.done
                            : FwStatusTone.attention,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
