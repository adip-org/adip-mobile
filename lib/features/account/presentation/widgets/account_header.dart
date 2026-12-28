import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_radius.dart';
import '../../../../app/theme/fw_spacing.dart';

/// Forest header of F06 / E05: title, initials avatar, name, role pill and
/// the "Edit profile" pill button. [name] / [initials] are null while loading.
class AccountHeader extends StatelessWidget {
  const AccountHeader({
    super.key,
    required this.title,
    required this.roleLabel,
    required this.editLabel,
    this.name,
    this.initials,
    this.onEdit,
  });

  static const editKey = Key('account-edit-profile');

  final String title;
  final String roleLabel;
  final String editLabel;
  final String? name;
  final String? initials;

  /// Null hides the button (profile not loaded yet).
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      color: FwColors.forest,
      padding: EdgeInsets.fromLTRB(
        FwSpacing.page,
        MediaQuery.paddingOf(context).top + FwSpacing.s6,
        FwSpacing.page,
        FwSpacing.s12 - FwSpacing.s1,
      ),
      child: Column(
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: text.titleLarge?.copyWith(color: FwColors.mist),
              ),
            ),
          ),
          const SizedBox(height: FwSpacing.s2),
          ExcludeSemantics(
            child: Container(
              width: 72,
              height: 72,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: FwColors.forestAvatar,
                shape: BoxShape.circle,
              ),
              child: initials == null
                  ? const Icon(Icons.person, color: FwColors.sprout, size: 32)
                  : Text(
                      initials!,
                      style: text.titleLarge?.copyWith(color: FwColors.sprout),
                    ),
            ),
          ),
          if (name != null) ...[
            const SizedBox(height: FwSpacing.s2),
            Text(
              name!,
              textAlign: TextAlign.center,
              style: text.titleLarge?.copyWith(color: FwColors.mist),
            ),
          ],
          const SizedBox(height: FwSpacing.s2),
          DecoratedBox(
            decoration: BoxDecoration(
              color: FwColors.sprout,
              borderRadius: BorderRadius.circular(FwRadius.pill),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: FwSpacing.s3,
                vertical: FwSpacing.s1 - 1,
              ),
              child: Text(
                roleLabel,
                style: text.labelSmall?.copyWith(color: FwColors.forest),
              ),
            ),
          ),
          if (onEdit != null) ...[
            const SizedBox(height: FwSpacing.s2),
            OutlinedButton(
              key: editKey,
              onPressed: onEdit,
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: FwColors.mist,
                side: const BorderSide(color: FwColors.forestLine),
                minimumSize: const Size(0, FwSpacing.touchTarget),
                padding: const EdgeInsets.symmetric(horizontal: FwSpacing.s5),
                shape: const StadiumBorder(),
                textStyle: text.labelLarge,
              ),
              child: Text(editLabel),
            ),
          ],
        ],
      ),
    );
  }
}
