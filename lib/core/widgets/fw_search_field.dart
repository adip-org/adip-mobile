import 'package:material_ui/material_ui.dart';

import '../../app/theme/fw_colors.dart';
import '../../app/theme/fw_spacing.dart';

/// Whether [cropName] matches a client-side list search [query].
///
/// Matching is a case-insensitive substring check on the crop name only.
/// An empty or whitespace-only query matches everything, so clearing the
/// search restores the full (already loaded) list.
bool matchesCropNameSearch(String cropName, String query) {
  final needle = query.trim().toLowerCase();
  if (needle.isEmpty) return true;
  return cropName.toLowerCase().contains(needle);
}

/// Search input for list screens (F03 My cases, E02 referral queue).
///
/// Client-side only: it filters items the screen has already loaded and
/// never calls a repository or Dio. The clear button appears while the
/// field has text and reports the empty query through [onChanged].
class FwSearchField extends StatefulWidget {
  const FwSearchField({
    super.key,
    required this.controller,
    required this.hint,
    required this.clearLabel,
    required this.onChanged,
  });

  static const fieldKey = Key('fw-search-field');
  static const clearKey = Key('fw-search-clear');

  final TextEditingController controller;
  final String hint;
  final String clearLabel;
  final ValueChanged<String> onChanged;

  @override
  State<FwSearchField> createState() => _FwSearchFieldState();
}

class _FwSearchFieldState extends State<FwSearchField> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(FwSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      widget.controller.addListener(_onControllerChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  void _clear() {
    widget.controller.clear();
    widget.onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final hasText = widget.controller.text.isNotEmpty;
    return TextField(
      key: FwSearchField.fieldKey,
      controller: widget.controller,
      onChanged: widget.onChanged,
      textInputAction: TextInputAction.search,
      autocorrect: false,
      style: Theme.of(
        context,
      ).textTheme.bodyMedium?.copyWith(color: FwColors.forest),
      decoration: InputDecoration(
        hintText: widget.hint,
        prefixIcon: const Icon(Icons.search, color: FwColors.inkSoft),
        suffixIcon: hasText
            ? IconButton(
                key: FwSearchField.clearKey,
                tooltip: widget.clearLabel,
                color: FwColors.inkSoft,
                constraints: const BoxConstraints(
                  minWidth: FwSpacing.touchTarget,
                  minHeight: FwSpacing.touchTarget,
                ),
                icon: const Icon(Icons.close),
                onPressed: _clear,
              )
            : null,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: FwSpacing.s3,
          vertical: FwSpacing.s3,
        ),
      ),
    );
  }
}
