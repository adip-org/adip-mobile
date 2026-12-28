import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../auth/data/models/auth_models.dart';
import '../../../auth/presentation/widgets/area_field.dart';
import '../../data/models/account_profile.dart';

/// One bottom sheet that steps region › zone › woreda and closes with the
/// chosen woreda and its zone and region names (F07). Uses the same GET /auth/areas lists as sign-up.
class WoredaPathSheet extends StatefulWidget {
  const WoredaPathSheet({super.key, this.selectedWoredaId});

  final String? selectedWoredaId;

  @override
  State<WoredaPathSheet> createState() => _WoredaPathSheetState();
}

class _WoredaPathSheetState extends State<WoredaPathSheet> {
  /// The chosen region, then zone. Empty = choosing a region.
  final _path = <AdminArea>[];

  void _onSelected(AdminArea area) {
    if (area.level == AreaLevel.woreda) {
      Navigator.of(context).pop(
        WoredaRef(
          id: area.id,
          name: area.name,
          zone: _path.length > 1 ? _path[1].name : null,
          region: _path.isNotEmpty ? _path[0].name : null,
        ),
      );
      return;
    }
    setState(() => _path.add(area));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = switch (_path.length) {
      0 => l10n.f07ChooseRegion,
      1 => l10n.f07ChooseZone,
      _ => l10n.f07ChooseWoreda,
    };
    final parentId = _path.isEmpty ? null : _path.last.id;
    return PopScope(
      canPop: _path.isEmpty,
      onPopInvokedWithResult: (didPop, _) {
        // System back steps up one level before closing.
        if (!didPop) setState(_path.removeLast);
      },
      child: AreaSheet(
        key: ValueKey(parentId),
        title: title,
        parentId: parentId,
        onSelected: _onSelected,
      ),
    );
  }
}
