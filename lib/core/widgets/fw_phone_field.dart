import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/fw_colors.dart';
import '../../app/theme/fw_radius.dart';
import '../../app/theme/fw_spacing.dart';

/// Ethiopian mobile numbers only: +251 then 9 digits starting with 9 or 7.
abstract final class EthiopianMobile {
  static const prefix = '+251';
  static const length = 9;

  /// Digits the user typed after +251 (spaces removed).
  static String digits(String text) => text.replaceAll(RegExp(r'\D'), '');

  /// True for a complete 9-digit number starting with 9 or 7.
  static bool isComplete(String text) =>
      RegExp(r'^[79]\d{8}$').hasMatch(digits(text));

  /// "+2519XXXXXXXX" / "+2517XXXXXXXX", or null when incomplete.
  static String? e164(String text) =>
      isComplete(text) ? '$prefix${digits(text)}' : null;
}

/// Keeps only digits, refuses a first digit other than 9 or 7, caps at 9
/// digits, and shows them as "911 223 344".
class EthiopianMobileFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = EthiopianMobile.digits(newValue.text);
    // Pasting "0911…" or "251911…" still works: drop the 0 / 251 prefix.
    if (digits.startsWith('251') && digits.length > EthiopianMobile.length) {
      digits = digits.substring(3);
    } else if (digits.startsWith('0')) {
      digits = digits.substring(1);
    }
    if (digits.isNotEmpty && !RegExp('^[79]').hasMatch(digits)) {
      return oldValue;
    }
    if (digits.length > EthiopianMobile.length) {
      digits = digits.substring(0, EthiopianMobile.length);
    }
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i == 3 || i == 6) buffer.write(' ');
      buffer.write(digits[i]);
    }
    final text = buffer.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Labelled Ethiopian mobile field: fixed "+251" prefix, 9 digits (9… or 7…).
class FwPhoneField extends StatelessWidget {
  const FwPhoneField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.helper,
    this.validator,
    this.onChanged,
    this.enabled = true,
    this.textInputAction = TextInputAction.next,
    this.fieldKey,
  });

  final String label;

  /// Placeholder after the prefix, e.g. "9XX XXX XXX".
  final String hint;
  final String? helper;
  final TextEditingController controller;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final bool enabled;
  final TextInputAction textInputAction;
  final Key? fieldKey;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: text.labelMedium),
        const SizedBox(height: FwSpacing.s2 - 2),
        TextFormField(
          key: fieldKey,
          controller: controller,
          enabled: enabled,
          keyboardType: TextInputType.phone,
          textInputAction: textInputAction,
          autofillHints: const [AutofillHints.telephoneNumberNational],
          inputFormatters: [EthiopianMobileFormatter()],
          validator: validator,
          onChanged: onChanged,
          style: text.bodyLarge?.copyWith(
            color: FwColors.forest,
            fontFeatures: const [FontFeature.tabularFigures()],
            letterSpacing: 0.5,
          ),
          decoration: InputDecoration(
            hintText: hint,
            helperText: helper,
            helperMaxLines: 2,
            errorMaxLines: 3,
            prefixIcon: Padding(
              padding: const EdgeInsets.fromLTRB(6, 6, 10, 6),
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: FwColors.fieldTint,
                  borderRadius: BorderRadius.all(
                    Radius.circular(FwRadius.control - 4),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      EthiopianMobile.prefix,
                      style: text.labelLarge?.copyWith(
                        color: FwColors.forest,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            prefixIconConstraints: const BoxConstraints(minHeight: 48),
          ),
        ),
      ],
    );
  }
}
