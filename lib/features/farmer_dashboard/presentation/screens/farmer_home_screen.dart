import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_radius.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../core/widgets/fw_case_card.dart';
import '../../../../core/widgets/fw_farmer_bottom_nav.dart';
import '../../../../core/widgets/fw_language_button.dart';
import '../../../../core/widgets/fw_logo_mark.dart';
import '../../../../core/widgets/fw_state_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../crop_reporting/data/models/crop_models.dart';
import '../../../crop_reporting/presentation/providers/crop_providers.dart';
import '../../../crop_reporting/presentation/widgets/case_photo_image.dart';
import '../../../crop_reporting/presentation/widgets/case_presentation.dart';
import '../../../notifications/presentation/providers/unread_badge_provider.dart';
import '../widgets/farmer_sign_out.dart';

/// F01 Farmer home screen (owner: Henok).
class FarmerHomeScreen extends ConsumerWidget {
  const FarmerHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final casesAsync = ref.watch(farmerCasesProvider);
    final answeredCase = casesAsync.asData?.value
        .where((c) => c.status == CaseStatus.answered)
        .firstOrNull;
    final hasUnread = ref.watch(unreadBadgeProvider) > 0;

    return Scaffold(
      backgroundColor: FwColors.mist,
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            ref.read(farmerCasesProvider.notifier).refresh(),
            ref.read(unreadBadgeProvider.notifier).refresh(force: true),
          ]);
        },
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _ForestHeroHeader(
                hasUnread: hasUnread,
                onNewReport: () => context.push(Routes.newCase),
                onAlertsTap: () => context.go(Routes.notifications),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  FwSpacing.page,
                  FwSpacing.s2,
                  FwSpacing.page,
                  96,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (answeredCase != null) ...[
                      _ExpertRepliedCard(
                        cropCase: answeredCase,
                        onTap: () => context.push(
                          Routes.caseDetailPath(answeredCase.id),
                        ),
                      ),
                      const SizedBox(height: FwSpacing.s5),
                    ],
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.f01RecentCases,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        if ((casesAsync.asData?.value.length ?? 0) > 0)
                          TextButton(
                            onPressed: () => context.go(Routes.cases),
                            child: Text(l10n.f01ViewAll),
                          ),
                      ],
                    ),
                    const SizedBox(height: FwSpacing.s2),
                    casesAsync.when(
                      loading: () => const _CasesSkeleton(),
                      error: (_, _) => FwStateCard(
                        title: l10n.f01LoadError,
                        body: l10n.a01ErrorUnavailable,
                        actionLabel: l10n.f01Retry,
                        onAction: () =>
                            ref.read(farmerCasesProvider.notifier).refresh(),
                        icon: Icons.cloud_off_outlined,
                        isDanger: true,
                      ),
                      data: (cases) {
                        if (cases.isEmpty) {
                          return FwStateCard(
                            title: l10n.f01EmptyTitle,
                            body: l10n.f01EmptyBody,
                          );
                        }
                        final recent = cases.take(3).toList();
                        return Column(
                          children: [
                            for (var i = 0; i < recent.length; i++) ...[
                              _buildCaseCard(context, recent[i], l10n),
                              if (i < recent.length - 1)
                                const SizedBox(height: FwSpacing.s2),
                            ],
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: FwFarmerBottomNav(
        activeTab: FarmerNavTab.home,
        hasUnreadAlerts: hasUnread,
        onHomeTap: () {},
        onCasesTap: () => context.go(Routes.cases),
        onNewReportTap: () => context.push(Routes.newCase),
        onAlertsTap: () => context.go(Routes.notifications),
        onAccountTap: () => showFarmerSignOutDialog(context, ref),
      ),
    );
  }

  Widget _buildCaseCard(
    BuildContext context,
    CropCase c,
    AppLocalizations l10n,
  ) {
    final (statusText, tone, _) = caseStatusDisplay(c, l10n);
    final subtitle = c.woredaName != null
        ? '${c.shortRef}, ${c.woredaName}'
        : c.shortRef;
    return FwCaseCard(
      cropName: c.cropName,
      subtitle: subtitle,
      submittedLabel: l10n.f03SubmittedLabel,
      submittedValue: formatCaseTimestamp(c.createdAt),
      statusLabel: l10n.f03StatusLabel,
      statusValue: statusText,
      statusTone: tone,
      thumbnail: CasePhotoImage(cropCase: c),
      onTap: () => context.push(Routes.caseDetailPath(c.id)),
    );
  }
}

class _ForestHeroHeader extends StatelessWidget {
  const _ForestHeroHeader({
    required this.hasUnread,
    required this.onNewReport,
    required this.onAlertsTap,
  });

  final bool hasUnread;
  final VoidCallback onNewReport;
  final VoidCallback onAlertsTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;

    return DecoratedBox(
      decoration: const BoxDecoration(color: FwColors.forest),
      child: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                FwSpacing.page,
                FwSpacing.s3,
                FwSpacing.page,
                FwSpacing.s5,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          color: FwColors.forestRaised,
                          shape: BoxShape.circle,
                        ),
                        child: const Center(child: FwLogoMark(size: 22)),
                      ),
                      const SizedBox(width: FwSpacing.s3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.f01Greeting,
                              style: textTheme.titleMedium?.copyWith(
                                color: FwColors.mist,
                              ),
                            ),
                            Text(
                              l10n.f01Prompt,
                              style: textTheme.bodySmall?.copyWith(
                                color: FwColors.mistMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const FwLanguageButton(onDark: true),
                      const SizedBox(width: FwSpacing.s1),
                      Semantics(
                        button: true,
                        label: l10n.navAlerts,
                        child: InkWell(
                          onTap: onAlertsTap,
                          borderRadius: BorderRadius.circular(FwRadius.pill),
                          child: Container(
                            width: FwSpacing.touchTarget,
                            height: FwSpacing.touchTarget,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: FwColors.forestLine),
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                const Icon(
                                  Icons.notifications_none,
                                  color: FwColors.mist,
                                ),
                                if (hasUnread)
                                  Positioned(
                                    right: 11,
                                    top: 11,
                                    child: Container(
                                      width: 9,
                                      height: 9,
                                      decoration: BoxDecoration(
                                        color: FwColors.sprout,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: FwColors.forest,
                                          width: 1.5,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: FwSpacing.s4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: FwColors.forestRaised,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: FwColors.forestLine),
                      ),
                      child: CustomPaint(
                        painter: _HeroGridPainter(),
                        child: Padding(
                          padding: const EdgeInsets.all(FwSpacing.s5),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.f01HeroTitle,
                                style: textTheme.headlineMedium?.copyWith(
                                  color: FwColors.sprout,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: FwSpacing.s2),
                              Text(
                                l10n.f01HeroBody,
                                style: textTheme.bodySmall?.copyWith(
                                  color: FwColors.mistSoft,
                                ),
                              ),
                              const SizedBox(height: FwSpacing.s4),
                              FilledButton.icon(
                                onPressed: onNewReport,
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size(
                                    0,
                                    FwSpacing.touchTarget,
                                  ),
                                ),
                                icon: const Icon(Icons.photo_camera_outlined),
                                label: Text(l10n.f01NewCropReport),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            height: 20,
            decoration: const BoxDecoration(
              color: FwColors.mist,
              borderRadius: FwRadius.sheetTop,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpertRepliedCard extends StatelessWidget {
  const _ExpertRepliedCard({required this.cropCase, required this.onTap});

  final CropCase cropCase;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: FwColors.forestRaised,
        borderRadius: FwRadius.cardAll,
        border: Border.all(color: FwColors.forestLine),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: FwRadius.cardAll,
        child: InkWell(
          onTap: onTap,
          borderRadius: FwRadius.cardAll,
          child: Padding(
            padding: const EdgeInsets.all(FwSpacing.s4),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: FwColors.forest,
                    shape: BoxShape.circle,
                    border: Border.all(color: FwColors.forestLine),
                  ),
                  child: const Icon(
                    Icons.chat_bubble_outline,
                    color: FwColors.sprout,
                    size: 20,
                  ),
                ),
                const SizedBox(width: FwSpacing.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            l10n.f01ExpertReplied,
                            style: textTheme.titleMedium?.copyWith(
                              color: FwColors.sprout,
                            ),
                          ),
                          const SizedBox(width: FwSpacing.s2),
                          const SizedBox(
                            width: 8,
                            height: 8,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: FwColors.sprout,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.f01CaseHasAnswer(
                          cropCase.cropName.toLowerCase(),
                          cropCase.shortRef,
                        ),
                        style: textTheme.bodySmall?.copyWith(
                          color: FwColors.mistSoft,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: FwColors.mistMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CasesSkeleton extends StatelessWidget {
  const _CasesSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < 2; i++) ...[
          Container(
            height: 108,
            decoration: BoxDecoration(
              color: FwColors.surface,
              borderRadius: FwRadius.cardAll,
              border: Border.all(color: FwColors.line),
            ),
          ),
          if (i == 0) const SizedBox(height: FwSpacing.s2),
        ],
      ],
    );
  }
}

class _HeroGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = FwColors.sprout.withValues(alpha: 0.07)
      ..strokeWidth = 1;
    const step = 28.0;
    for (var x = step; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (var y = step; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    final glowPaint = Paint()..color = FwColors.sprout.withValues(alpha: 0.08);
    canvas.drawCircle(Offset(size.width - 52, 48), 110, glowPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
