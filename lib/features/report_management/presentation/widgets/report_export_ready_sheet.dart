import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_radius.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../core/widgets/fw_message_banner.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/report_models.dart';
import '../providers/report_providers.dart';

/// E04-ready bottom sheet displayed once the Excel export has downloaded.
class ReportExportReadySheet extends ConsumerWidget {
  const ReportExportReadySheet({
    super.key,
    required this.file,
    required this.totalCount,
  });

  final ReportExportFile file;
  final int totalCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final exportState = ref.watch(reportExportProvider);

    return SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(
          color: FwColors.surface,
          borderRadius: FwRadius.sheetTop,
        ),
        padding: const EdgeInsets.fromLTRB(
          FwSpacing.s5,
          FwSpacing.s3,
          FwSpacing.s5,
          FwSpacing.s5,
        ),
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
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: FwColors.fieldTint,
                    borderRadius: FwRadius.controlAll,
                  ),
                  child: const Icon(
                    Icons.table_view_outlined,
                    color: FwColors.field,
                  ),
                ),
                const SizedBox(width: FwSpacing.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.e04ExportReadyTitle,
                        style: textTheme.titleLarge?.copyWith(
                          color: FwColors.forest,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        file.filename,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: FwColors.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: FwSpacing.s3),
            Text(
              l10n.e04ExportReadyBody(totalCount),
              style: textTheme.bodyMedium?.copyWith(color: FwColors.inkMuted),
            ),
            if (exportState.failure != null) ...[
              const SizedBox(height: FwSpacing.s3),
              FwMessageBanner(
                message: l10n.e04ShareFailed,
                tone: FwBannerTone.danger,
              ),
            ],
            const SizedBox(height: FwSpacing.s5),
            FilledButton.icon(
              onPressed: exportState.isSharing
                  ? null
                  : () async {
                      final saved = await ref
                          .read(reportExportProvider.notifier)
                          .shareExport(file);
                      if (saved != null && context.mounted) {
                        Navigator.of(context).pop();
                      }
                    },
              icon: exportState.isSharing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: FwColors.surface,
                      ),
                    )
                  : const Icon(Icons.share_outlined),
              label: Text(l10n.e04ShareFile),
            ),
            const SizedBox(height: FwSpacing.s2),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.e04Done),
            ),
          ],
        ),
      ),
    );
  }
}
