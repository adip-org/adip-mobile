import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/fw_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/widgets/sign_out_button.dart';

/// E01 placeholder (owner: Eyobed). Exists so auth can route an expert somewhere.
/// Replace with the real expert dashboard using the add-screen skill.
class ExpertHomeScreen extends StatelessWidget {
  const ExpertHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appName),
        actions: const [SignOutButton()],
      ),
      body: Padding(
        padding: const EdgeInsets.all(FwSpacing.page),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.signedInAs(l10n.roleExpert),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: FwSpacing.s2),
            Text(l10n.homePlaceholderExpert),
          ],
        ),
      ),
    );
  }
}
