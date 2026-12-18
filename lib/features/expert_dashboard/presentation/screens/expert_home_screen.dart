import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_radius.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/widgets/sign_out_button.dart';
import '../../../report_management/presentation/providers/report_providers.dart';
import '../../../report_management/presentation/widgets/report_summary_tiles.dart';

/// E01 expert home screen (owner: Eyobed; hosts report-management summary widget).
class ExpertHomeScreen extends ConsumerWidget {
  const ExpertHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final summaryAsync = ref.watch(expertHomeSummaryProvider);

    return Scaffold(
      backgroundColor: FwColors.mist,
      appBar: AppBar(
        backgroundColor: FwColors.forest,
        foregroundColor: FwColors.mist,
        title: Text(l10n.appName),
        actions: const [SignOutButton()],
      ),
      body: Padding(
        padding: const EdgeInsets.all(FwSpacing.page),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.signedInAs(l10n.roleExpert),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: FwColors.forest,
              ),
            ),
            const SizedBox(height: FwSpacing.s2),
            Text(
              l10n.homePlaceholderExpert,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: FwColors.inkMuted,
              ),
            ),
            const SizedBox(height: FwSpacing.s5),
            DecoratedBox(
              decoration: BoxDecoration(
                color: FwColors.forest,
                borderRadius: FwRadius.cardAll,
              ),
              child: Padding(
                padding: const EdgeInsets.all(FwSpacing.s4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.e01SummaryHeading,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: FwColors.mist,
                      ),
                    ),
                    const SizedBox(height: FwSpacing.s3),
                    ReportSummaryTiles(
                      summary: summaryAsync.asData?.value,
                      onDark: true,
                    ),
                    const SizedBox(height: FwSpacing.s3),
                    FilledButton.icon(
                      onPressed: () => context.push(Routes.expertReports),
                      icon: const Icon(Icons.bar_chart_outlined),
                      label: Text(l10n.e01OpenReports),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
