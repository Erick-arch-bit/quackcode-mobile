import 'package:flutter/material.dart';
import 'core/router/app_router.dart';
import 'core/storage/secure_storage.dart';
import 'core/clients/auth_client.dart';
import 'core/clients/learning_client.dart';
import 'features/auth/application/providers/auth_provider.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/data/datasources/auth_remote_datasource.dart';
import 'features/courses/data/repositories/course_repository_impl.dart';
import 'features/courses/data/datasources/course_remote_datasource.dart';
import 'core/theme/theme_controller.dart';

/// Service locator simple para inyección de dependencias sin paquetes externos.
class ServiceLocator {
  static late final SecureStorage storage;
  static late final AuthClient authClient;
  static late final LearningClient learningClient;
  static late final AuthRemoteDataSource authRemote;
  static late final AuthRepositoryImpl authRepository;
  static late final AuthProvider authProvider;
  static late final CourseRemoteDataSource courseRemote;
  static late final CourseRepositoryImpl courseRepository;

  static void init() {
    storage = SecureStorage();
    authClient = AuthClient();
    learningClient = LearningClient();
    authRemote = AuthRemoteDataSource(client: authClient);
    authRepository = AuthRepositoryImpl(remote: authRemote, storage: storage);
    authProvider = AuthProvider(storage: storage, client: authClient);
    courseRemote = CourseRemoteDataSource(client: learningClient);
    courseRepository = CourseRepositoryImpl(remote: courseRemote);
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  ServiceLocator.init();
  await themeController.load();
  runApp(const QuackCodeApp());
}

class QuackCodeApp extends StatelessWidget {
  const QuackCodeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: themeController,
      builder: (context, _) => MaterialApp.router(
        title: 'QuackCode',
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFFF4F8F2),
          colorScheme: ColorScheme.fromSeed(
                  seedColor: const Color(0xFF15803D),
                  brightness: Brightness.light)
              .copyWith(
                  surface: Colors.white,
                  primary: const Color(0xFF15803D),
                  secondary: const Color(0xFF2563EB),
                  error: const Color(0xFFB91C1C)),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFFF4F8F2),
            surfaceTintColor: Colors.transparent,
            centerTitle: false,
            titleTextStyle: TextStyle(
              color: Color(0xFF173323),
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
          cardTheme: CardThemeData(
            color: Colors.white,
            elevation: 0,
            margin: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: Color(0xFFE1EADF)),
            ),
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              minimumSize: const Size(48, 52),
              backgroundColor: const Color(0xFF58CC02),
              foregroundColor: const Color(0xFF173323),
              textStyle: const TextStyle(fontWeight: FontWeight.w800),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFF46A302), width: 2),
              ),
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(48, 52),
              backgroundColor: const Color(0xFF58CC02),
              foregroundColor: const Color(0xFF173323),
              elevation: 0,
              textStyle: const TextStyle(fontWeight: FontWeight.w800),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFF46A302), width: 2),
              ),
            ),
          ),
          navigationBarTheme: NavigationBarThemeData(
            backgroundColor: Colors.white,
            indicatorColor: const Color(0xFFE6F7D9),
            labelTextStyle:
                WidgetStateProperty.resolveWith((states) => TextStyle(
                      fontWeight: states.contains(WidgetState.selected)
                          ? FontWeight.w800
                          : FontWeight.w600,
                      color: states.contains(WidgetState.selected)
                          ? const Color(0xFF287D0A)
                          : const Color(0xFF64746A),
                    )),
          ),
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFF111B15),
          colorScheme: ColorScheme.fromSeed(
                  seedColor: const Color(0xFF15803D),
                  brightness: Brightness.dark)
              .copyWith(
                  surface: const Color(0xFF111827),
                  primary: const Color(0xFF4ADE80),
                  secondary: const Color(0xFF60A5FA),
                  error: const Color(0xFFF87171)),
        ),
        themeMode: themeController.mode,
        routerConfig: appRouter,
      ),
    );
  }
}
