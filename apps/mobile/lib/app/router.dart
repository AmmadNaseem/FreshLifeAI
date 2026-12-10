import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../features/assessment/ui/analysis_screen.dart';
import '../features/capture/ui/live_camera_screen.dart';
import '../features/comparison/ui/comparison_screen.dart';
import '../features/connection/ui/settings_screen.dart';
import '../features/course_lab/ui/course_lab_screen.dart';
import '../features/history/ui/history_screen.dart';
import '../features/onboarding/ui/onboarding_screen.dart';
import '../features/workspace/ui/app_shell.dart';
import '../features/workspace/ui/home_screen.dart';
import '../shared/widgets/brand_splash.dart';
import 'app_session.dart';
import 'routes.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final session = ValueNotifier<AppSession>(ref.read(appSessionProvider));
  ref.listen(appSessionProvider, (_, next) => session.value = next);

  final router = GoRouter(
    initialLocation: Routes.home,
    refreshListenable: session,
    redirect: (context, state) {
      final location = state.matchedLocation;
      if (!session.value.ready) {
        return location == Routes.splash ? null : Routes.splash;
      }
      if (!session.value.welcomeComplete) {
        return location == Routes.welcome ? null : Routes.welcome;
      }
      if (location == Routes.splash || location == Routes.welcome) {
        return Routes.home;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (context, state) => const BrandSplash(),
      ),
      GoRoute(
        path: Routes.welcome,
        builder: (context, state) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.compare,
                builder: (context, state) => const ComparisonScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.history,
                builder: (context, state) => const HistoryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.settings,
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: Routes.analysis,
        redirect: (context, state) => state.extra is XFile ? null : Routes.home,
        builder: (context, state) =>
            AnalysisScreen(photo: state.extra! as XFile),
      ),
      GoRoute(
        path: Routes.camera,
        builder: (context, state) => const LiveCameraScreen(),
      ),
      GoRoute(
        path: Routes.courseLab,
        builder: (context, state) => const CourseLabScreen(),
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    session.dispose();
  });
  return router;
});
