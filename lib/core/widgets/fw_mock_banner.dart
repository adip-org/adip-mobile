import 'package:material_ui/material_ui.dart';

import '../../app/theme/fw_colors.dart';
import '../../app/theme/fw_radius.dart';

/// Visible "Mock data" label in USE_MOCKS mode, so mock screenshots can't be
/// mistaken for real integration (docs/contracts/mobile-contracts.md §4).
class FwMockBanner extends StatelessWidget {
  const FwMockBanner({
    super.key,
    required this.label,
    required this.child,
    this.enabled = true,
  });

  final String label;
  final Widget child;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    return Stack(
      children: [
        child,
        Positioned(
          top: MediaQuery.paddingOf(context).top + 6,
          right: 8,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                color: FwColors.forest,
                borderRadius: BorderRadius.all(Radius.circular(FwRadius.pill)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                child: Text(
                  label,
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(color: FwColors.mist),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
