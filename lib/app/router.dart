import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/account/presentation/screens/account_screen.dart';
import '../features/auth/data/models/auth_models.dart';
import '../features/auth/presentation/providers/session_provider.dart';
import '../features/auth/presentation/screens/account_type_screen.dart';
import '../features/auth/presentation/screens/farmer_ready_screen.dart';
import '../features/auth/presentation/screens/language_screen.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/password_reset_screen.dart';
import '../features/auth/presentation/screens/onboarding_screen.dart';
import '../features/auth/presentation/screens/sign_up_screen.dart';
import '../features/auth/presentation/screens/startup_screen.dart';
import '../features/auth/presentation/screens/worker_invite_screen.dart';
import '../features/auth/presentation/screens/worker_pending_screen.dart';
import '../features/case_history/presentation/screens/case_detail_screen.dart';
import '../features/case_history/presentation/screens/my_cases_screen.dart';
import '../features/crop_reporting/presentation/screens/new_report_screen.dart';
import '../features/expert_dashboard/presentation/screens/expert_home_screen.dart';
import '../features/expert_review/presentation/screens/referral_queue_screen.dart';
import '../features/expert_review/presentation/screens/referral_reply_screen.dart';
import '../features/farmer_dashboard/presentation/screens/farmer_home_screen.dart';
import '../features/notifications/presentation/screens/notifications_screen.dart';
import '../features/report_management/presentation/screens/reports_screen.dart';

/// Route names (docs/design/ui-standards.md §2). Add feature routes here.
abstract final class Routes {
  static const startup = '/';
  static const language = '/language'; // L00, first launch before onboarding
  static const onboarding = '/onboarding'; // O1–O3, first launch only
  static const login = '/login';
  static const passwordReset = '/password-reset'; // A06, CR-010
  static const register = '/register'; // A02
  static const registerFarmer = '/register/farmer'; // A03
  static const registerWorker = '/register/worker'; // A03-worker
  static const registerWorkerInvite = '/register/worker/invite'; // A03-invite
  static const registerPending = '/register/pending'; // A05
  static const welcome = '/welcome'; // A04
  static const farmerHome = '/farmer/home';
  static const notifications = '/notifications';
  static const cases = '/cases';
  static const newCase = '/cases/new';
  static const caseDetail = '/cases/:id';
  static const expertHome = '/expert/home';
  static const expertReferrals = '/expert/referrals';
  static const expertReferral = '/expert/referrals/:id';
  static const expertReports = '/expert/reports';
  static const account = '/account'; // F06–F09, farmer
  static const expertAccount = '/expert/account'; // E05–E08

  static String expertReferralPath(String id) => '/expert/referrals/$id';

  static String caseDetailPath(String id) => '/cases/$id';

  /// Farmer-only and expert-only route prefixes, for the role guard.
  static const farmerPrefixes = [
    '/farmer',
    '/cases',
    '/notifications',
    '/account',
  ];
  static const expertPrefixes = ['/expert'];
}

String homeFor(UserRole role) =>
    role == UserRole.extensionWorker ? Routes.expertHome : Routes.farmerHome;

/// Pure redirect rule, unit-tested in test/app/router_test.dart.
String? redirectFor(SessionState session, String location) {
  bool under(List<String> prefixes) =>
      prefixes.any((p) => location.startsWith(p));

  return switch (session) {
    SessionInitializing() ||
    SessionCheckFailed() => location == Routes.startup ? null : Routes.startup,
    SignedOut(needsLanguage: true) =>
      location == Routes.language ? null : Routes.language,
    SignedOut(firstRun: true) =>
      location == Routes.onboarding ? null : Routes.onboarding,
    SignedOut() =>
      location == Routes.login ||
              location == Routes.passwordReset ||
              location.startsWith(Routes.register)
          ? null
          : Routes.login,
    Authenticated(welcome: true) =>
      location == Routes.welcome ? null : Routes.welcome,
    Authenticated(:final user) => switch (location) {
      Routes.startup || Routes.login || Routes.welcome => homeFor(user.role),
      _ when location.startsWith(Routes.register) => homeFor(user.role),
      _ when user.role == UserRole.farmer && under(Routes.expertPrefixes) =>
        homeFor(user.role),
      _
          when user.role == UserRole.extensionWorker &&
              under(Routes.farmerPrefixes) =>
        homeFor(user.role),
      _ => null,
    },
  };
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<SessionState>(ref.read(sessionProvider));
  ref.listen(sessionProvider, (_, next) => refresh.value = next);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: Routes.startup,
    refreshListenable: refresh,
    redirect: (context, state) =>
        redirectFor(ref.read(sessionProvider), state.matchedLocation),
    routes: [
      GoRoute(path: Routes.startup, builder: (_, _) => const StartupScreen()),
      GoRoute(path: Routes.language, builder: (_, _) => const LanguageScreen()),
      GoRoute(
        path: Routes.onboarding,
        builder: (_, _) => const OnboardingScreen(),
      ),
      GoRoute(path: Routes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(
        path: Routes.passwordReset,
        builder: (_, _) => const PasswordResetScreen(),
      ),
      GoRoute(
        path: Routes.register,
        builder: (_, _) => const AccountTypeScreen(),
      ),
      GoRoute(
        path: Routes.registerFarmer,
        builder: (_, _) => const SignUpScreen(role: SignUpRole.farmer),
      ),
      GoRoute(
        path: Routes.registerWorker,
        builder: (_, _) => const SignUpScreen(role: SignUpRole.extensionWorker),
      ),
      GoRoute(
        path: Routes.registerWorkerInvite,
        builder: (_, _) => const WorkerInviteScreen(),
      ),
      GoRoute(
        path: Routes.registerPending,
        builder: (_, _) => const WorkerPendingScreen(),
      ),
      GoRoute(
        path: Routes.welcome,
        builder: (_, _) => const FarmerReadyScreen(),
      ),
      GoRoute(
        path: Routes.farmerHome,
        builder: (_, _) => const FarmerHomeScreen(),
      ),
      GoRoute(
        path: Routes.notifications,
        builder: (_, _) => const NotificationsScreen(),
      ),
      GoRoute(path: Routes.cases, builder: (_, _) => const MyCasesScreen()),
      GoRoute(path: Routes.newCase, builder: (_, _) => const NewReportScreen()),
      GoRoute(
        path: Routes.caseDetail,
        builder: (_, state) =>
            CaseDetailScreen(caseId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: Routes.expertHome,
        builder: (_, _) => const ExpertHomeScreen(),
      ),
      GoRoute(
        path: Routes.expertReferrals,
        builder: (_, _) => const ReferralQueueScreen(),
      ),
      GoRoute(
        path: Routes.expertReferral,
        builder: (_, state) =>
            ReferralReplyScreen(referralId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: Routes.expertReports,
        builder: (_, _) => const ReportsScreen(),
      ),
      GoRoute(path: Routes.account, builder: (_, _) => const AccountScreen()),
      GoRoute(
        path: Routes.expertAccount,
        builder: (_, _) => const AccountScreen(),
      ),
    ],
  );
});
