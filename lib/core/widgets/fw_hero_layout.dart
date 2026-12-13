import 'package:material_ui/material_ui.dart';

import '../../app/theme/fw_colors.dart';
import '../../app/theme/fw_spacing.dart';

/// The FarmWise page shell used by onboarding (O1–O3) and the auth flow
/// (A01–A05): a photo or video hero with rounded bottom corners, an optional
/// dark card overlapping its edge, then progress, title, body, content and
/// actions on Mist. Scrolls instead of clipping at large text sizes.
class FwHeroLayout extends StatelessWidget {
  const FwHeroLayout({
    super.key,
    required this.background,
    required this.title,
    this.heroFraction = 0.5,
    this.heroMinHeight = 260,
    this.heroMaxHeight = 440,
    this.heroOverlay,
    this.leading,
    this.trailing,
    this.card,
    this.progress,
    this.body,
    this.content = const [],
    this.actions = const [],
    this.pinHero = false,
  });

  /// Fills the hero: an [Image] or FwFieldVideoBackground.
  final Widget background;

  /// Hero height as a share of the screen, clamped to [heroMinHeight]..[heroMaxHeight].
  final double heroFraction;
  final double heroMinHeight;
  final double heroMaxHeight;

  /// Centred content on the hero (e.g. logo mark and wordmark).
  final Widget? heroOverlay;

  /// Top-left / top-right controls on the hero (back, skip).
  final Widget? leading;
  final Widget? trailing;

  /// Dark card overlapping the hero's bottom edge (use [FwDarkCard]).
  final Widget? card;

  /// Step progress, e.g. (current: 1, total: 3, label: l10n.oProgress(2, 3)).
  final ({int current, int total, String label})? progress;

  final String title;
  final String? body;

  /// Main content below the title (form fields, lists).
  final List<Widget> content;

  /// Buttons pinned to the bottom of the content.
  final List<Widget> actions;

  /// Keep the hero, its card and the actions fixed; only the content between
  /// them scrolls. Use on long forms (sign-up).
  final bool pinHero;

  static const _heroRadius = BorderRadius.vertical(bottom: Radius.circular(32));
  static const _cardOverlap = 36.0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final screen = MediaQuery.sizeOf(context);
    final top = MediaQuery.paddingOf(context).top;
    final heroHeight = (screen.height * heroFraction).clamp(
      heroMinHeight,
      heroMaxHeight,
    );

    final hero = Stack(
      clipBehavior: Clip.none,
      children: [
        SizedBox(
          height: heroHeight,
          width: double.infinity,
          child: ClipRRect(
            borderRadius: _heroRadius,
            child: Stack(
              fit: StackFit.expand,
              children: [
                background,
                if (heroOverlay != null)
                  Padding(
                    padding: EdgeInsets.only(
                      top: top,
                      bottom: card != null ? _cardOverlap + FwSpacing.s4 : 0,
                    ),
                    child: Center(child: heroOverlay),
                  ),
              ],
            ),
          ),
        ),
        if (leading != null)
          Positioned(
            top: top + FwSpacing.s3,
            left: FwSpacing.s3,
            child: leading!,
          ),
        if (trailing != null)
          Positioned(
            top: top + FwSpacing.s4,
            right: FwSpacing.s4,
            child: trailing!,
          ),
        if (card != null)
          Positioned(
            left: FwSpacing.s4,
            right: FwSpacing.s4,
            bottom: -_cardOverlap,
            child: card!,
          ),
      ],
    );

    const side = FwSpacing.s5;
    // Slivers, not IntrinsicHeight: content lays out normally (lists and text
    // never mis-measure), and only the actions fill the space that is left,
    // so buttons sit at the bottom on tall screens and scroll on small ones.
    final cardSpace = card != null ? _cardOverlap : 0.0;
    final columnItems = <Widget>[
      if (progress case final p?) ...[
        FwStepProgress(
          current: p.current,
          total: p.total,
          semanticLabel: p.label,
        ),
        const SizedBox(height: FwSpacing.s5),
      ],
      Semantics(
        header: true,
        child: Text(
          title,
          style: text.displaySmall?.copyWith(
            height: 1.125,
            letterSpacing: -0.32,
          ),
        ),
      ),
      if (body != null) ...[
        const SizedBox(height: FwSpacing.s2 + 2),
        Text(body!, style: text.bodyLarge?.copyWith(color: FwColors.inkMuted)),
      ],
      if (content.isNotEmpty) ...[
        const SizedBox(height: FwSpacing.s5),
        ...content,
      ],
    ];
    final actionColumn = Column(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: actions,
    );

    if (pinHero) {
      // Hero, card and actions stay put; only the form scrolls between them.
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: cardSpace),
            child: hero,
          ),
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    side,
                    FwSpacing.s6,
                    side,
                    FwSpacing.s4,
                  ),
                  sliver: SliverList.list(children: columnItems),
                ),
              ],
            ),
          ),
          if (actions.isNotEmpty)
            DecoratedBox(
              decoration: const BoxDecoration(
                color: FwColors.mist,
                border: Border(top: BorderSide(color: FwColors.line)),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    side,
                    FwSpacing.s3,
                    side,
                    FwSpacing.s4,
                  ),
                  child: actionColumn,
                ),
              ),
            ),
        ],
      );
    }

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: hero),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            side,
            card != null ? FwSpacing.s16 : FwSpacing.s6,
            side,
            0,
          ),
          sliver: SliverList.list(children: columnItems),
        ),
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              side,
              FwSpacing.s6,
              side,
              FwSpacing.s6 + 4,
            ),
            child: actionColumn,
          ),
        ),
      ],
    );
  }
}

/// Hero image that fills its slot, with a Forest fallback if it fails.
class FwHeroImage extends StatelessWidget {
  const FwHeroImage({
    super.key,
    required this.asset,
    required this.semanticLabel,
    this.alignment = const Alignment(0.2, -0.2),
  });

  final String asset;
  final String semanticLabel;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: semanticLabel,
      child: Image.asset(
        asset,
        fit: BoxFit.cover,
        alignment: alignment,
        errorBuilder: (_, _, _) => const ColoredBox(color: FwColors.forest),
      ),
    );
  }
}

/// Step bars: done = Field, current = wide Field, upcoming = Line.
class FwStepProgress extends StatelessWidget {
  const FwStepProgress({
    super.key,
    required this.current,
    required this.total,
    required this.semanticLabel,
  });

  /// Zero-based.
  final int current;
  final int total;

  /// Screen-reader text, e.g. "Step 2 of 3" (pass an ARB string).
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Align(
          alignment: Alignment.centerLeft,
          child: SizedBox(
            width: 32.0 * total,
            child: Row(
              children: [
                for (var i = 0; i < total; i++) ...[
                  if (i > 0) const SizedBox(width: 6),
                  Expanded(
                    flex: i == current ? 3 : 1,
                    child: Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: i <= current ? FwColors.field : FwColors.line,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Dark card that overlaps the hero (Forest Raised, Forest Line border).
class FwDarkCard extends StatelessWidget {
  const FwDarkCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: FwColors.forestRaised,
        border: Border.all(color: FwColors.forestLine),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: FwSpacing.s4,
          vertical: 14,
        ),
        child: child,
      ),
    );
  }
}

/// Common dark-card content: Sprout badge, title, optional subtitle.
class FwDarkCardHeader extends StatelessWidget {
  const FwDarkCardHeader({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        FwSproutBadge(icon: icon),
        const SizedBox(width: FwSpacing.s3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: text.titleMedium?.copyWith(
                  fontSize: 17,
                  height: 1.3,
                  color: FwColors.mist,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: text.bodySmall?.copyWith(color: FwColors.mistMuted),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Sprout circle with a Forest icon (Forest on Sprout, never Sprout text).
class FwSproutBadge extends StatelessWidget {
  const FwSproutBadge({super.key, required this.icon, this.size = 40});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: FwColors.sprout,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: FwColors.forest, size: size * 0.5),
    );
  }
}

/// Round translucent button on the hero (back).
class FwHeroIconButton extends StatelessWidget {
  const FwHeroIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton.filled(
      tooltip: tooltip,
      style: IconButton.styleFrom(
        backgroundColor: FwColors.photoScrim,
        foregroundColor: FwColors.mist,
        minimumSize: const Size(48, 48),
      ),
      icon: Icon(icon),
      onPressed: onPressed,
    );
  }
}

/// Pill text button on the hero (Skip).
class FwHeroPillButton extends StatelessWidget {
  const FwHeroPillButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: FwColors.mist,
        backgroundColor: FwColors.photoScrim,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: FwSpacing.s4),
        shape: const StadiumBorder(),
      ),
      child: Text(label),
    );
  }
}
