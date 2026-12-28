import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_radius.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../l10n/app_localizations.dart';

/// Opens one of the account bottom sheets (F07–F09 / E06–E08): Mist ground,
/// rounded top, drag handle, scrolls above the keyboard.
Future<T?> showAccountSheet<T>(BuildContext context, WidgetBuilder builder) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: FwColors.mist,
    shape: const RoundedRectangleBorder(borderRadius: FwRadius.sheetTop),
    builder: builder,
  );
}

/// Title row with a close button, then [children] in a padded scroll view.
class AccountSheetFrame extends StatelessWidget {
  const AccountSheetFrame({
    super.key,
    required this.title,
    required this.children,
    this.onClose,
  });

  static const closeKey = Key('account-sheet-close');

  final String title;
  final List<Widget> children;

  /// Defaults to closing the sheet. Null while submitting is not supported:
  /// the close button always works; callers ignore late results.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        FwSpacing.page,
        0,
        FwSpacing.page,
        MediaQuery.viewInsetsOf(context).bottom + FwSpacing.s6,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
              IconButton(
                key: closeKey,
                tooltip: l10n.sheetClose,
                iconSize: FwSpacing.s6,
                constraints: const BoxConstraints(
                  minWidth: FwSpacing.touchTarget,
                  minHeight: FwSpacing.touchTarget,
                ),
                color: FwColors.forest,
                onPressed: onClose ?? () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: FwSpacing.s2),
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: FwSpacing.s3 + 2),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// Read-only field (E06 staff ID / assigned woreda): Line-filled box.
class ReadOnlyAccountField extends StatelessWidget {
  const ReadOnlyAccountField({
    super.key,
    required this.label,
    required this.value,
    this.helper,
  });

  final String label;
  final String value;
  final String? helper;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: text.labelMedium),
          const SizedBox(height: FwSpacing.s2 - 2),
          Container(
            constraints: const BoxConstraints(minHeight: 52),
            alignment: AlignmentDirectional.centerStart,
            padding: const EdgeInsets.symmetric(
              horizontal: FwSpacing.s3 + 2,
              vertical: FwSpacing.s3,
            ),
            decoration: const BoxDecoration(
              color: FwColors.line,
              borderRadius: FwRadius.controlAll,
            ),
            child: Text(
              value,
              style: text.bodyMedium?.copyWith(color: FwColors.forest),
            ),
          ),
          if (helper != null) ...[
            const SizedBox(height: FwSpacing.s1),
            Text(
              helper!,
              style: text.bodySmall?.copyWith(color: FwColors.inkSoft),
            ),
          ],
        ],
      ),
    );
  }
}
