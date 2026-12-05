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
import '../../features/courses/presentation/pages/course_detail_page.dart';
import '../../features/notes/presentation/pages/notes_page.dart';
import '../../features/library/presentation/pages/library_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/admin/presentation/pages/admin_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/home/presentation/pages/home_page.dart';

class SessionManager {
  final AuthClient authClient;
  final SecureStorage storage;
  SessionManager({required this.authClient, required this.storage});

  Future<String?> get accessToken async =>
      (await storage.loadTokens())?.accessToken;
  bool _refreshing = false;

  Future<TokenModel?> refreshSession() async {
    final tokens = await storage.loadTokens();
    if (tokens == null || tokens.refreshToken.isEmpty) return null;
    if (_refreshing) {
      while (_refreshing) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      return storage.loadTokens();
    }
    _refreshing = true;
    try {
      final data = await authClient.refresh(refreshToken: tokens.refreshToken);
      final updated = TokenModel.fromJson(data);
      await storage.saveTokens(updated);
      return updated;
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
        // La sesión local se limpia aunque la red no esté disponible.
      }
    }
    await storage.clearTokens();
  }

  bool isAuthenticated(TokenModel? tokens) =>
      tokens != null && tokens.accessToken.isNotEmpty;
}

final sessionManager =
    SessionManager(authClient: AuthClient(), storage: SecureStorage());

final appRouter = GoRouter(
  initialLocation: '/splash',
  redirect: (context, state) async {
    final tokens = await sessionManager.storage.loadTokens();
    final authenticated = sessionManager.isAuthenticated(tokens);
    final location = state.matchedLocation;
    final isPublic = location == '/login' || location == '/register';
    if (location == '/splash') return authenticated ? '/home' : '/login';
    if (!authenticated && !isPublic) return '/login';
    if (authenticated && isPublic) return '/home';
    if (authenticated && location == '/admin') {
      try {
        final profile = await sessionManager.authClient
            .getProfile(accessToken: tokens!.accessToken);
        if (profile['role'] != 'admin') return '/profile';
      } catch (_) {
        // La pantalla de administración muestra el error de acceso y permite reintentar.
      }
    }
    return null;
  },
  routes: [
    GoRoute(path: '/splash', builder: (_, __) => const SplashPage()),
    GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
    GoRoute(path: '/register', builder: (_, __) => const RegisterPage()),
    ShellRoute(
      builder: (context, state, child) =>
          MainShell(location: state.matchedLocation, child: child),
      routes: [
        GoRoute(path: '/home', builder: (_, __) => const HomePage()),
        GoRoute(path: '/courses', builder: (_, __) => const CoursesPage()),
        GoRoute(
          path: '/courses/:courseId',
          builder: (_, state) => CourseDetailPage(
            courseId: state.pathParameters['courseId'] ?? '',
          ),
        ),
        GoRoute(path: '/profile', builder: (_, __) => const ProfilePage()),
        GoRoute(path: '/notes', builder: (_, __) => const NotesPage()),
        GoRoute(path: '/library', builder: (_, __) => const LibraryPage()),
        GoRoute(path: '/admin', builder: (_, __) => const AdminPage()),
        GoRoute(path: '/settings', builder: (_, __) => const SettingsPage()),
        GoRoute(
            path: '/lesson/:id',
            builder: (_, state) =>
                LessonPage(lessonId: state.pathParameters['id'] ?? '')),
        GoRoute(
            path: '/practice/:lessonId',
            builder: (_, state) =>
                PracticePage(lessonId: state.pathParameters['lessonId'] ?? '')),
        GoRoute(
            path: '/result/:lessonId',
            builder: (_, state) {
              final result = state.extra as Map<String, dynamic>? ?? {};
              return ResultPage(result: result);
            }),
      ],
    ),
  ],
);

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(
      body: Center(
          child:
              CircularProgressIndicator(semanticsLabel: 'Restaurando sesión')));
}

class MainShell extends StatelessWidget {
  final Widget child;
  final String location;
  const MainShell({super.key, required this.child, required this.location});

  int get _index {
    if (location == '/notes') return 1;
    if (location == '/library') return 2;
    if (location == '/profile' ||
        location == '/settings' ||
        location == '/admin') return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: child,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (index) => context
              .go(const ['/home', '/notes', '/library', '/profile'][index]),
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Inicio'),
            NavigationDestination(
                icon: Icon(Icons.sticky_note_2_outlined),
                selectedIcon: Icon(Icons.sticky_note_2),
                label: 'Apuntes'),
            NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(Icons.menu_book),
                label: 'Biblioteca'),
            NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Perfil'),
          ],
        ),
      );
}
