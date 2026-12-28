import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_radius.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../core/l10n/locale_provider.dart';
import '../../../../core/widgets/fw_expert_bottom_nav.dart';
import '../../../../core/widgets/fw_farmer_bottom_nav.dart';
import '../../../../core/widgets/fw_state_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/data/models/auth_models.dart';
import '../../../auth/presentation/providers/session_provider.dart';
import '../../../expert_dashboard/presentation/widgets/expert_sign_out.dart';
import '../../../farmer_dashboard/presentation/widgets/farmer_sign_out.dart';
import '../../../notifications/presentation/providers/unread_badge_provider.dart';
import '../../data/models/account_profile.dart';
import '../providers/account_providers.dart';
import '../widgets/account_header.dart';
import '../widgets/account_rows.dart';
import '../widgets/account_sheet.dart';
import '../widgets/change_password_sheet.dart';
import '../widgets/edit_profile_sheet.dart';
import '../widgets/language_sheet.dart';

/// F06 (farmer, `/account`) and E05 (extension worker, `/expert/account`).
/// The role comes from the session (GET /me), never from the route.
class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  static const languageKey = Key('account-language');
  static const passwordKey = Key('account-password');
  static const signOutKey = Key('account-sign-out');
  static const retryKey = Key('account-retry');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(activeUserProvider);
    // Signed out: the router is already moving to /login.
    if (user == null) return const Scaffold(backgroundColor: FwColors.mist);

    final isFarmer = user.role == UserRole.farmer;
    final profileAsync = ref.watch(accountProfileProvider);
    final profile = profileAsync.asData?.value;
    final languageCode = ref.watch(localeProvider).languageCode;

    Future<void> openEdit(AccountProfile p) async {
      final saved = await showAccountSheet<bool>(
        context,
        (_) => EditProfileSheet(profile: p),
      );
      if (saved == true && context.mounted) {
        _toast(context, l10n.f07Saved);
      }
    }

    Future<void> openPassword() async {
      final changed = await showAccountSheet<bool>(
        context,
        (_) => const ChangePasswordSheet(),
      );
      if (changed == true && context.mounted) {
        _toast(context, l10n.f08Updated);
      }
    }

    Future<void> signOut() => isFarmer
        ? showFarmerSignOutDialog(context, ref)
        : confirmExpertSignOut(context, ref);

    final profileSection = profileAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(FwSpacing.s8),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => FwStateCard(
        key: retryKey,
        icon: Icons.cloud_off_outlined,
        title: l10n.f06LoadError,
        body: l10n.f06LoadErrorBody,
        isDanger: true,
        actionLabel: l10n.f06Retry,
        onAction: () => ref.read(accountProfileProvider.notifier).retry(),
      ),
      data: (p) => _ProfileCard(profile: p, isFarmer: isFarmer),
    );

    return Scaffold(
      backgroundColor: FwColors.mist,
      bottomNavigationBar: isFarmer
          ? FwFarmerBottomNav(
              activeTab: FarmerNavTab.account,
              hasUnreadAlerts: ref.watch(unreadBadgeProvider) > 0,
              onHomeTap: () => context.go(Routes.farmerHome),
              onCasesTap: () => context.go(Routes.cases),
              onNewReportTap: () => context.push(Routes.newCase),
              onAlertsTap: () => context.go(Routes.notifications),
              onAccountTap: () {},
            )
          : FwExpertBottomNav(
              activeTab: ExpertNavTab.account,
              onHomeTap: () => context.go(Routes.expertHome),
              onReviewTap: () => context.go(Routes.expertReferrals),
              onReportsTap: () => context.go(Routes.expertReports),
              onAccountTap: () {},
            ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(accountProfileProvider.notifier).retry(),
        child: ColoredBox(
          color: FwColors.mist,
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              AccountHeader(
                title: l10n.f06Title,
                roleLabel: isFarmer ? l10n.f06RoleFarmer : l10n.e05RoleWorker,
                editLabel: l10n.f06EditProfile,
                name: profile?.fullName,
                initials: profile?.initials,
                onEdit: profile == null ? null : () => openEdit(profile),
              ),
              Transform.translate(
                offset: const Offset(0, -FwSpacing.s5),
                child: Container(
                  decoration: const BoxDecoration(
                    color: FwColors.mist,
                    borderRadius: FwRadius.sheetTop,
                  ),
                  padding: const EdgeInsets.fromLTRB(
                    FwSpacing.page,
                    FwSpacing.s2,
                    FwSpacing.page,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AccountSectionLabel(l10n.f06SectionProfile),
                      profileSection,
                      const SizedBox(height: FwSpacing.s2),
                      AccountSectionLabel(l10n.f06SectionSettings),
                      AccountCard(
                        children: [
                          AccountRow(
                            key: languageKey,
                            icon: Icons.language,
                            label: l10n.f06Language,
                            value: languageName(l10n, languageCode),
                            onTap: () => showAccountSheet<void>(
                              context,
                              (_) => const LanguageSheet(),
                            ),
                          ),
                          AccountRow(
                            key: passwordKey,
                            icon: Icons.lock_outline,
                            label: l10n.f06Password,
                            value: l10n.f06ChangePassword,
                            onTap: openPassword,
                          ),
                        ],
                      ),
                      const SizedBox(height: FwSpacing.s4),
                      OutlinedButton(
                        key: signOutKey,
                        onPressed: signOut,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: FwColors.danger,
                          side: const BorderSide(color: FwColors.line),
                          minimumSize: const Size.fromHeight(
                            FwSpacing.touchTarget,
                          ),
                        ),
                        child: Text(l10n.signOut),
                      ),
                      const SizedBox(height: FwSpacing.s4),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.profile, required this.isFarmer});

  final AccountProfile profile;
  final bool isFarmer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final woredas = profile.woredas.map((w) => w.name).join(', ');
    final phone = _displayPhone(profile.phone);
    return AccountCard(
      children: [
        if (isFarmer)
          AccountRow(
            icon: Icons.person_outline,
            label: l10n.f06FullName,
            value: profile.fullName,
          )
        else
          AccountRow(
            icon: Icons.badge_outlined,
            label: l10n.e05StaffId,
            value: profile.staffId ?? l10n.e05StaffIdMissing,
            valueMuted: profile.staffId == null,
          ),
        AccountRow(
          icon: Icons.phone_outlined,
          label: l10n.f06Phone,
          value: phone,
        ),
        if (profile.regionNames.isNotEmpty)
          AccountRow(
            icon: Icons.public_outlined,
            label: l10n.a03RegionLabel,
            value: profile.regionNames,
          ),
        if (profile.zoneNames.isNotEmpty)
          AccountRow(
            icon: Icons.map_outlined,
            label: l10n.a03ZoneLabel,
            value: profile.zoneNames,
          ),
        AccountRow(
          icon: Icons.location_on_outlined,
          label: isFarmer ? l10n.f06Woreda : l10n.e05AssignedWoreda,
          value: woredas.isEmpty ? l10n.f06NoWoreda : woredas,
          valueMuted: woredas.isEmpty,
        ),
      ],
    );
  }

  /// "+251911223344" → "+251 911 223 344".
  static String _displayPhone(String e164) {
    final m = RegExp(r'^\+251(\d{3})(\d{3})(\d{3})$').firstMatch(e164);
    return m == null ? e164 : '+251 ${m[1]} ${m[2]} ${m[3]}';
  }
}
