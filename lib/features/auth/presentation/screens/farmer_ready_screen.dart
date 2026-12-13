import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../providers/session_provider.dart';
import '../widgets/outcome_layout.dart';

/// A04: shown once after farmer sign-up. "Go to home" → F01.
class FarmerReadyScreen extends ConsumerWidget {
  const FarmerReadyScreen({super.key});

  static const goHomeKey = Key('a04-go-home');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return OutcomeLayout(
      image: 'assets/brand/farmer.jpg',
      imageLabel: l10n.authFarmerPhotoLabel,
      cardIcon: Icons.check_rounded,
      cardTitle: l10n.a04CardTitle,
      cardSubtitle: l10n.a03FarmerTitle,
      title: l10n.a04Title,
      subtitle: l10n.a04Subtitle,
      sectionTitle: l10n.a04Next,
      items: [
        OutcomeItem(
          icon: Icons.photo_camera_outlined,
          title: l10n.a04Item1Title,
          body: l10n.a04Item1Body,
        ),
        OutcomeItem(
          icon: Icons.bolt_outlined,
          title: l10n.a04Item2Title,
          body: l10n.a04Item2Body,
        ),
        OutcomeItem(
          icon: Icons.support_agent_outlined,
          title: l10n.a04Item3Title,
          body: l10n.a04Item3Body,
        ),
      ],
      actionKey: goHomeKey,
      actionLabel: l10n.a04GoHome,
      // The router moves on to the farmer home once the welcome flag clears.
      onAction: () => ref.read(sessionProvider.notifier).dismissWelcome(),
    );
  }
}
