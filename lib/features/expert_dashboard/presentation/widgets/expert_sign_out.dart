import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/providers/session_provider.dart';
import '../../../report_management/presentation/providers/report_providers.dart';

/// Sign-out confirmation for extension workers (E05-signout). Also clears
/// cached report exports from the device.
Future<void> confirmExpertSignOut(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.signOutDialogTitle),
      content: Text(l10n.signOutDialogBody),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.signOutStaySignedIn),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.signOut),
        ),
      ],
    ),
  );
  if (confirmed == true) {
    await ref.read(reportFileSharerProvider).clearCachedReports();
    await ref.read(sessionProvider.notifier).signOut();
  }
}
