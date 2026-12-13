import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../core/widgets/fw_brand_lockup.dart';
import '../../../../core/widgets/fw_choice_card.dart';
import '../../../../core/widgets/fw_field_video_background.dart';
import '../../../../core/widgets/fw_hero_layout.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/worker_sign_up_draft.dart';
import 'sign_up_screen.dart';

/// A02 (step 1 of 3): choose farmer or extension worker, then continue to A03.
class AccountTypeScreen extends ConsumerStatefulWidget {
  const AccountTypeScreen({super.key});

  static const continueKey = Key('a02-continue');

  @override
  ConsumerState<AccountTypeScreen> createState() => _AccountTypeScreenState();
}

class _AccountTypeScreenState extends ConsumerState<AccountTypeScreen> {
  SignUpRole _role = SignUpRole.farmer;

  void _toLogin() {
    ref.read(workerSignUpDraftProvider.notifier).clear();
    context.go(Routes.login);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: FwHeroLayout(
        pinHero: true,
        heroFraction: 0.34,
        heroMinHeight: 220,
        heroMaxHeight: 300,
        background: FwFieldVideoBackground(semanticLabel: l10n.appTagline),
        heroOverlay: FwBrandLockup(
          title: l10n.appName,
          tagline: l10n.appTagline,
          markSize: 56,
        ),
        leading: FwHeroIconButton(
          icon: Icons.arrow_back,
          tooltip: l10n.back,
          onPressed: _toLogin,
        ),
        progress: (current: 0, total: 3, label: l10n.a02Step),
        title: l10n.a02Title,
        body: l10n.a02Subtitle,
        content: [
          FwChoiceCard(
            title: l10n.a02FarmerTitle,
            body: l10n.a02FarmerBody,
            selected: _role == SignUpRole.farmer,
            onTap: () => setState(() => _role = SignUpRole.farmer),
          ),
          const SizedBox(height: FwSpacing.s2),
          FwChoiceCard(
            title: l10n.a02WorkerTitle,
            body: l10n.a02WorkerBody,
            note: l10n.a02WorkerNote,
            selected: _role == SignUpRole.extensionWorker,
            onTap: () => setState(() => _role = SignUpRole.extensionWorker),
          ),
        ],
        actions: [
          FilledButton(
            key: AccountTypeScreen.continueKey,
            onPressed: () => context.go(
              _role == SignUpRole.farmer
                  ? Routes.registerFarmer
                  : Routes.registerWorker,
            ),
            child: Text(l10n.a02Continue),
          ),
          const SizedBox(height: FwSpacing.s2),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(l10n.a02HaveAccount, style: text.bodySmall),
              TextButton(onPressed: _toLogin, child: Text(l10n.a02SignIn)),
            ],
          ),
        ],
      ),
    );
  }
}
