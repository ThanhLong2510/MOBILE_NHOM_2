import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'config/theme.dart';
import 'services/database_service.dart';
import 'services/json_loader_service.dart';
import 'screens/main_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/practice/practice_screen.dart';
import 'screens/reading_practice/reading_practice_screen.dart';
import 'screens/reading/part5_screen.dart';
import 'screens/reading/part6_screen.dart';
import 'screens/reading/part7_screen.dart';
import 'screens/reading/part_timer_selection_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  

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
    routes: [
      GoRoute(path: '/', builder: (context, state) => const MainScreen()),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
          path: '/register', builder: (context, state) => const RegisterScreen()),
      GoRoute(
          path: '/practice', builder: (context, state) => const PracticeScreen()),
      GoRoute(
          path: '/reading-practice',
          builder: (context, state) => const ReadingPracticeScreen()),
      GoRoute(
        path: '/reading/part5/timer',
        builder: (context, state) => const PartTimerSelectionScreen(
          partNumber: 5,
          partTitle: 'Part 5: Incomplete Sentences',
          partColor: Color(0xFF4CAF50),
          nextRoute: '/reading/part5',
        ),
      ),
      GoRoute(
        path: '/reading/part6/timer',
        builder: (context, state) => const PartTimerSelectionScreen(
          partNumber: 6,
          partTitle: 'Part 6: Text Completion',
          partColor: Color(0xFF2196F3),
          nextRoute: '/reading/part6',
        ),
      ),
      GoRoute(
        path: '/reading/part7/timer',
        builder: (context, state) => const PartTimerSelectionScreen(
          partNumber: 7,
          partTitle: 'Part 7: Reading Comprehension',
          partColor: Color(0xFF9C27B0),
          nextRoute: '/reading/part7',
        ),
      ),
      GoRoute(
          path: '/reading/part5',
          builder: (context, state) => const Part5Screen()),
      GoRoute(
          path: '/reading/part6',
          builder: (context, state) => const Part6Screen()),
      GoRoute(
          path: '/reading/part7',
          builder: (context, state) => const Part7Screen()),
      
      
    ],
    errorBuilder: (context, state) => Scaffold(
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
    ),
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