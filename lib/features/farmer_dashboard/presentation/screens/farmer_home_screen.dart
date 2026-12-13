import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/fw_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/widgets/sign_out_button.dart';

/// F01 placeholder (owner: Henok). Exists so auth can route a farmer somewhere.
/// Replace with the real farmer home using the add-screen skill.
class FarmerHomeScreen extends StatelessWidget {
  const FarmerHomeScreen({super.key});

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
              l10n.signedInAs(l10n.roleFarmer),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: FwSpacing.s2),
            Text(l10n.homePlaceholderFarmer),
          ],
        ),
      ),
    );
  }
}
