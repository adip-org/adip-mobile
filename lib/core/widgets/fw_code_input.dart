import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/fw_colors.dart';
import '../../app/theme/fw_spacing.dart';

/// Upper-cases and keeps only A–Z and 0–9, up to [length] characters.
class CodeCharactersFormatter extends TextInputFormatter {
  CodeCharactersFormatter(this.length);

  final int length;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var text = newValue.text.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');
    if (text.length > length) text = text.substring(0, length);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Code entry as boxes: `[][][][] – [][][][]` for an 8-character invite code.
///
/// One hidden text field receives the keyboard, so typing auto-advances,
/// backspace goes back and pasting a whole code ("k7qm-3xpa") fills every box.
/// [controller] holds the raw characters without the dash.
class FwCodeInput extends StatefulWidget {
  const FwCodeInput({
    super.key,
    required this.controller,
    required this.semanticLabel,
    this.length = 8,
    this.groupSize = 4,
    this.errorText,
    this.enabled = true,
    this.autofocus = false,
    this.onChanged,
    this.onCompleted,
    this.fieldKey,
  });

  final TextEditingController controller;

  /// Read by screen readers (pass an ARB string).
  final String semanticLabel;
  final int length;
  final int groupSize;
  final String? errorText;
  final bool enabled;
  final bool autofocus;
  final ValueChanged<String>? onChanged;

  /// Called once all boxes are filled.
  final ValueChanged<String>? onCompleted;

  /// Key on the hidden text field (for tests).
  final Key? fieldKey;

  @override
  State<FwCodeInput> createState() => _FwCodeInputState();
}

class _FwCodeInputState extends State<FwCodeInput> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_rebuild);
    widget.controller.addListener(_rebuild);
  }

  @override
  void didUpdateWidget(covariant FwCodeInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_rebuild);
      widget.controller.addListener(_rebuild);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_rebuild);
    _focus.dispose();
    super.dispose();
  }

  void _rebuild() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final value = widget.controller.text;
    final hasError = widget.errorText != null;

    Widget box(int i) {
      final char = i < value.length ? value[i] : '';
      final active =
          _focus.hasFocus &&
          (i == value.length ||
              (value.length == widget.length && i == widget.length - 1));
      final borderColor = hasError
          ? FwColors.danger
          : active
          ? FwColors.field
          : FwColors.line;
      return Expanded(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: widget.enabled ? FwColors.surface : FwColors.mist,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: borderColor, width: active ? 2 : 1),
          ),
          child: Text(
            char,
            style: text.titleLarge?.copyWith(
              color: FwColors.forest,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      );
    }

    final boxes = <Widget>[];
    for (var i = 0; i < widget.length; i++) {
      if (i > 0 && i % widget.groupSize == 0) {
        boxes.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: FwSpacing.s2),
            child: Text(
              '–',
              style: text.titleLarge?.copyWith(color: FwColors.inkSoft),
            ),
          ),
        );
      } else if (i > 0) {
        boxes.add(const SizedBox(width: 6));
      }
      boxes.add(box(i));
    }

    return Semantics(
      textField: true,
      label: widget.semanticLabel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.enabled ? _focus.requestFocus : null,
            child: Stack(
              children: [
                ExcludeSemantics(child: Row(children: boxes)),
                // The real input: invisible, but focusable and pasteable.
                Positioned.fill(
                  child: Opacity(
                    opacity: 0,
                    child: TextField(
                      key: widget.fieldKey,
                      controller: widget.controller,
                      focusNode: _focus,
                      enabled: widget.enabled,
                      autofocus: widget.autofocus,
                      showCursor: false,
                      autocorrect: false,
                      enableSuggestions: false,
                      keyboardType: TextInputType.visiblePassword,
                      textCapitalization: TextCapitalization.characters,
                      inputFormatters: [CodeCharactersFormatter(widget.length)],
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        filled: false,
                        counterText: '',
                      ),
                      onChanged: (v) {
                        widget.onChanged?.call(v);
                        if (v.length == widget.length) {
                          widget.onCompleted?.call(v);
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (hasError) ...[
            const SizedBox(height: FwSpacing.s2),
            Text(
              widget.errorText!,
              style: text.bodySmall?.copyWith(color: FwColors.danger),
            ),
          ],
        ],
      ),
    );
  }
}
