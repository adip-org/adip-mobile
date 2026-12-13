import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../providers/session_provider.dart';

/// Public auth widget: app-bar "Sign out" with the F01-signout confirmation.
/// Any role shell can use it.
class SignOutButton extends ConsumerWidget {
  const SignOutButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return IconButton(
      tooltip: l10n.signOut,
      icon: const Icon(Icons.logout),
      onPressed: () async {
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l10n.signOutDialogTitle),
            content: Text(l10n.signOutDialogBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l10n.cancel),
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
      },
    );
  }
}
