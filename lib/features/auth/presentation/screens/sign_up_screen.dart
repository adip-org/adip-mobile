import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../core/network/app_failure.dart';
import '../../../../core/widgets/fw_hero_layout.dart';
import '../../../../core/widgets/fw_message_banner.dart';
import '../../../../core/widgets/fw_phone_field.dart';
import '../../../../core/widgets/fw_text_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/auth_models.dart';
import '../providers/session_provider.dart';
import '../providers/worker_sign_up_draft.dart';
import '../widgets/area_field.dart';

enum SignUpRole { farmer, extensionWorker }

/// A03 (step 2 of 3): sign-up details.
/// Farmer → account created and signed in → A04.
/// Extension worker → Continue → invite code step (A03-invite) → A05.
class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key, required this.role});

  final SignUpRole role;

  static const nameKey = Key('a03-name');
  static const phoneKey = Key('a03-phone');
  static const passwordKey = Key('a03-password');
  static const regionKey = Key('a03-region');
  static const zoneKey = Key('a03-zone');
  static const woredaKey = Key('a03-woreda');
  static const submitKey = Key('a03-submit');

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  AdminArea? _region;
  AdminArea? _zone;
  AdminArea? _woreda;
  bool _submitting = false;

  /// Errors from the server, shown on their fields until the user edits them.
  Map<String, String> _serverErrors = const {};
  String? _banner;

  bool get _isWorker => widget.role == SignUpRole.extensionWorker;

  @override
  void initState() {
    super.initState();
    // Coming back from the invite code step: refill what was entered.
    final draft = _isWorker ? ref.read(workerSignUpDraftProvider) : null;
    if (draft != null) {
      _name.text = draft.input.fullName;
      _phone.text = EthiopianMobileFormatter()
          .formatEditUpdate(
            TextEditingValue.empty,
            TextEditingValue(text: draft.input.phone),
          )
          .text;
      _password.text = draft.input.password;
      _region = draft.region;
      _zone = draft.zone;
      _woreda = draft.woreda;
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _phone, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _server(String field) => _serverErrors[field];

  void _clearServer(String field) {
    if (_serverErrors.containsKey(field)) {
      setState(() => _serverErrors = {..._serverErrors}..remove(field));
    }
  }

  void _back() {
    ref.read(workerSignUpDraftProvider.notifier).clear();
    context.go(Routes.register);
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() {
      _serverErrors = const {};
      _banner = null;
    });
    if (!(_form.currentState?.validate() ?? false)) return;

    final input = SignUpInput(
      fullName: _name.text,
      phone: EthiopianMobile.e164(_phone.text)!,
      woredaId: _woreda!.id,
      password: _password.text,
    );

    if (_isWorker) {
      // Step 3 collects the invite code; the account is created there.
      ref
          .read(workerSignUpDraftProvider.notifier)
          .save(
            WorkerDraft(
              input: input,
              region: _region!,
              zone: _zone!,
              woreda: _woreda!,
            ),
          );
      context.go(Routes.registerWorkerInvite);
      return;
    }

    setState(() => _submitting = true);
    TextInput.finishAutofillContext();
    // On success the session becomes Authenticated(welcome): the router shows A04.
    final failure = await ref
        .read(sessionProvider.notifier)
        .registerFarmer(input);
    if (!mounted || failure == null) return;
    setState(() {
      _submitting = false;
      _applyFailure(failure);
    });
    // Re-run validators so server field errors appear under their fields.
    if (_serverErrors.isNotEmpty) _form.currentState?.validate();
  }

  void _applyFailure(AppFailure failure) {
    final l10n = AppLocalizations.of(context);
    if (failure.code == 'PHONE_TAKEN') {
      _serverErrors = {'phone': l10n.a03PhoneTaken};
      return;
    }
    if (failure.kind == FailureKind.validation &&
        failure.fieldErrors.isNotEmpty) {
      _serverErrors = {
        for (final e in failure.fieldErrors.entries)
          if (e.value.isNotEmpty)
            e.key: e.key == 'phone' ? l10n.a03PhoneInvalid : e.value.first,
      };
      return;
    }
    _banner = switch (failure.kind) {
      FailureKind.rateLimited => l10n.a01ErrorRateLimited,
      FailureKind.unavailable => l10n.a01ErrorUnavailable,
      _ => l10n.a01ErrorUnknown,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        body: AutofillGroup(
          child: Form(
            key: _form,
            child: FwHeroLayout(
              pinHero: true,
              heroFraction: 0.26,
              heroMinHeight: 180,
              heroMaxHeight: 240,
              background: FwHeroImage(
                asset: _isWorker
                    ? 'assets/brand/extension_worker.jpg'
                    : 'assets/brand/farmer.jpg',
                semanticLabel: _isWorker
                    ? l10n.authWorkerPhotoLabel
                    : l10n.authFarmerPhotoLabel,
                alignment: const Alignment(0, -0.45),
              ),
              leading: FwHeroIconButton(
                icon: Icons.arrow_back,
                tooltip: l10n.back,
                onPressed: _back,
              ),
              card: FwDarkCard(
                child: FwDarkCardHeader(
                  icon: _isWorker
                      ? Icons.badge_outlined
                      : Icons.agriculture_outlined,
                  title: _isWorker ? l10n.a03WorkerTitle : l10n.a03FarmerTitle,
                  subtitle: l10n.a03Step,
                ),
              ),
              progress: (current: 1, total: 3, label: l10n.a03Step),
              title: l10n.a03DetailsTitle,
              body: l10n.a03DetailsBody,
              content: [
                if (_banner != null) ...[
                  FwMessageBanner(message: _banner!),
                  const SizedBox(height: FwSpacing.s4),
                ],
                FwTextField(
                  fieldKey: SignUpScreen.nameKey,
                  label: l10n.a03NameLabel,
                  hint: l10n.a03NameHint,
                  controller: _name,
                  enabled: !_submitting,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.name],
                  onChanged: (_) => _clearServer('fullName'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? l10n.a03NameRequired
                      : _server('fullName'),
                ),
                const SizedBox(height: FwSpacing.s4),
                FwPhoneField(
                  fieldKey: SignUpScreen.phoneKey,
                  label: l10n.a01PhoneLabel,
                  hint: l10n.phoneHint,
                  helper: l10n.phoneHelper,
                  controller: _phone,
                  enabled: !_submitting,
                  onChanged: (_) => _clearServer('phone'),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return l10n.a01PhoneRequired;
                    }
                    if (!EthiopianMobile.isComplete(v)) {
                      return l10n.phoneIncomplete;
                    }
                    return _server('phone');
                  },
                ),
                const SizedBox(height: FwSpacing.s4),
                // Region › zone › woreda. A new parent clears the levels below
                // (the ValueKey rebuilds the child field empty).
                AreaField(
                  tapKey: SignUpScreen.regionKey,
                  label: l10n.a03RegionLabel,
                  hint: l10n.a03RegionHint,
                  parentId: null,
                  initialValue: _region,
                  enabled: !_submitting,
                  onChanged: (r) => setState(() {
                    _region = r;
                    _zone = null;
                    _woreda = null;
                  }),
                  validator: (r) => r == null ? l10n.a03RegionRequired : null,
                ),
                const SizedBox(height: FwSpacing.s4),
                AreaField(
                  key: ValueKey('zone-${_region?.id}'),
                  tapKey: SignUpScreen.zoneKey,
                  label: l10n.a03ZoneLabel,
                  hint: l10n.a03ZoneHint,
                  parentId: _region?.id,
                  initialValue: _zone,
                  enabled: !_submitting && _region != null,
                  onChanged: (z) => setState(() {
                    _zone = z;
                    _woreda = null;
                  }),
                  validator: (z) => z == null ? l10n.a03ZoneRequired : null,
                ),
                const SizedBox(height: FwSpacing.s4),
                AreaField(
                  key: ValueKey('woreda-${_zone?.id}'),
                  tapKey: SignUpScreen.woredaKey,
                  label: _isWorker
                      ? l10n.a03WorkerWoredaLabel
                      : l10n.a03WoredaLabel,
                  hint: l10n.a03WoredaHint,
                  parentId: _zone?.id,
                  initialValue: _woreda,
                  enabled: !_submitting && _zone != null,
                  onChanged: (w) {
                    _woreda = w;
                    _clearServer('woredaId');
                  },
                  validator: (w) =>
                      w == null ? l10n.a03WoredaRequired : _server('woredaId'),
                ),
                const SizedBox(height: FwSpacing.s4),
                FwTextField(
                  fieldKey: SignUpScreen.passwordKey,
                  label: l10n.a01PasswordLabel,
                  hint: l10n.a03PasswordHint,
                  helper: l10n.a03PasswordHelper,
                  controller: _password,
                  enabled: !_submitting,
                  obscurable: true,
                  showLabel: l10n.a01ShowPassword,
                  hideLabel: l10n.a01HidePassword,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.newPassword],
                  onChanged: (_) => _clearServer('password'),
                  onSubmitted: (_) => _submit(),
                  validator: (v) => (v == null || v.length < 8)
                      ? l10n.a03PasswordTooShort
                      : _server('password'),
                ),
              ],
              actions: [
                FilledButton(
                  key: SignUpScreen.submitKey,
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
                      : Text(
                          _isWorker ? l10n.a03Continue : l10n.a03CreateFarmer,
                        ),
                ),
                if (!_isWorker) ...[
                  const SizedBox(height: FwSpacing.s3),
                  Text(
                    l10n.a03Terms,
                    textAlign: TextAlign.center,
                    style: text.bodySmall?.copyWith(color: FwColors.inkSoft),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
