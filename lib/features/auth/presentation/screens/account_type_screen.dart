import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_radius.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../core/widgets/fw_brand_header.dart';
import '../../../../core/widgets/fw_choice_card.dart';
import '../../../../l10n/app_localizations.dart';
import 'sign_up_screen.dart';

/// A02: choose farmer or extension worker, then continue to A03.
class AccountTypeScreen extends StatefulWidget {
  const AccountTypeScreen({super.key});

  static const continueKey = Key('a02-continue');

  @override
  State<AccountTypeScreen> createState() => _AccountTypeScreenState();
}

class _AccountTypeScreenState extends State<AccountTypeScreen> {
  SignUpRole _role = SignUpRole.farmer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: IntrinsicHeight(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Stack(
                    children: [
                      FwBrandHeader(
                        title: l10n.appName,
                        tagline: l10n.appTagline,
                        photoLabel: l10n.appTagline,
                        height: 200,
                      ),
                      SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.all(FwSpacing.s3),
                          child: IconButton.filled(
                            tooltip: l10n.back,
                            style: IconButton.styleFrom(
                              backgroundColor: FwColors.photoScrim,
                              foregroundColor: FwColors.mist,
                            ),
                            icon: const Icon(Icons.arrow_back),
                            onPressed: () => context.go(Routes.login),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: Transform.translate(
                      offset: const Offset(0, -FwSpacing.s6),
                      child: DecoratedBox(
                        decoration: const BoxDecoration(
                          color: FwColors.mist,
                          borderRadius: FwRadius.sheetTop,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            FwSpacing.page,
                            FwSpacing.s5,
                            FwSpacing.page,
                            FwSpacing.s6,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(l10n.a02Title, style: text.headlineSmall),
                              const SizedBox(height: FwSpacing.s1),
                              Text(l10n.a02Subtitle, style: text.bodyMedium),
                              const SizedBox(height: FwSpacing.s3),
                              Text(l10n.a02Step, style: text.labelSmall),
                              const SizedBox(height: FwSpacing.s3),
                              FwChoiceCard(
                                title: l10n.a02FarmerTitle,
                                body: l10n.a02FarmerBody,
                                selected: _role == SignUpRole.farmer,
                                onTap: () =>
                                    setState(() => _role = SignUpRole.farmer),
                              ),
                              const SizedBox(height: FwSpacing.s2),
                              FwChoiceCard(
                                title: l10n.a02WorkerTitle,
                                body: l10n.a02WorkerBody,
                                note: l10n.a02WorkerNote,
                                selected: _role == SignUpRole.extensionWorker,
                                onTap: () => setState(
                                  () => _role = SignUpRole.extensionWorker,
                                ),
                              ),
                              const Spacer(),
                              const SizedBox(height: FwSpacing.s6),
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
                                  Text(
                                    l10n.a02HaveAccount,
                                    style: text.bodySmall,
                                  ),
                                  TextButton(
                                    onPressed: () => context.go(Routes.login),
                                    child: Text(l10n.a02SignIn),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
