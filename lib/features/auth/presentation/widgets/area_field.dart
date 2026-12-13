import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_radius.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/auth_models.dart';
import '../providers/session_provider.dart';

/// One level of the region › zone › woreda picker (A03).
/// Opens a bottom sheet listing the children of [parentId] (regions when null),
/// with search, loading and error + retry states. Disabled until [enabled].
class AreaField extends FormField<AdminArea> {
  AreaField({
    super.key,
    required String label,
    required String hint,
    required String? parentId,
    Key? tapKey,
    super.validator,
    super.enabled,
    super.initialValue,
    ValueChanged<AdminArea>? onChanged,
  }) : super(
         builder: (state) {
           final context = state.context;
           final text = Theme.of(context).textTheme;
           final value = state.value;
           final error = state.errorText;
           final enabled = state.widget.enabled;
           return Column(
             crossAxisAlignment: CrossAxisAlignment.stretch,
             children: [
               Text(label, style: text.labelMedium),
               const SizedBox(height: FwSpacing.s2 - 2),
               Semantics(
                 button: true,
                 enabled: enabled,
                 label: '$label: ${value?.name ?? hint}',
                 child: Material(
                   color: enabled ? FwColors.surface : FwColors.mist,
                   shape: RoundedRectangleBorder(
                     borderRadius: FwRadius.controlAll,
                     side: BorderSide(
                       color: error != null ? FwColors.danger : FwColors.line,
                     ),
                   ),
                   child: InkWell(
                     key: tapKey,
                     borderRadius: FwRadius.controlAll,
                     onTap: enabled
                         ? () async {
                             final picked =
                                 await showModalBottomSheet<AdminArea>(
                                   context: context,
                                   isScrollControlled: true,
                                   showDragHandle: true,
                                   shape: const RoundedRectangleBorder(
                                     borderRadius: FwRadius.sheetTop,
                                   ),
                                   builder: (_) => _AreaSheet(
                                     title: hint,
                                     parentId: parentId,
                                   ),
                                 );
                             if (picked != null) {
                               state.didChange(picked);
                               onChanged?.call(picked);
                             }
                           }
                         : null,
                     child: ConstrainedBox(
                       constraints: const BoxConstraints(minHeight: 48),
                       child: Padding(
                         padding: const EdgeInsets.symmetric(
                           horizontal: 14,
                           vertical: 13,
                         ),
                         child: Row(
                           children: [
                             Expanded(
                               child: ExcludeSemantics(
                                 child: Text(
                                   value?.name ?? hint,
                                   style: text.bodyMedium?.copyWith(
                                     color: value == null
                                         ? FwColors.inkSoft
                                         : FwColors.forest,
                                   ),
                                 ),
                               ),
                             ),
                             Icon(
                               Icons.expand_more,
                               color: enabled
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
}

class _AreaSheet extends ConsumerStatefulWidget {
  const _AreaSheet({required this.title, required this.parentId});

  final String title;
  final String? parentId;

  @override
  ConsumerState<_AreaSheet> createState() => _AreaSheetState();
}

class _AreaSheetState extends ConsumerState<_AreaSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final areas = ref.watch(areasProvider(widget.parentId));

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom + FwSpacing.s4,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.75,
          ),
          child: areas.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(FwSpacing.s8),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (_, _) => Padding(
              padding: const EdgeInsets.all(FwSpacing.page),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.a03AreasLoadFailed, textAlign: TextAlign.center),
                  const SizedBox(height: FwSpacing.s3),
                  OutlinedButton(
                    onPressed: () =>
                        ref.invalidate(areasProvider(widget.parentId)),
                    child: Text(l10n.a03WoredaRetry),
                  ),
                ],
              ),
            ),
            data: (items) {
              final q = _query.trim().toLowerCase();
              final shown = q.isEmpty
                  ? items
                  : items
                        .where((a) => a.name.toLowerCase().contains(q))
                        .toList();
              return Column(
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
                          hintText: l10n.a03Search,
                          prefixIcon: const Icon(Icons.search),
                        ),
                        onChanged: (v) => setState(() => _query = v),
                      ),
                    ),
                  if (shown.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(FwSpacing.page),
                      child: Text(
                        l10n.a03NoMatches,
                        textAlign: TextAlign.center,
                        style: text.bodyMedium,
                      ),
                    )
                  else
                    Flexible(
                      child: ListView(
                        shrinkWrap: true,
                        children: [
                          for (final area in shown)
                            ListTile(
                              minTileHeight: 52,
                              title: Text(area.name),
                              onTap: () => Navigator.pop(context, area),
                            ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
