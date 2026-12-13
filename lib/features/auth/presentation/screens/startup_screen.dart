import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../app/theme/fw_typography.dart';
import '../../../../core/widgets/fw_field_video_background.dart';
import '../../../../core/widgets/fw_logo_mark.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/session_provider.dart';

/// A00: splash while the session is checked; A00-retry when the check failed.
class StartupScreen extends ConsumerWidget {
  const StartupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final failed = ref.watch(sessionProvider) is SessionCheckFailed;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: FwColors.forest,
      body: Stack(
        fit: StackFit.expand,
        children: [
          FwFieldVideoBackground(semanticLabel: l10n.appTagline),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(FwSpacing.page),
              child: Column(
                children: [
                  const Spacer(),
                  const FwLogoMark(size: 96),
                  const SizedBox(height: FwSpacing.s3),
                  Text(
                    l10n.appName,
                    style: FwTypography.wordmark.copyWith(color: FwColors.mist),
                  ),
                  const SizedBox(height: FwSpacing.s2),
                  Text(
                    l10n.appTagline,
                    style: text.bodyMedium?.copyWith(color: FwColors.mist),
                  ),
                  const Spacer(),
                  if (!failed) ...[
                    Semantics(
                      label: l10n.a00CheckingLabel,
                      child: const SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: FwColors.mist,
                        ),
                      ),
                    ),
                    const SizedBox(height: FwSpacing.s3),
                    Text(
                      l10n.a00Checking,
                      style: text.bodySmall?.copyWith(color: FwColors.mist),
                    ),
                  ] else ...[
                    Text(
                      l10n.a00RetryMessage,
                      textAlign: TextAlign.center,
                      style: text.bodyMedium?.copyWith(color: FwColors.mist),
                    ),
                    const SizedBox(height: FwSpacing.s4),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () =>
                            ref.read(sessionProvider.notifier).retry(),
                        child: Text(l10n.a00TryAgain),
                      ),
                    ),
                    const SizedBox(height: FwSpacing.s2),
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: FwColors.mist,
                      ),
                      onPressed: () =>
                          ref.read(sessionProvider.notifier).signOut(),
                      child: Text(l10n.signOut),
                    ),
                  ],
                  const SizedBox(height: FwSpacing.s6),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
