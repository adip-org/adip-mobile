import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../core/network/app_failure.dart';
import '../../../../core/widgets/fw_message_banner.dart';
import '../../../../core/widgets/fw_phone_field.dart';
import '../../../../core/widgets/fw_text_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/session_provider.dart';

/// A06: forgot/reset password by SMS one-time code (CR-010).
/// Two steps on one screen: phone → code + new password. The wording is
/// deliberately generic ("if this phone number is registered…") and never
/// reveals whether the number has an account.
class PasswordResetScreen extends ConsumerStatefulWidget {
  const PasswordResetScreen({super.key});

  static const phoneFieldKey = Key('a06-phone');
  static const codeFieldKey = Key('a06-code');
  static const passwordFieldKey = Key('a06-password');
  static const submitKey = Key('a06-submit');
  static const resendKey = Key('a06-resend');

  @override
  ConsumerState<PasswordResetScreen> createState() =>
      _PasswordResetScreenState();
}

class _PasswordResetScreenState extends ConsumerState<PasswordResetScreen> {
  final _form = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  bool _codeRequested = false;
  bool _submitting = false;
  bool _done = false;
  AppFailure? _failure;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _requestCode() async {
    if (_submitting) return;
    setState(() => _failure = null);
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);
    try {
      await ref
          .read(authRepositoryProvider)
          .requestPasswordReset(phone: EthiopianMobile.e164(_phone.text)!);
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _codeRequested = true;
      });
    } on AppFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _failure = failure;
      });
    }
  }

  Future<void> _confirm() async {
    if (_submitting) return;
    setState(() => _failure = null);
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);
    TextInput.finishAutofillContext();
    try {
      await ref
          .read(authRepositoryProvider)
          .confirmPasswordReset(
            phone: EthiopianMobile.e164(_phone.text)!,
            code: _code.text.trim(),
            newPassword: _password.text,
          );
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _done = true;
        _password.clear();
        _code.clear();
      });
    } on AppFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _failure = failure;
      });
    }
  }

  String? _bannerText(AppLocalizations l10n) {
    if (_done) return l10n.a06Done;
    final f = _failure;
    if (f == null) return _codeRequested ? l10n.a06CodeSent : null;
    return switch (f.kind) {
      FailureKind.unauthorized || FailureKind.validation =>
        l10n.a06InvalidCode,
      FailureKind.rateLimited => l10n.a01ErrorRateLimited,
      FailureKind.unavailable => l10n.a01ErrorUnavailable,
      _ => l10n.a06Error,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final banner = _bannerText(l10n);

    return Scaffold(
      backgroundColor: FwColors.mist,
      appBar: AppBar(
        backgroundColor: FwColors.mist,
        leading: BackButton(onPressed: () => context.go(Routes.login)),
        title: Text(l10n.a06Title),
      ),
      body: AutofillGroup(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(FwSpacing.page),
            children: [
              Text(
                l10n.a06Subtitle,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: FwSpacing.s4),
              if (banner != null) ...[
                FwMessageBanner(message: banner),
                const SizedBox(height: FwSpacing.s4),
              ],
              FwPhoneField(
                fieldKey: PasswordResetScreen.phoneFieldKey,
                label: l10n.a01PhoneLabel,
                hint: l10n.phoneHint,
                controller: _phone,
                enabled: !_submitting && !_done,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return l10n.a01PhoneRequired;
                  }
                  return EthiopianMobile.isComplete(v)
                      ? null
                      : l10n.phoneIncomplete;
                },
              ),
              if (_codeRequested && !_done) ...[
                const SizedBox(height: FwSpacing.s4),
                FwTextField(
                  fieldKey: PasswordResetScreen.codeFieldKey,
                  label: l10n.a06CodeLabel,
                  hint: l10n.a06CodeHint,
                  controller: _code,
                  enabled: !_submitting,
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  validator: (v) =>
                      RegExp(r'^\d{6}$').hasMatch((v ?? '').trim())
                      ? null
                      : l10n.a06CodeRequired,
                ),
                const SizedBox(height: FwSpacing.s4),
                FwTextField(
                  fieldKey: PasswordResetScreen.passwordFieldKey,
                  label: l10n.f08New,
                  hint: l10n.f08NewHint,
                  controller: _password,
                  enabled: !_submitting,
                  obscurable: true,
                  showLabel: l10n.a01ShowPassword,
                  hideLabel: l10n.a01HidePassword,
                  helper: l10n.f08NewHelper,
                  autofillHints: const [AutofillHints.newPassword],
                  validator: (v) =>
                      (v == null || v.length < 8) ? l10n.f08TooShort : null,
                ),
              ],
              const SizedBox(height: FwSpacing.s4),
              if (_done)
                FilledButton(
                  key: PasswordResetScreen.submitKey,
                  onPressed: () => context.go(Routes.login),
                  child: Text(l10n.a06BackToSignIn),
                )
              else
                FilledButton(
                  key: PasswordResetScreen.submitKey,
                  onPressed: _submitting
                      ? null
                      : (_codeRequested ? _confirm : _requestCode),
                  child: Text(
                    _codeRequested ? l10n.a06Submit : l10n.a06SendCode,
                  ),
                ),
              if (_codeRequested && !_done)
                TextButton(
                  key: PasswordResetScreen.resendKey,
                  onPressed: _submitting ? null : _requestCode,
                  child: Text(l10n.a06Resend),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
