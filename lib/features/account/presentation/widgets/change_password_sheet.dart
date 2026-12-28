import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../core/network/app_failure.dart';
import '../../../../core/widgets/fw_message_banner.dart';
import '../../../../core/widgets/fw_text_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/account_providers.dart';
import 'account_sheet.dart';

/// F08 / E07 "Change password" sheet. Closes with `true` after success.
class ChangePasswordSheet extends ConsumerStatefulWidget {
  const ChangePasswordSheet({super.key});

  static const currentKey = Key('f08-current');
  static const newKey = Key('f08-new');
  static const confirmKey = Key('f08-confirm');
  static const submitKey = Key('f08-submit');

  @override
  ConsumerState<ChangePasswordSheet> createState() =>
      _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends ConsumerState<ChangePasswordSheet> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();

  bool _saving = false;
  String? _banner;
  Map<String, String> _fieldErrors = const {};

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;
    setState(() {
      _fieldErrors = const {};
      _banner = null;
    });
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final failure = await ref
        .read(accountProfileProvider.notifier)
        .changePassword(currentPassword: _current.text, newPassword: _new.text);
    if (!mounted) return;
    if (failure == null) {
      Navigator.of(context).pop(true);
      return;
    }
    final l10n = AppLocalizations.of(context);
    setState(() {
      _saving = false;
      if (failure.fieldErrors.containsKey('currentPassword')) {
        _fieldErrors = {'currentPassword': l10n.f08CurrentWrong};
      } else if (failure.fieldErrors.containsKey('newPassword')) {
        _fieldErrors = {
          'newPassword': _new.text.length < 8
              ? l10n.f08TooShort
              : l10n.f08SameAsCurrent,
        };
      } else {
        _banner = failure.kind == FailureKind.rateLimited
            ? l10n.a01ErrorRateLimited
            : l10n.f08Error;
      }
    });
    _form.currentState?.validate();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    FwTextField password({
      required Key key,
      required String label,
      required String hint,
      required TextEditingController controller,
      required FormFieldValidator<String> validator,
      String? helper,
      bool last = false,
    }) => FwTextField(
      fieldKey: key,
      label: label,
      hint: hint,
      helper: helper,
      controller: controller,
      enabled: !_saving,
      obscurable: true,
      showLabel: l10n.a01ShowPassword,
      hideLabel: l10n.a01HidePassword,
      textInputAction: last ? TextInputAction.done : TextInputAction.next,
      onSubmitted: last ? (_) => _submit() : null,
      validator: validator,
    );

    return Form(
      key: _form,
      child: AccountSheetFrame(
        title: l10n.f08Title,
        children: [
          if (_banner != null) FwMessageBanner(message: _banner!),
          password(
            key: ChangePasswordSheet.currentKey,
            label: l10n.f08Current,
            hint: l10n.f08CurrentHint,
            controller: _current,
            validator: (v) => (v ?? '').isEmpty
                ? l10n.f08CurrentRequired
                : _fieldErrors['currentPassword'],
          ),
          password(
            key: ChangePasswordSheet.newKey,
            label: l10n.f08New,
            hint: l10n.f08NewHint,
            helper: l10n.f08NewHelper,
            controller: _new,
            validator: (v) => (v ?? '').length < 8
                ? l10n.f08TooShort
                : _fieldErrors['newPassword'],
          ),
          password(
            key: ChangePasswordSheet.confirmKey,
            label: l10n.f08Confirm,
            hint: l10n.f08ConfirmHint,
            controller: _confirm,
            last: true,
            validator: (v) => v != _new.text ? l10n.f08Mismatch : null,
          ),
          FilledButton(
            key: ChangePasswordSheet.submitKey,
            onPressed: _saving ? null : _submit,
            child: _saving
                ? const SizedBox.square(
                    dimension: FwSpacing.s5,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: FwColors.surface,
                    ),
                  )
                : Text(l10n.f08Submit),
          ),
        ],
      ),
    );
  }
}
