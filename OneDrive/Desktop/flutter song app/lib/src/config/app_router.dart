import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../features/auth/application/auth_controller.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/register_screen.dart';
import '../features/browse/presentation/album_detail_screen.dart';
import '../features/browse/presentation/playlist_screen.dart';
import '../features/library/presentation/library_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/search/presentation/search_screen.dart';
import '../common/widgets/app_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final goRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authControllerProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/home',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            navigatorKey: _shellNavigatorKey,
            routes: [
              GoRoute(
                path: '/home',
                name: HomeScreen.routeName,
                pageBuilder: (context, state) => const NoTransitionPage(child: HomeScreen()),
              ),
            ],
          ),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/search',
              name: SearchScreen.routeName,
              pageBuilder: (context, state) => const NoTransitionPage(child: SearchScreen()),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/library',
              name: LibraryScreen.routeName,
              pageBuilder: (context, state) => const NoTransitionPage(child: LibraryScreen()),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/settings',
              name: SettingsScreen.routeName,
              pageBuilder: (context, state) => const NoTransitionPage(child: SettingsScreen()),
            ),
          ]),
        ],
      ),
      GoRoute(
        path: '/playlist/:id',
        name: PlaylistScreen.routeName,
        builder: (context, state) => PlaylistScreen(playlistId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/album/:id',
        name: AlbumDetailScreen.routeName,
        builder: (context, state) => AlbumDetailScreen(albumId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/login',
        name: LoginScreen.routeName,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: RegisterScreen.routeName,
        builder: (context, state) => const RegisterScreen(),
      ),
    ],
    redirect: (context, state) {
      final loggingIn = state.location == '/login' || state.location == '/register';
      final isAuthenticated = authState.status == AuthStatus.authenticated;

      if (!isAuthenticated && !loggingIn) {
        return '/login';
      }

      if (isAuthenticated && loggingIn) {
        return '/home';
      }

      return null;
    },
    observers: [
      HeroController(),
    ],
    extraCodec: const StandardCodec(),
  );
});

class StandardCodec extends Codec<dynamic, dynamic> {
  const StandardCodec();

  @override
  Converter<dynamic, dynamic> get decoder => const _IdentityConverter();

  @override
  Converter<dynamic, dynamic> get encoder => const _IdentityConverter();
}

class _IdentityConverter extends Converter<dynamic, dynamic> {
  const _IdentityConverter();

  @override
  dynamic convert(dynamic input) => input;
}

