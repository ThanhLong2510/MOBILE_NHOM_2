import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_core/firebase_core.dart';
import 'services/notification_service.dart';
import 'firebase_options.dart';
import 'config/theme.dart';
import 'services/database_service.dart';
import 'services/json_loader_service.dart';
import 'screens/main_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/auth/change_password_screen.dart';
import 'screens/auth/edit_profile_screen.dart';
import 'screens/practice/practice_screen.dart';
import 'screens/reading_practice/reading_practice_screen.dart';
import 'screens/reading/test_selection_screen.dart';
import 'screens/reading/part_timer_selection_screen.dart';
import 'screens/reading/reading_test_screen.dart';
import 'screens/roadmap/roadmap_selection_screen.dart';
import 'screens/roadmap/roadmap_detail_screen.dart';
import 'screens/stats/stats_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await NotificationService.initialize();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await _initializeApp();
  
  runApp(const MyApp());
}

Future<void> _initializeApp() async {
  try {
    await DatabaseService.database;
    final isLoaded = await JsonLoaderService.isJsonDataLoaded();
    if (!isLoaded) {
      await JsonLoaderService.loadJsonDataToDatabase();
    }
  } catch (e) {
    // ignore: avoid_print
    print('Error initializing app: $e');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static final GoRouter _router = GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: true,
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const MainScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/change-password',
        builder: (context, state) => const ChangePasswordScreen(),
      ),
      GoRoute(
        path: '/edit-profile',
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/stats',
        builder: (context, state) => const StatsScreen(),
      ),
      GoRoute(
        path: '/practice',
        builder: (context, state) => const PracticeScreen(),
      ),
      GoRoute(
        path: '/reading',
        builder: (context, state) => const ReadingPracticeScreen(),
      ),
      // FLAT STRUCTURE - không dùng nested routes
      GoRoute(
        path: '/reading/part/:partNumber',
        builder: (context, state) {
          final part = int.parse(state.pathParameters['partNumber']!);
          print('DEBUG: GoRouter building TestSelectionScreen for part $part');
          return TestSelectionScreen(part: part);
        },
      ),
      GoRoute(
        path: '/reading/part/:partNumber/timer',
        builder: (context, state) {
          final part = int.parse(state.pathParameters['partNumber']!);
          final testId = state.uri.queryParameters['testId'] ?? '';
          print('DEBUG: GoRouter building PartTimerSelectionScreen - part: $part, testId: $testId');
          return PartTimerSelectionScreen(part: part, testId: testId);
        },
      ),
      GoRoute(
        path: '/reading/part/:partNumber/test',
        builder: (context, state) {
          final part = int.parse(state.pathParameters['partNumber']!);
          final testId = state.uri.queryParameters['testId'] ?? '';
          final timeLimit = int.parse(state.uri.queryParameters['timeLimit'] ?? '15');
          print('DEBUG: GoRouter building ReadingTestScreen - part: $part, testId: $testId, time: $timeLimit');
          return ReadingTestScreen(
            part: part,
            testId: testId,
            timeLimit: timeLimit,
          );
        },
      ),
      GoRoute(
        path: '/roadmap',
        builder: (context, state) => const RoadmapSelectionScreen(),
      ),
      GoRoute(
        path: '/roadmap/:roadmapId',
        builder: (context, state) {
          final roadmapId = state.pathParameters['roadmapId']!;
          return RoadmapDetailScreen(roadmapId: roadmapId);
        },
      ),
    ],
    errorBuilder: (context, state) {
      print('DEBUG: GoRouter caught unknown route: ${state.uri}');
      return Scaffold(
        appBar: AppBar(title: const Text('Lỗi')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Không tìm thấy trang: ${state.uri}'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.go('/'),
                child: const Text('Về trang chủ'),
              ),
            ],
          ),
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'TOEIC Practice App',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
    );
  }
}