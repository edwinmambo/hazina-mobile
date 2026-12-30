import 'package:flutter_starter/features/auth/presentation/accept_invite_screen.dart';
import 'package:flutter_starter/features/auth/presentation/auth_controller.dart';
import 'package:flutter_starter/features/auth/presentation/login_screen.dart';
import 'package:flutter_starter/shared/widgets/hazina_shell_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final authNotifier = ValueNotifier<int>(0);
  ref
    ..listen(authControllerProvider, (_, _) {
      authNotifier.value++;
    })
    ..onDispose(authNotifier.dispose);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: authNotifier,
    redirect: (context, state) {
      final isAuthed = ref.read(authControllerProvider).isAuthenticated;
      final loc = state.matchedLocation;
      final onLogin = loc == '/login';
      final onInvite = loc.startsWith('/join/');
      if (!isAuthed && !onLogin && !onInvite) {
        return '/login';
      }
      if (isAuthed && onLogin) {
        return '/';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/login', name: 'login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/join/:code',
        name: 'join',
        builder: (context, state) {
          final code = state.pathParameters['code'] ?? '';
          return AcceptInviteScreen(inviteCode: code);
        },
      ),
      GoRoute(path: '/', name: 'home', builder: (context, state) => const HazinaShellScreen()),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const HazinaShellScreen(initialTab: 3),
      ),
    ],
  );
}
