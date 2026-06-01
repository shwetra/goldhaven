import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/splash_screen.dart';
import '../screens/login_screen.dart';
import '../screens/game_screen.dart';
import '../screens/history_screen.dart';
import '../screens/change_password_screen.dart';
import '../screens/bgplay_screen.dart';
import '../screens/jdbplay_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/game',
        builder: (context, state) => const GameScreen(),
      ),
      GoRoute(
        path: '/history',
        builder: (context, state) => const HistoryScreen(),
      ),
      GoRoute(
        path: '/change-password',
        builder: (context, state) => const ChangePasswordScreen(),
      ),
      GoRoute(
        path: '/bgplay/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return BgplayScreen(gameId: id);
        },
      ),
      GoRoute(
        path: '/jdbplay',
        builder: (context, state) {
          final gType = state.uri.queryParameters['gType'];
          final mType = state.uri.queryParameters['mType'];
          return JdbplayScreen(gType: gType, mType: mType);
        },
      ),
    ],
  );
}
