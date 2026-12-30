import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../core/network/app_failure.dart';
import '../../../../core/widgets/fw_brand_lockup.dart';
import '../../../../core/widgets/fw_field_video_background.dart';
import '../../../../core/widgets/fw_hero_layout.dart';
import '../../../../core/widgets/fw_language_button.dart';
import '../../../../core/widgets/fw_message_banner.dart';
import '../../../../core/widgets/fw_phone_field.dart';
import '../../../../core/widgets/fw_text_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/session_provider.dart';

/// A01: shared sign-in for farmers and extension workers, with a link to sign-up (A02).
/// States: default, submitting, A01-error (wrong credentials), A01-expired,
/// rate-limited, offline. The server decides the role; routing follows it.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  static const phoneFieldKey = Key('a01-phone');
  static const passwordFieldKey = Key('a01-password');
  static const submitKey = Key('a01-submit');
  static const createAccountKey = Key('a01-create-account');
  static const forgotPasswordKey = Key('a01-forgot-password');

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _submitting = false;
  AppFailure? _failure;

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() => _failure = null);
    if (!(_form.currentState?.validate() ?? false)) return;

    setState(() => _submitting = true);
    TextInput.finishAutofillContext();
    final failure = await ref
        .read(sessionProvider.notifier)
        .login(
          phone: EthiopianMobile.e164(_phone.text)!,
          password: _password.text,
        );
    if (!mounted) return;
    setState(() {
      _submitting = false;
      _failure = failure;
      // Keep the phone; clear the password after a failed attempt.
      if (failure != null) _password.clear();
    });
  }

  String? _bannerText(AppLocalizations l10n, bool expired) {
    final f = _failure;
    if (f == null) return expired ? l10n.a01ErrorExpired : null;
    return switch (f.kind) {
      FailureKind.unauthorized ||
      FailureKind.validation => l10n.a01ErrorInvalid,
      FailureKind.rateLimited => l10n.a01ErrorRateLimited,
      FailureKind.unavailable => l10n.a01ErrorUnavailable,
      FailureKind.forbidden when f.code == 'ACCOUNT_PENDING_APPROVAL' =>
        l10n.a01ErrorPending,
      FailureKind.forbidden => l10n.a01ErrorUnsupported,
      _ => l10n.a01ErrorUnknown,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final session = ref.watch(sessionProvider);
    final expired = session is SignedOut && session.expired;
    final banner = _bannerText(l10n, expired);

    return Scaffold(
      body: AutofillGroup(
        child: Form(
          key: _form,
          child: FwHeroLayout(
            heroFraction: 0.4,
            heroMinHeight: 240,
            heroMaxHeight: 360,
            background: FwFieldVideoBackground(semanticLabel: l10n.appTagline),
            heroOverlay: FwBrandLockup(
              title: l10n.appName,
              tagline: l10n.appTagline,
              markSize: 64,
            ),
            title: l10n.a01Title,
            body: l10n.a01Subtitle,
            content: [
              if (banner != null) ...[
                FwMessageBanner(message: banner),
                const SizedBox(height: FwSpacing.s4),
              ],
              FwPhoneField(
                fieldKey: LoginScreen.phoneFieldKey,
                label: l10n.a01PhoneLabel,
                hint: l10n.phoneHint,
                controller: _phone,
                enabled: !_submitting,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return l10n.a01PhoneRequired;
                  }
                  return EthiopianMobile.isComplete(v)
                      ? null
                      : l10n.phoneIncomplete;
                },
              ),
              const SizedBox(height: FwSpacing.s4),
              FwTextField(
                fieldKey: LoginScreen.passwordFieldKey,
                label: l10n.a01PasswordLabel,
                hint: l10n.a01PasswordHint,
                controller: _password,
                enabled: !_submitting,
                obscurable: true,
                showLabel: l10n.a01ShowPassword,
                hideLabel: l10n.a01HidePassword,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onSubmitted: (_) => _submit(),
                validator: (v) =>
                    (v == null || v.isEmpty) ? l10n.a01PasswordRequired : null,
              ),
            ],
            actions: [
              FilledButton(
                key: LoginScreen.submitKey,
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? Semantics(
                        label: l10n.a01Submit,
                        child: const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: FwColors.surface,
                          ),
                        ),
                      )
                    : Text(l10n.a01Submit),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  key: LoginScreen.forgotPasswordKey,
                  onPressed: _submitting
                      ? null
                      : () => context.go(Routes.passwordReset),
                  child: Text(l10n.a01ForgotPassword),
                ),
              ),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(l10n.a01NewHere, style: text.bodySmall),
                  TextButton(
                    key: LoginScreen.createAccountKey,
                    onPressed: _submitting
                        ? null
                        : () => context.go(Routes.register),
                    child: Text(l10n.a01CreateAccount),
                  ),
                ],
              ),
              const Center(child: FwLanguageButton()),
            ],
          ),
        ),
      ),
    );
  }
}
