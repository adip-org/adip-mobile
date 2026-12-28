import 'package:flutter/painting.dart';

/// Corner radii. DESIGN.md lists controls at 10; the approved screen
/// artboards (docs/design/screens) use 14 for buttons, fields and banners,
/// so `control` follows the artboards. Reconcile in DESIGN.md.
abstract final class FwRadius {
  static const double chip = 8;
  static const double control = 14;
  static const double card = 12;

  /// Grouped settings cards on the account screens (F06 / E05 artboards).
  static const double group = 16;
  static const double sheet = 24;
  static const double pill = 999;

  static const BorderRadius controlAll = BorderRadius.all(
    Radius.circular(control),
  );
  static const BorderRadius cardAll = BorderRadius.all(Radius.circular(card));
  static const BorderRadius sheetTop = BorderRadius.vertical(
    top: Radius.circular(sheet),
  );
}
