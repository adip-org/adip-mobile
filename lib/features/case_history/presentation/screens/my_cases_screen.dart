import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_radius.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../core/widgets/fw_case_card.dart';
import '../../../../core/widgets/fw_centered_empty_state.dart';
import '../../../../core/widgets/fw_farmer_bottom_nav.dart';
import '../../../../core/widgets/fw_load_more.dart';
import '../../../../core/widgets/fw_logo_mark.dart';
import '../../../../core/widgets/fw_search_field.dart';
import '../../../../core/widgets/fw_state_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../crop_reporting/data/models/crop_models.dart';
import '../../../crop_reporting/presentation/providers/crop_providers.dart';
import '../../../crop_reporting/presentation/widgets/case_photo_image.dart';
import '../../../crop_reporting/presentation/widgets/case_presentation.dart';
import '../../../notifications/presentation/providers/unread_badge_provider.dart';

enum _CaseFilter { all, waiting, answered }

/// F03 Case history screen (owner: Henok).
class MyCasesScreen extends ConsumerStatefulWidget {
  const MyCasesScreen({super.key});

  @override
  ConsumerState<MyCasesScreen> createState() => _MyCasesScreenState();
}

class _MyCasesScreenState extends ConsumerState<MyCasesScreen> {
  _CaseFilter _filter = _CaseFilter.all;
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final casesAsync = ref.watch(farmerCasesProvider);
    final hasUnread = ref.watch(unreadBadgeProvider) > 0;

    return Scaffold(
      backgroundColor: FwColors.mist,
      appBar: AppBar(
        backgroundColor: FwColors.mist,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        title: Text(l10n.f03Title),
        actions: [
          if ((casesAsync.asData?.value.length ?? 0) > 0)
            Padding(
              padding: const EdgeInsets.only(right: FwSpacing.s2),
              child: IconButton(
                tooltip: l10n.f01NewCropReport,
                onPressed: () => context.push(Routes.newCase),
                style: IconButton.styleFrom(
                  backgroundColor: FwColors.surface,
                  side: const BorderSide(color: FwColors.line),
                  minimumSize: const Size(
                    FwSpacing.touchTarget,
                    FwSpacing.touchTarget,
                  ),
                ),
                icon: const Icon(Icons.add, color: FwColors.forest),
              ),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            ref.read(farmerCasesProvider.notifier).refresh(),
            ref.read(unreadBadgeProvider.notifier).refresh(force: true),
          ]);
        },
        child: casesAsync.when(
          loading: () => ListView(
            padding: const EdgeInsets.all(FwSpacing.page),
            children: const [
              SizedBox(height: FwSpacing.s4),
              Center(child: CircularProgressIndicator()),
            ],
          ),
          error: (_, _) => ListView(
            padding: const EdgeInsets.all(FwSpacing.page),
            children: [
              FwStateCard(
                title: l10n.f01LoadError,
                body: l10n.a01ErrorUnavailable,
                actionLabel: l10n.f01Retry,
                onAction: () =>
                    ref.read(farmerCasesProvider.notifier).refresh(),
                icon: Icons.cloud_off_outlined,
                isDanger: true,
              ),
            ],
          ),
          data: (cases) {
            if (cases.isEmpty) {
              return LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 96),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: (constraints.maxHeight - 96).clamp(
                        0.0,
                        double.infinity,
                      ),
                    ),
                    child: FwCenteredEmptyState(
                      icon: const FwLogoMark(size: 44, color: FwColors.field),
                      title: l10n.f01EmptyTitle,
                      body: l10n.f01EmptyBody,
                      actionLabel: l10n.f01NewCropReport,
                      actionIcon: Icons.photo_camera_outlined,
                      onAction: () => context.push(Routes.newCase),
                    ),
                  ),
                ),
              );
            }

            // Client-side search by crop name over the loaded cases only,
            // combined with the status chip. While more pages exist the
            // empty card stays hidden and Load more shows instead: a match
            // may sit on a page not loaded yet.
            final hasMore = ref.read(farmerCasesProvider.notifier).hasMore;
            final filtered = cases.where((c) {
              final inFilter = switch (_filter) {
                _CaseFilter.all => true,
                _CaseFilter.waiting => c.isWaiting,
                _CaseFilter.answered => c.status == CaseStatus.answered,
              };
              return inFilter &&
                  matchesCropNameSearch(c.cropName, _searchQuery);
            }).toList();

            return ListView(
              padding: const EdgeInsets.fromLTRB(
                FwSpacing.page,
                FwSpacing.s2,
                FwSpacing.page,
                104,
              ),
              children: [
                FwSearchField(
                  controller: _searchController,
                  hint: l10n.listSearchHint,
                  clearLabel: l10n.listSearchClear,
                  onChanged: (value) => setState(() => _searchQuery = value),
                ),
                const SizedBox(height: FwSpacing.s3),
                Wrap(
                  spacing: FwSpacing.s2,
                  runSpacing: FwSpacing.s2,
                  children: [
                    _FilterChip(
                      label: l10n.f03FilterAll(cases.length),
                      selected: _filter == _CaseFilter.all,
                      onTap: () => setState(() => _filter = _CaseFilter.all),
                    ),
                    _FilterChip(
                      label: l10n.f03FilterWaiting,
                      selected: _filter == _CaseFilter.waiting,
                      onTap: () =>
                          setState(() => _filter = _CaseFilter.waiting),
                    ),
                    _FilterChip(
                      label: l10n.f03FilterAnswered,
                      selected: _filter == _CaseFilter.answered,
                      onTap: () =>
                          setState(() => _filter = _CaseFilter.answered),
                    ),
                  ],
                ),
                const SizedBox(height: FwSpacing.s3),
                if (filtered.isEmpty && !hasMore)
                  FwStateCard(
                    title: _searchQuery.trim().isEmpty
                        ? l10n.f03EmptyFiltered
                        : l10n.listSearchNoMatches,
                    body: _searchQuery.trim().isEmpty
                        ? l10n.f01EmptyBody
                        : l10n.listSearchNoMatchesBody,
                  )
                else
                  for (var i = 0; i < filtered.length; i++) ...[
                    _buildCard(context, filtered[i], l10n),
                    if (i < filtered.length - 1)
                      const SizedBox(height: FwSpacing.s2),
                  ],
                if (hasMore)
                  FwLoadMore(
                    onLoadMore: ref.read(farmerCasesProvider.notifier).loadMore,
                    label: l10n.listLoadMore,
                    errorLabel: l10n.listLoadMoreError,
                  ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: FwFarmerBottomNav(
        activeTab: FarmerNavTab.cases,
        hasUnreadAlerts: hasUnread,
        onHomeTap: () => context.go(Routes.farmerHome),
        onCasesTap: () {},
        onNewReportTap: () => context.push(Routes.newCase),
        onAlertsTap: () => context.go(Routes.notifications),
        onAccountTap: () => context.go(Routes.account),
      ),
    );
  }

  Widget _buildCard(BuildContext context, CropCase c, AppLocalizations l10n) {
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

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      backgroundColor: FwColors.surface,
      selectedColor: FwColors.sprout,
      labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
        color: FwColors.forest,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      ),
      side: BorderSide(color: selected ? FwColors.field : FwColors.line),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(FwRadius.pill),
      ),
      showCheckmark: false,
    );
  }
}
