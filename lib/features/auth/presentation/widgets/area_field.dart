import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/fw_select_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/auth_models.dart';
import '../providers/session_provider.dart';

/// One level of the region › zone › woreda picker (A03).
/// Opens a bottom sheet listing the children of [parentId] (regions when null),
/// with search, loading and error + retry states. Disabled until [enabled].
class AreaField extends StatelessWidget {
  const AreaField({
    super.key,
    required this.label,
    required this.hint,
    required this.parentId,
    this.tapKey,
    this.validator,
    this.enabled = true,
    this.initialValue,
    this.onChanged,
  });

  final String label;
  final String hint;
  final String? parentId;
  final Key? tapKey;
  final FormFieldValidator<AdminArea>? validator;
  final bool enabled;
  final AdminArea? initialValue;
  final ValueChanged<AdminArea>? onChanged;

  @override
  Widget build(BuildContext context) {
    return FwSelectField<AdminArea>(
      label: label,
      hint: hint,
      itemLabel: (a) => a.name,
      tapKey: tapKey,
      validator: validator,
      enabled: enabled,
      initialValue: initialValue,
      onChanged: onChanged,
      sheetBuilder: (_) =>
          _AreaSheet(title: hint, parentId: parentId, selected: initialValue),
    );
  }
}

class _AreaSheet extends ConsumerWidget {
  const _AreaSheet({
    required this.title,
    required this.parentId,
    this.selected,
  });

  final String title;
  final String? parentId;
  final AdminArea? selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final areas = ref.watch(areasProvider(parentId));

    return areas.when(
      loading: () => FwSelectSheet<AdminArea>(
        title: title,
        itemLabel: (a) => a.name,
        searchHint: l10n.a03Search,
        noMatchesText: l10n.a03NoMatches,
        isLoading: true,
      ),
      error: (_, _) => FwSelectSheet<AdminArea>(
        title: title,
        itemLabel: (a) => a.name,
        searchHint: l10n.a03Search,
        noMatchesText: l10n.a03NoMatches,
        errorText: l10n.a03AreasLoadFailed,
        retryLabel: l10n.a03WoredaRetry,
        onRetry: () => ref.invalidate(areasProvider(parentId)),
      ),
      data: (items) => FwSelectSheet<AdminArea>(
        title: title,
        itemLabel: (a) => a.name,
        searchHint: l10n.a03Search,
        noMatchesText: l10n.a03NoMatches,
        items: items,
        selected: selected,
      ),
    );
  }
}
