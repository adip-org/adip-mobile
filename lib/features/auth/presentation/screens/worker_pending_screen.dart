import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router.dart';
import '../../../../l10n/app_localizations.dart';
import '../widgets/outcome_layout.dart';

/// A05: extension worker sign-up was sent; the office must approve it.
class WorkerPendingScreen extends StatelessWidget {
  const WorkerPendingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return OutcomeLayout(
      image: 'assets/brand/extension_worker.jpg',
      imageLabel: l10n.authWorkerPhotoLabel,
      cardIcon: Icons.hourglass_top_rounded,
      cardTitle: l10n.a05CardTitle,
      cardSubtitle: l10n.a05CardSubtitle,
      title: l10n.a05Title,
      subtitle: l10n.a05Subtitle,
      sectionTitle: l10n.a05Next,
      items: [
        OutcomeItem(
          icon: Icons.send_outlined,
          title: l10n.a05Step1,
          done: true,
        ),
        OutcomeItem(icon: Icons.badge_outlined, title: l10n.a05Step2),
        OutcomeItem(icon: Icons.login_rounded, title: l10n.a05Step3),
      ],
      note: l10n.a05Note,
      actionLabel: l10n.a05BackToSignIn,
      onAction: () => context.go(Routes.login),
    );
  }
}
