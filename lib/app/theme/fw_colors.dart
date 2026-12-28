import 'package:flutter/painting.dart';

/// FarmWise colour tokens (docs/DESIGN.md). The only place hex values live.
abstract final class FwColors {
  /// Primary action, links, selected icon, one accent metric.
  static const field = Color(0xFF00774A);

  /// Pressed / hover state of Field.
  static const fieldDeep = Color(0xFF005C39);

  /// Selected background, accent tile label.
  static const fieldTint = Color(0xFFD6F0E1);

  /// Attention pill, unread signal. Never as text on light grounds.
  static const sprout = Color(0xFF0BEB5E);

  /// Primary ink, dark notification card.
  static const forest = Color(0xFF062A1C);

  /// Screen ground; light text on Forest.
  static const mist = Color(0xFFF2F4F0);

  /// Cards, fields, bottom navigation.
  static const surface = Color(0xFFFFFFFF);

  /// Body and secondary text.
  static const inkMuted = Color(0xFF3F4A44);

  /// Metadata and helper text.
  static const inkSoft = Color(0xFF5F6A64);

  /// Borders, dividers, neutral pill.
  static const line = Color(0xFFDDE3DC);

  /// Errors, destructive action.
  static const danger = Color(0xFFB42318);

  /// Error surface.
  static const dangerTint = Color(0xFFFDE8E6);

  /// Raised dark card on photos (onboarding O1–O3). Add to DESIGN.md.
  static const forestRaised = Color(0xFF0C3726);

  /// Avatar disc on the Forest account header (F06 / E05). Add to DESIGN.md.
  static const forestAvatar = Color(0xFF12452F);

  /// Border of [forestRaised] cards. Add to DESIGN.md.
  static const forestLine = Color(0xFF1F513B);

  /// Muted label text on Forest surfaces. Add to DESIGN.md.
  static const mistMuted = Color(0xFF8FA89A);

  /// Secondary text on Forest surfaces. Add to DESIGN.md.
  static const mistSoft = Color(0xFFB9CBC1);

  /// Scrim over photos (Forest at 50%).
  static const photoScrim = Color(0x80062A1C);
}
