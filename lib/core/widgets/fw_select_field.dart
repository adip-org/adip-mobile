import 'package:material_ui/material_ui.dart';

import '../../app/theme/fw_colors.dart';
import '../../app/theme/fw_radius.dart';
import '../../app/theme/fw_spacing.dart';

/// Labelled select field matching the sign-up picker UI (docs/DESIGN.md).
///
/// Opens a modal bottom sheet built by [sheetBuilder]. Works both inside a
/// `Form` (with [validator]) and as a controlled picker (updating [value] /
/// [initialValue]). Minimum touch target is 48dp.
class FwSelectField<T> extends FormField<T> {
  FwSelectField({
    super.key,
    required this.label,
    required this.hint,
    required this.itemLabel,
    required this.sheetBuilder,
    T? value,
    T? initialValue,
    this.leadingIcon,
    this.tapKey,
    this.externalErrorText,
    super.validator,
    super.enabled,
    ValueChanged<T>? onChanged,
  }) : assert(
         value == null || initialValue == null,
         'Provide either value or initialValue, not both.',
       ),
       super(
         initialValue: value ?? initialValue,
         builder: (state) {
           final context = state.context;
           final text = Theme.of(context).textTheme;
           final current = state.value;
           final error = state.errorText ?? externalErrorText;
           final isEnabled = state.widget.enabled;
           final shownText = current != null ? itemLabel(current) : hint;

           return Column(
             crossAxisAlignment: CrossAxisAlignment.stretch,
             children: [
               Text(label, style: text.labelMedium),
               const SizedBox(height: FwSpacing.s2 - 2),
               Semantics(
                 button: true,
                 enabled: isEnabled,
                 label: '$label: $shownText',
                 child: Material(
                   color: isEnabled ? FwColors.surface : FwColors.mist,
                   shape: RoundedRectangleBorder(
                     borderRadius: FwRadius.controlAll,
                     side: BorderSide(
                       color: error != null ? FwColors.danger : FwColors.line,
                     ),
                   ),
                   child: InkWell(
                     key: tapKey,
                     borderRadius: FwRadius.controlAll,
                     onTap: isEnabled
                         ? () async {
                             final picked = await showModalBottomSheet<T>(
                               context: context,
                               isScrollControlled: true,
                               showDragHandle: true,
                               shape: const RoundedRectangleBorder(
                                 borderRadius: FwRadius.sheetTop,
                               ),
                               builder: sheetBuilder,
                             );
                             if (picked != null) {
                               state.didChange(picked);
                               onChanged?.call(picked);
                             }
                           }
                         : null,
                     child: ConstrainedBox(
                       constraints: const BoxConstraints(
                         minHeight: FwSpacing.touchTarget,
                       ),
                       child: Padding(
                         padding: const EdgeInsets.symmetric(
                           horizontal: 14,
                           vertical: 13,
                         ),
                         child: Row(
                           children: [
                             if (leadingIcon != null) ...[
                               Icon(
                                 leadingIcon,
                                 color: isEnabled
                                     ? FwColors.field
                                     : FwColors.line,
                                 size: 20,
                               ),
                               const SizedBox(width: FwSpacing.s3),
                             ],
                             Expanded(
                               child: ExcludeSemantics(
                                 child: Text(
                                   shownText,
                                   style: text.bodyMedium?.copyWith(
                                     color: current == null
                                         ? FwColors.inkSoft
                                         : FwColors.forest,
                                   ),
                                 ),
                               ),
                             ),
                             const SizedBox(width: FwSpacing.s2),
                             Icon(
                               Icons.expand_more,
                               color: isEnabled
                                   ? FwColors.inkSoft
                                   : FwColors.line,
                             ),
                           ],
                         ),
                       ),
                     ),
                   ),
                 ),
               ),
               if (error != null) ...[
                 const SizedBox(height: FwSpacing.s1),
                 Text(
                   error,
                   style: text.bodySmall?.copyWith(color: FwColors.danger),
                 ),
               ],
             ],
           );
         },
       );

  final String label;
  final String hint;
  final String Function(T item) itemLabel;
  final WidgetBuilder sheetBuilder;
  final IconData? leadingIcon;
  final Key? tapKey;

  /// Optional error text driven outside a `Form.validate()` call.
  final String? externalErrorText;

  @override
  FormFieldState<T> createState() => _FwSelectFieldState<T>();
}

class _FwSelectFieldState<T> extends FormFieldState<T> {
  @override
  void didUpdateWidget(covariant FormField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialValue != oldWidget.initialValue) {
      setValue(widget.initialValue);
    }
  }
}

/// Modal bottom sheet list used by [FwSelectField].
///
/// Shows loading, error + retry, optional search (when more than 8 items),
/// empty state, and selectable 52dp rows.
class FwSelectSheet<T> extends StatefulWidget {
  const FwSelectSheet({
    super.key,
    required this.title,
    required this.itemLabel,
    required this.searchHint,
    required this.noMatchesText,
    this.items,
    this.selected,
    this.isLoading = false,
    this.errorText,
    this.retryLabel,
    this.onRetry,
    this.onSelected,
  });

  final String title;
  final String Function(T item) itemLabel;
  final String searchHint;
  final String noMatchesText;
  final List<T>? items;
  final T? selected;
  final bool isLoading;
  final String? errorText;
  final String? retryLabel;
  final VoidCallback? onRetry;

  /// Called instead of closing the sheet with the tapped item, for sheets that
  /// step through levels (e.g. region › zone › woreda). Null = pop with item.
  final ValueChanged<T>? onSelected;

  @override
  State<FwSelectSheet<T>> createState() => _FwSelectSheetState<T>();
}

class _FwSelectSheetState<T> extends State<FwSelectSheet<T>> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final items = widget.items ?? const [];

    Widget content;
    if (widget.isLoading) {
      content = const Padding(
        padding: EdgeInsets.all(FwSpacing.s8),
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (widget.errorText != null) {
      content = Padding(
        padding: const EdgeInsets.all(FwSpacing.page),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.errorText!, textAlign: TextAlign.center),
            if (widget.onRetry != null && widget.retryLabel != null) ...[
              const SizedBox(height: FwSpacing.s3),
              OutlinedButton(
                onPressed: widget.onRetry,
                child: Text(widget.retryLabel!),
              ),
            ],
          ],
        ),
      );
    } else {
      final q = _query.trim().toLowerCase();
      final shown = q.isEmpty
          ? items
          : items
                .where(
                  (item) => widget.itemLabel(item).toLowerCase().contains(q),
                )
                .toList();
      content = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              FwSpacing.page,
              0,
              FwSpacing.page,
              FwSpacing.s2,
            ),
            child: Text(widget.title, style: text.titleMedium),
          ),
          if (items.length > 8)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                FwSpacing.page,
                0,
                FwSpacing.page,
                FwSpacing.s2,
              ),
              child: TextField(
                autofocus: false,
                decoration: InputDecoration(
                  hintText: widget.searchHint,
                  prefixIcon: const Icon(Icons.search),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
          if (shown.isEmpty)
            Padding(
              padding: const EdgeInsets.all(FwSpacing.page),
              child: Text(
                widget.noMatchesText,
                textAlign: TextAlign.center,
                style: text.bodyMedium,
              ),
            )
          else
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final item in shown)
                    ListTile(
                      minTileHeight: 52,
                      selected: widget.selected == item,
                      selectedColor: FwColors.field,
                      title: Text(widget.itemLabel(item)),
                      trailing: widget.selected == item
                          ? const Icon(Icons.check, color: FwColors.field)
                          : null,
                      onTap: () => widget.onSelected != null
                          ? widget.onSelected!(item)
                          : Navigator.pop(context, item),
                    ),
                ],
              ),
            ),
        ],
      );
    }

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom + FwSpacing.s4,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.75,
          ),
          child: content,
        ),
      ),
    );
  }
}
