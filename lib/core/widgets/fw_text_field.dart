import 'package:material_ui/material_ui.dart';

import '../../app/theme/fw_colors.dart';
import '../../app/theme/fw_spacing.dart';

/// Labelled input: label above, helper/error below (docs/DESIGN.md → Inputs).
/// [obscurable] adds a show/hide toggle for passwords.
class FwTextField extends StatefulWidget {
  const FwTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.helper,
    this.errorText,
    this.onChanged,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.validator,
    this.onSubmitted,
    this.enabled = true,
    this.obscurable = false,
    this.minLines,
    this.maxLines = 1,
    this.showLabel,
    this.hideLabel,
    this.fieldKey,
  });

  final String label;
  final String? hint;

  /// Helper text under the field (replaced by the error when there is one).
  final String? helper;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;
  final bool obscurable;
  final int? minLines;
  final int? maxLines;
  final String? showLabel;
  final String? hideLabel;
  final Key? fieldKey;

  @override
  State<FwTextField> createState() => _FwTextFieldState();
}

class _FwTextFieldState extends State<FwTextField> {
  late bool _obscured = widget.obscurable;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.label, style: text.labelMedium),
        const SizedBox(height: FwSpacing.s2 - 2),
        TextFormField(
          key: widget.fieldKey,
          controller: widget.controller,
          enabled: widget.enabled,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          autofillHints: widget.autofillHints,
          obscureText: _obscured,
          minLines: widget.obscurable ? 1 : widget.minLines,
          maxLines: widget.obscurable ? 1 : widget.maxLines,
          enableSuggestions: !widget.obscurable,
          autocorrect: !widget.obscurable,
          validator: widget.validator,
          onFieldSubmitted: widget.onSubmitted,
          onChanged: widget.onChanged,
          style: text.bodyMedium?.copyWith(color: FwColors.forest),
          decoration: InputDecoration(
            hintText: widget.hint,
            helperText: widget.helper,
            errorText: widget.errorText,
            helperMaxLines: 2,
            errorMaxLines: 3,
            semanticCounterText: widget.label,
            suffixIcon: widget.obscurable
                ? IconButton(
                    tooltip: _obscured ? widget.showLabel : widget.hideLabel,
                    color: FwColors.inkSoft,
                    icon: Icon(
                      _obscured
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () => setState(() => _obscured = !_obscured),
                  )
                : null,
          ),
        ),
      ],
    );
  }
}
