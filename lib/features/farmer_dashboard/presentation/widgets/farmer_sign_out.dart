import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_radius.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/providers/session_provider.dart';

/// Shared F01-signout confirmation dialog used across farmer tabs.
Future<void> showFarmerSignOutDialog(
  BuildContext context,
  WidgetRef ref,
) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: FwColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(FwRadius.sheet),
        side: const BorderSide(color: FwColors.line),
      ),
      title: Text(l10n.signOutDialogTitle),
      content: Text(l10n.signOutDialogBody),
      actionsPadding: const EdgeInsets.fromLTRB(
        FwSpacing.s4,
        0,
        FwSpacing.s4,
        FwSpacing.s4,
      ),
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
    await ref.read(sessionProvider.notifier).signOut();
  }
}
