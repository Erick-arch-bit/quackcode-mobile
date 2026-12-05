/// Navegación con GoRouter y guard de sesión.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../clients/auth_client.dart';
import '../storage/secure_storage.dart';
import '../models/token_model.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/lessons/presentation/pages/lesson_page.dart';
import '../../features/practice/presentation/pages/practice_page.dart';
import '../../features/practice/presentation/pages/result_page.dart';
import '../../features/courses/presentation/pages/courses_page.dart';

class SessionManager {
  final AuthClient authClient;
  final SecureStorage storage;

  SessionManager({required this.authClient, required this.storage});

  /// Token de acceso actual (si existe)
  Future<String?> get accessToken async {
    final tokens = await storage.loadTokens();
    return tokens?.accessToken;
  }

  /// Refresh coordinado (simple mutex con flag booleano)
  bool _refreshing = false;

  Future<TokenModel?> refreshSession() async {
    final tokens = await storage.loadTokens();
    if (tokens == null || tokens.refreshToken.isEmpty) return null;
    if (_refreshing) {
      // Esperar a que termine el refresh en curso
      while (_refreshing) {
        await Future.delayed(const Duration(milliseconds: 100));
      }
      return storage.loadTokens();
    }
    _refreshing = true;
    try {
      final data = await authClient.refresh(refreshToken: tokens.refreshToken);
      final newTokens = TokenModel.fromJson(data);
      await storage.saveTokens(newTokens);
      return newTokens;
    } catch (_) {
      await storage.clearTokens();
      rethrow;
    } finally {
      _refreshing = false;
    }
  }

  Future<void> logout() async {
    final tokens = await storage.loadTokens();
    if (tokens != null) {
      try {
        await authClient.logout(refreshToken: tokens.refreshToken);
      } catch (_) {
        // ignorar errores de red al hacer logout
      }
    }
    await storage.clearTokens();
  }

  bool isAuthenticated(TokenModel? tokens) =>
      tokens != null && tokens.accessToken.isNotEmpty;
}

final sessionManager = SessionManager(
  authClient: AuthClient(),
  storage: SecureStorage(),
);

/// Guard de sesión para rutas protegidas.
class AuthGuard {
  static Future<bool> canAccess(SessionManager session) async {
    final tokens = await session.storage.loadTokens();
    return session.isAuthenticated(tokens);
  }
}

/// Configuración de rutas.
final appRouter = GoRouter(
  initialLocation: '/splash',
  redirect: (context, state) async {
    final tokens = await sessionManager.storage.loadTokens();
    final isAuthenticated = sessionManager.isAuthenticated(tokens);
    final loggingIn =
        state.uri.toString() == '/login' ||
        state.uri.toString() == '/register';
    final isSplash = state.uri.toString() == '/splash';

    if (isSplash) {
      return isAuthenticated ? '/home' : '/login';
    }

    if (!isAuthenticated && !loggingIn) {
      return '/login';
    }
    return null;
  },
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashPage(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterPage(),
    ),
    ShellRoute(
      builder: (context, state, child) => MainShell(child: child),
      routes: [
        GoRoute(
          path: '/home',
          builder: (context, state) => const HomePage(),
        ),
        GoRoute(
          path: '/courses',
          builder: (context, state) => const CoursesPage(),
        ),
        GoRoute(
          path: '/profile',
          builder: (context, state) => const ProfilePage(),
        ),
      ],
    ),
    GoRoute(
      path: '/lesson/:id',
      builder: (context, state) =>
          LessonPage(lessonId: state.pathParameters['id'] ?? ''),
    ),
    GoRoute(
      path: '/practice/:lessonId',
      builder: (context, state) =>
          PracticePage(lessonId: state.pathParameters['lessonId'] ?? ''),
    ),
    GoRoute(
      path: '/result/:lessonId',
      builder: (context, state) {
        final result = state.extra as Map<String, dynamic>? ?? {};
        return ResultPage(result: result);
      },
    ),
    GoRoute(
      path: '/notes',
      builder: (context, state) => const NotesPage(),
    ),
    GoRoute(
      path: '/library',
      builder: (context, state) => const LibraryPage(),
    ),
    GoRoute(
      path: '/admin',
      builder: (context, state) => const AdminPage(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsPage(),
    ),
  ],
);

/// Placeholder de páginas aún no implementadas.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});
  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: Text('Cargando sesión...')));
}

class MainShell extends StatelessWidget {
  final Widget child;
  const MainShell({super.key, required this.child});
  @override
  Widget build(BuildContext context) => Scaffold(body: child);
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Inicio')));
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Perfil')));
}

class NotesPage extends StatelessWidget {
  const NotesPage({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Notas')));
}

class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Biblioteca')));
}

class AdminPage extends StatelessWidget {
  const AdminPage({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Admin')));
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Configuración')));
}
