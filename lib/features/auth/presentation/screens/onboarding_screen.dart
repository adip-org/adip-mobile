import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/session_provider.dart';

/// O1–O3: shown once, on a device's first launch, before sign-in.
/// Skip jumps to O3; O3 leads to sign-up (A02) or sign-in (A01).
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  static const skipKey = Key('o-skip');
  static const nextKey = Key('o-next');
  static const createAccountKey = Key('o3-create-account');
  static const haveAccountKey = Key('o3-have-account');

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const _pages = 3;
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int page) => _controller.animateToPage(
    page,
    duration: const Duration(milliseconds: 280),
    curve: Curves.easeOutCubic,
  );

  Future<void> _finish(String route) async {
    await ref.read(sessionProvider.notifier).finishOnboarding();
    if (mounted) context.go(route);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pages = [
      _OnboardingPage(
        image: 'assets/brand/sign_in_hero.jpg',
        imageLabel: l10n.o1PhotoLabel,
        imageAlignment: const Alignment(0.2, -0.2),
        card: _ReportCard(title: l10n.o1CardTitle, body: l10n.o1CardBody),
        title: l10n.o1Title,
        body: l10n.o1Body,
        page: 0,
      ),
      _OnboardingPage(
        image: 'assets/brand/onboarding_answer.jpg',
        imageLabel: l10n.o2PhotoLabel,
        card: _AnswerCard(
          label: l10n.o2CardLabel,
          result: l10n.o2CardResult,
          confidence: l10n.o2CardConfidence,
        ),
        title: l10n.o2Title,
        body: l10n.o2Body,
        page: 1,
      ),
      _OnboardingPage(
        image: 'assets/brand/onboarding_expert.jpg',
        imageLabel: l10n.o3PhotoLabel,
        imageAlignment: const Alignment(0, -0.2),
        card: _ExpertCard(
          title: l10n.o3CardTitle,
          subtitle: l10n.o3CardSubtitle,
          body: l10n.o3CardBody,
        ),
        title: l10n.o3Title,
        body: l10n.o3Body,
        page: 2,
      ),
    ];

    return PopScope(
      // Phone back goes to the previous page instead of leaving the app.
      canPop: _page == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _page > 0) _goTo(_page - 1);
      },
      child: Scaffold(
        body: PageView.builder(
          controller: _controller,
          itemCount: _pages,
          onPageChanged: (p) => setState(() => _page = p),
          itemBuilder: (context, i) => _PageScaffold(
            page: pages[i],
            showSkip: i < _pages - 1,
            onSkip: () => _goTo(_pages - 1),
            actions: i < _pages - 1
                ? [
                    FilledButton(
                      key: OnboardingScreen.nextKey,
                      onPressed: () => _goTo(i + 1),
                      child: Text(l10n.oNext),
                    ),
                  ]
                : [
                    FilledButton(
                      key: OnboardingScreen.createAccountKey,
                      onPressed: () => _finish(Routes.register),
                      child: Text(l10n.o3CreateAccount),
                    ),
                    const SizedBox(height: FwSpacing.s2 + 2),
                    OutlinedButton(
                      key: OnboardingScreen.haveAccountKey,
                      onPressed: () => _finish(Routes.login),
                      child: Text(l10n.o3HaveAccount),
                    ),
                  ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingPage {
  const _OnboardingPage({
    required this.image,
    required this.imageLabel,
    required this.card,
    required this.title,
    required this.body,
    required this.page,
    this.imageAlignment = const Alignment(0.2, -0.2),
  });

  final String image;
  final String imageLabel;
  final Alignment imageAlignment;
  final Widget card;
  final String title;
  final String body;
  final int page;
}

/// Photo with the overlapping example card, progress, copy and actions.
class _PageScaffold extends StatelessWidget {
  const _PageScaffold({
    required this.page,
    required this.showSkip,
    required this.onSkip,
    required this.actions,
  });

  final _OnboardingPage page;
  final bool showSkip;
  final VoidCallback onSkip;
  final List<Widget> actions;

  static const _photoRadius = BorderRadius.vertical(
    bottom: Radius.circular(32),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final screen = MediaQuery.sizeOf(context);
    final photoHeight = (screen.height * 0.5).clamp(260.0, 440.0);

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: IntrinsicHeight(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    SizedBox(
                      height: photoHeight,
                      width: double.infinity,
                      child: ClipRRect(
                        borderRadius: _photoRadius,
                        child: Semantics(
                          image: true,
                          label: page.imageLabel,
                          child: Image.asset(
                            page.image,
                            fit: BoxFit.cover,
                            alignment: page.imageAlignment,
                            errorBuilder: (_, _, _) =>
                                const ColoredBox(color: FwColors.forest),
                          ),
                        ),
                      ),
                    ),
                    if (showSkip)
                      Positioned(
                        top: MediaQuery.paddingOf(context).top + FwSpacing.s4,
                        right: FwSpacing.s4,
                        child: TextButton(
                          key: OnboardingScreen.skipKey,
                          onPressed: onSkip,
                          style: TextButton.styleFrom(
                            foregroundColor: FwColors.mist,
                            backgroundColor: FwColors.photoScrim,
                            minimumSize: const Size(48, 40),
                            padding: const EdgeInsets.symmetric(
                              horizontal: FwSpacing.s4,
                            ),
                            shape: const StadiumBorder(),
                          ),
                          child: Text(l10n.oSkip),
                        ),
                      ),
                    Positioned(
                      left: FwSpacing.s4,
                      right: FwSpacing.s4,
                      bottom: -36,
                      child: _DarkCard(child: page.card),
                    ),
                  ],
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      FwSpacing.s5,
                      FwSpacing.s16,
                      FwSpacing.s5,
                      FwSpacing.s6 + 4,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Progress(current: page.page, total: 3),
                        const SizedBox(height: FwSpacing.s5),
                        Text(
                          page.title,
                          style: text.displaySmall?.copyWith(
                            height: 1.125,
                            letterSpacing: -0.32,
                          ),
                        ),
                        const SizedBox(height: FwSpacing.s2 + 2),
                        Text(
                          page.body,
                          style: text.bodyLarge?.copyWith(
                            color: FwColors.inkMuted,
                          ),
                        ),
                        const Spacer(),
                        const SizedBox(height: FwSpacing.s6),
                        ...actions,
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Three bars: done = Field, current = wide Field, upcoming = Line.
class _Progress extends StatelessWidget {
  const _Progress({required this.current, required this.total});

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      label: l10n.oProgress(current + 1, total),
      child: ExcludeSemantics(
        child: Align(
          alignment: Alignment.centerLeft,
          child: SizedBox(
            width: 96,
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

class _DarkCard extends StatelessWidget {
  const _DarkCard({required this.child});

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

class _SproutBadge extends StatelessWidget {
  const _SproutBadge({required this.icon, this.size = 40});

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

TextStyle? _cardTitle(BuildContext context) => Theme.of(context)
    .textTheme
    .titleMedium
    ?.copyWith(fontSize: 17, height: 1.3, color: FwColors.mist);

TextStyle? _cardMeta(
  BuildContext context, [
  Color color = FwColors.mistMuted,
]) => Theme.of(context).textTheme.bodySmall?.copyWith(color: color);

/// O1: "Photo added · Maize, example report".
class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const _SproutBadge(icon: Icons.photo_camera_outlined),
        const SizedBox(width: FwSpacing.s3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: _cardTitle(context)),
              Text(body, style: _cardMeta(context)),
            ],
          ),
        ),
      ],
    );
  }
}

/// O2: preliminary result with a confidence meter (illustration only).
class _AnswerCard extends StatelessWidget {
  const _AnswerCard({
    required this.label,
    required this.result,
    required this.confidence,
  });

  final String label;
  final String result;
  final String confidence;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: _cardMeta(context)),
        Text(result, style: _cardTitle(context)),
        const SizedBox(height: FwSpacing.s2),
        Row(
          children: [
            for (var i = 0; i < 3; i++) ...[
              Container(
                width: 24,
                height: 6,
                margin: const EdgeInsets.only(right: 4),
                decoration: BoxDecoration(
                  color: i < 2 ? FwColors.sprout : FwColors.forestLine,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ],
            const SizedBox(width: FwSpacing.s2 - 4),
            Text(confidence, style: _cardMeta(context, FwColors.mistSoft)),
          ],
        ),
      ],
    );
  }
}

/// O3: an extension worker's reply.
class _ExpertCard extends StatelessWidget {
  const _ExpertCard({
    required this.title,
    required this.subtitle,
    required this.body,
  });

  final String title;
  final String subtitle;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const _SproutBadge(icon: Icons.support_agent_outlined, size: 36),
            const SizedBox(width: FwSpacing.s2 + 2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: _cardTitle(context)),
                  Text(subtitle, style: _cardMeta(context)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: FwSpacing.s2),
        Text(
          body,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontSize: 14,
            height: 1.43,
            color: FwColors.mist,
          ),
        ),
      ],
    );
  }
}
