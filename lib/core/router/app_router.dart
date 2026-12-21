import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/repositories/auth_repository.dart';
import '../../ui/views/splash/splash_view.dart';
import '../../ui/views/login/login_view.dart';
import '../../ui/views/login/email_login_view.dart';
import '../../ui/views/home/home_view.dart';
import '../../ui/views/today/today_view.dart';
import '../../ui/views/health/health_view.dart';
import '../../ui/views/ai_coach/ai_coach_view.dart';
import '../../ui/views/community/community_view.dart';
import '../../ui/views/community/post_detail_view.dart';
import '../../ui/views/community/post_editor_view.dart';
import '../../ui/views/pet_management/pet_management_view.dart';
import '../../ui/views/profile/profile_view.dart';
import '../../ui/views/report/vet_report_view.dart';
import '../../ui/views/libre/libre_connect_view.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorTodayKey = GlobalKey<NavigatorState>(
  debugLabel: 'todayShell',
);
final _shellNavigatorHealthKey = GlobalKey<NavigatorState>(
  debugLabel: 'healthShell',
);
final _shellNavigatorAiCoachKey = GlobalKey<NavigatorState>(
  debugLabel: 'aiCoachShell',
);
final _shellNavigatorCommunityKey = GlobalKey<NavigatorState>(
  debugLabel: 'communityShell',
);

final routerProvider = Provider<GoRouter>((ref) {
  // 인증 상태를 watch하면 토큰 갱신 같은 이벤트마다 GoRouter가 새로 만들어져 화면 전체가 다시 그려진다.
  // 라우터는 한 번만 만들고, 로그인 여부가 바뀔 때만 redirect를 다시 평가한다.
  final authRefresh = ValueNotifier<bool>(false);
  ref.listen<bool>(
    authStateProvider.select((s) => s.value?.session != null),
    (_, isAuth) => authRefresh.value = isAuth,
  );

  final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: authRefresh,
    redirect: (context, state) {
      final authState = ref.read(authStateProvider);
      if (!authState.hasValue) return null;

      final isAuth = authState.value?.session != null;
      final location = state.matchedLocation;

      if (location == '/splash') return null;

      // 미인증 상태에서 /login 또는 /login/email이 아닌 다른 경로에 접속할 때만 /login으로 리다이렉트
      if (!isAuth &&
          location != '/login' &&
          location != '/login/email' &&
          location != '/login-callback') {
        return '/login';
      }

      // 인증 완료 상태에서 로그인 관련 화면에 있으면 홈으로 이동
      if (isAuth &&
          (location == '/login' ||
              location == '/login/email' ||
              location == '/splash')) {
        return '/home/today';
      }

      if (isAuth && location == '/home') {
        return '/home/today';
      }

      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (context, state) => const SplashView()),
      GoRoute(
        path: '/login-callback',
        builder: (context, state) =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      GoRoute(
        path: '/login',
        // 스플래시에서 넘어올 때 고양이가 Hero로 날아가도록 부드럽게 겹쳐 보인다
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          transitionDuration: const Duration(milliseconds: 450),
          reverseTransitionDuration: const Duration(milliseconds: 250),
          child: const LoginView(),
          transitionsBuilder: (context, animation, _, child) => FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
            child: child,
          ),
        ),
        routes: [
          GoRoute(
            path: 'email',
            builder: (context, state) => const EmailLoginView(),
          ),
        ],
      ),
      // 계정·알림 설정은 각 탭 상단의 톱니에서 연다
      GoRoute(
        path: '/settings',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ProfileView(),
      ),
      // 수의사용 리포트: 하단 탭을 덮는다. ?days=7|14|30
      GoRoute(
        path: '/report',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => VetReportView(
          initialDays:
              int.tryParse(state.uri.queryParameters['days'] ?? '') ?? 14,
        ),
      ),
      // 리브레(연속 혈당) 연결: 하단 탭을 덮는다
      GoRoute(
        path: '/libre',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const LibreConnectView(),
      ),
      // 글 상세·글쓰기는 하단 탭을 덮도록 최상위 내비게이터에서 연다
      GoRoute(
        path: '/community/write',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const PostEditorView(),
      ),
      GoRoute(
        path: '/community/post/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            PostDetailView(postId: state.pathParameters['id']!),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return HomeView(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            navigatorKey: _shellNavigatorTodayKey,
            routes: [
              GoRoute(
                path: '/home/today',
                builder: (context, state) => const TodayView(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _shellNavigatorHealthKey,
            routes: [
              GoRoute(
                path: '/home/health',
                builder: (context, state) => HealthView(
                  initialSegment: HealthSegment.parse(
                    state.uri.queryParameters['tab'],
                  ),
                ),
                routes: [
                  GoRoute(
                    path: 'pets',
                    builder: (context, state) => const PetManagementView(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _shellNavigatorAiCoachKey,
            routes: [
              GoRoute(
                path: '/home/ai-coach',
                builder: (context, state) => const AiCoachView(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _shellNavigatorCommunityKey,
            routes: [
              GoRoute(
                path: '/home/community',
                builder: (context, state) => const CommunityView(),
              ),
            ],
          ),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    authRefresh.dispose();
  });

  return router;
});
