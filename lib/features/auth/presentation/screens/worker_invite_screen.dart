import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../core/network/app_failure.dart';
import '../../../../core/widgets/fw_code_input.dart';
import '../../../../core/widgets/fw_hero_layout.dart';
import '../../../../core/widgets/fw_message_banner.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/auth_models.dart';
import '../providers/session_provider.dart';
import '../providers/worker_sign_up_draft.dart';

/// A03-invite (step 3 of 3): the extension worker enters the single-use invite
/// code their office gave them, after their details. The account is created
/// here, in one request with the details, then A05 (waiting for approval).
class WorkerInviteScreen extends ConsumerStatefulWidget {
  const WorkerInviteScreen({super.key});

  static const codeKey = Key('a03-invite-code');
  static const submitKey = Key('a03-invite-submit');

  @override
  ConsumerState<WorkerInviteScreen> createState() => _WorkerInviteScreenState();
}

class _WorkerInviteScreenState extends ConsumerState<WorkerInviteScreen> {
  static const _length = 8;
  final _code = TextEditingController();
  bool _submitting = false;
  String? _codeError;
  String? _banner;

  @override
  void initState() {
    super.initState();
    // Without details (e.g. the app was restarted) start from the details step.
    if (ref.read(workerSignUpDraftProvider) == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go(Routes.registerWorker);
      });
    }
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  /// Back keeps the draft, so the details step is refilled.
  void _back() => context.go(Routes.registerWorker);

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final draft = ref.read(workerSignUpDraftProvider);
    if (_submitting || draft == null) return;
    if (_code.text.length < _length) {
      setState(() => _codeError = l10n.a03InviteIncomplete);
      return;
    }

    setState(() {
      _submitting = true;
      _codeError = null;
      _banner = null;
    });
    final raw = _code.text;
    final input = SignUpInput(
      fullName: draft.input.fullName,
      phone: draft.input.phone,
      woredaId: draft.input.woredaId,
      password: draft.input.password,
      inviteCode: '${raw.substring(0, 4)}-${raw.substring(4)}',
    );

    try {
      await ref.read(authRepositoryProvider).registerExtensionWorker(input);
      ref.read(workerSignUpDraftProvider.notifier).clear();
      if (mounted) context.go(Routes.registerPending);
    } on AppFailure catch (f) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _applyFailure(f, l10n);
      });
    }
  }

  void _applyFailure(AppFailure f, AppLocalizations l10n) {
    if (f.fieldErrors.containsKey('inviteCode')) {
      _codeError = l10n.a03InviteInvalid;
      _code.clear();
      return;
    }
    // Problems with the details: say so; Back returns to the details step.
    if (f.code == 'PHONE_TAKEN') {
      _banner = l10n.a03PhoneTaken;
      return;
    }
    if (f.kind == FailureKind.validation && f.fieldErrors.isNotEmpty) {
      _banner = f.fieldErrors.containsKey('phone')
          ? l10n.a03PhoneInvalid
          : f.fieldErrors.values.first.first;
      return;
    }
    _banner = switch (f.kind) {
      FailureKind.rateLimited => l10n.a01ErrorRateLimited,
      FailureKind.unavailable => l10n.a01ErrorUnavailable,
      _ => l10n.a01ErrorUnknown,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        body: FwHeroLayout(
          pinHero: true,
          heroFraction: 0.3,
          heroMinHeight: 200,
          heroMaxHeight: 280,
          background: FwHeroImage(
            asset: 'assets/brand/extension_worker.jpg',
            semanticLabel: l10n.authWorkerPhotoLabel,
            alignment: const Alignment(0, -0.45),
          ),
          leading: FwHeroIconButton(
            icon: Icons.arrow_back,
            tooltip: l10n.back,
            onPressed: _back,
          ),
          card: FwDarkCard(
            child: FwDarkCardHeader(
              icon: Icons.key_outlined,
              title: l10n.a03WorkerTitle,
              subtitle: l10n.a03InviteStep,
            ),
          ),
          progress: (current: 2, total: 3, label: l10n.a03InviteStep),
          title: l10n.a03InviteTitle,
          body: l10n.a03InviteBody,
          content: [
            if (_banner != null) ...[
              FwMessageBanner(message: _banner!),
              const SizedBox(height: FwSpacing.s4),
            ],
            FwCodeInput(
              fieldKey: WorkerInviteScreen.codeKey,
              controller: _code,
              length: _length,
              semanticLabel: l10n.a03InviteSemantic,
              errorText: _codeError,
              enabled: !_submitting,
              autofocus: true,
              onChanged: (_) {
                if (_codeError != null) setState(() => _codeError = null);
              },
            ),
          ],
          actions: [
            FilledButton(
              key: WorkerInviteScreen.submitKey,
              onPressed: _submitting ? null : _submit,
              child: _submitting
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: FwColors.surface,
                      ),
                    )
                  : Text(l10n.a03SubmitWorker),
            ),
          ],
        ),
      ),
    );
  }
}
