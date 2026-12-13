import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../core/network/app_failure.dart';
import '../../../../core/widgets/fw_message_banner.dart';
import '../../../../core/widgets/fw_text_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/auth_models.dart';
import '../providers/session_provider.dart';
import '../widgets/area_field.dart';

enum SignUpRole { farmer, extensionWorker }

/// A03 (farmer) and A03-worker (extension worker) sign-up form.
/// Farmer → signed in, A04. Worker → A05 waiting for approval.
class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key, required this.role});

  final SignUpRole role;

  static const nameKey = Key('a03-name');
  static const phoneKey = Key('a03-phone');
  static const inviteKey = Key('a03-invite');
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
  final _invite = TextEditingController();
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
  void dispose() {
    for (final c in [_name, _phone, _invite, _password]) {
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

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() {
      _serverErrors = const {};
      _banner = null;
    });
    if (!(_form.currentState?.validate() ?? false)) return;

    setState(() => _submitting = true);
    TextInput.finishAutofillContext();
    final input = SignUpInput(
      fullName: _name.text,
      phone: _phone.text,
      woredaId: _woreda!.id,
      password: _password.text,
      inviteCode: _isWorker ? _invite.text : null,
    );

    AppFailure? failure;
    if (_isWorker) {
      try {
        await ref.read(authRepositoryProvider).registerExtensionWorker(input);
      } on AppFailure catch (f) {
        failure = f;
      }
    } else {
      // On success the session becomes Authenticated(welcome) and the router shows A04.
      failure = await ref.read(sessionProvider.notifier).registerFarmer(input);
    }
    if (!mounted) return;

    if (failure == null) {
      if (_isWorker) context.go(Routes.registerPending);
      return;
    }
    setState(() {
      _submitting = false;
      _applyFailure(failure!);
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
      // Show the server's message on the matching field.
      _serverErrors = {
        for (final e in failure.fieldErrors.entries)
          if (e.value.isNotEmpty)
            e.key: switch (e.key) {
              'phone' => l10n.a03PhoneInvalid,
              'inviteCode' => l10n.a03InviteInvalid,
              _ => e.value.first,
            },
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

    return Scaffold(
      appBar: AppBar(
        backgroundColor: FwColors.mist,
        surfaceTintColor: FwColors.mist,
        leading: IconButton(
          tooltip: l10n.back,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(Routes.register),
        ),
        centerTitle: true,
        title: Column(
          children: [
            Text(
              _isWorker ? l10n.a03WorkerTitle : l10n.a03FarmerTitle,
              style: text.titleMedium?.copyWith(fontSize: 17),
            ),
            Text(l10n.a03Step, style: text.labelSmall),
          ],
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              FwSpacing.page,
              FwSpacing.s2,
              FwSpacing.page,
              FwSpacing.s6,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - FwSpacing.s8,
              ),
              child: IntrinsicHeight(
                child: AutofillGroup(
                  child: Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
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
                        FwTextField(
                          fieldKey: SignUpScreen.phoneKey,
                          label: l10n.a01PhoneLabel,
                          hint: l10n.a01PhoneHint,
                          controller: _phone,
                          enabled: !_submitting,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.telephoneNumber],
                          onChanged: (_) => _clearServer('phone'),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? l10n.a01PhoneRequired
                              : _server('phone'),
                        ),
                        const SizedBox(height: FwSpacing.s4),
                        // Region › zone › woreda. A new parent clears the levels below
                        // (the ValueKey rebuilds the child field empty).
                        AreaField(
                          tapKey: SignUpScreen.regionKey,
                          label: l10n.a03RegionLabel,
                          hint: l10n.a03RegionHint,
                          parentId: null,
                          enabled: !_submitting,
                          onChanged: (r) => setState(() {
                            _region = r;
                            _zone = null;
                            _woreda = null;
                          }),
                          validator: (r) =>
                              r == null ? l10n.a03RegionRequired : null,
                        ),
                        const SizedBox(height: FwSpacing.s4),
                        AreaField(
                          key: ValueKey('zone-${_region?.id}'),
                          tapKey: SignUpScreen.zoneKey,
                          label: l10n.a03ZoneLabel,
                          hint: l10n.a03ZoneHint,
                          parentId: _region?.id,
                          enabled: !_submitting && _region != null,
                          onChanged: (z) => setState(() {
                            _zone = z;
                            _woreda = null;
                          }),
                          validator: (z) =>
                              z == null ? l10n.a03ZoneRequired : null,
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
                          enabled: !_submitting && _zone != null,
                          onChanged: (w) {
                            _woreda = w;
                            _clearServer('woredaId');
                          },
                          validator: (w) => w == null
                              ? l10n.a03WoredaRequired
                              : _server('woredaId'),
                        ),
                        if (_isWorker) ...[
                          const SizedBox(height: FwSpacing.s4),
                          FwTextField(
                            fieldKey: SignUpScreen.inviteKey,
                            label: l10n.a03InviteLabel,
                            hint: l10n.a03InviteHint,
                            helper: l10n.a03InviteHelper,
                            controller: _invite,
                            enabled: !_submitting,
                            textInputAction: TextInputAction.next,
                            onChanged: (_) => _clearServer('inviteCode'),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? l10n.a03InviteRequired
                                : _server('inviteCode'),
                          ),
                        ],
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
                        const Spacer(),
                        const SizedBox(height: FwSpacing.s6),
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
                                  _isWorker
                                      ? l10n.a03SubmitWorker
                                      : l10n.a03CreateFarmer,
                                ),
                        ),
                        if (!_isWorker) ...[
                          const SizedBox(height: FwSpacing.s3),
                          Text(
                            l10n.a03Terms,
                            textAlign: TextAlign.center,
                            style: text.bodySmall?.copyWith(
                              color: FwColors.inkSoft,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
