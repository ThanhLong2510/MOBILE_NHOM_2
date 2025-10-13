// lib/main.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';

// Theme
import 'config/theme.dart';

// Services
import 'services/database_service.dart';
import 'services/json_loader_service.dart';
//import 'services/auth_service.dart'; // nếu chưa có có thể tạm comment

// Screens (root + feature)
import 'screens/main_screen.dart';
import 'screens/listening_practice/listening_practice_screen.dart';
import 'screens/reading_practice/reading_practice_screen.dart';
import 'screens/test/test_screen.dart';
import 'screens/reading/part5_screen.dart';
import 'screens/reading/part6_screen.dart';
import 'screens/reading/part7_screen.dart';
import 'screens/reading/part_timer_selection_screen.dart';
import 'screens/listening/listening_part_timer_selection_screen.dart';
import 'screens/listening/parts/part1_screen.dart';
import 'screens/listening/parts/part2_screen.dart';
import 'screens/listening/parts/part3_screen.dart';
import 'screens/listening/parts/part4_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/listening/parts/parts_menu_screen.dart';
import 'screens/listening/cloze/part1_cloze_screen.dart';
import 'screens/listening/listening_hub_screen.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1) Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 2) SQLite mở + seed JSON lần đầu
  await _initializeApp();

  // 3) AuthService (nếu dùng)
  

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
    // In ra log để debug nếu cần
    // ignore: avoid_print
    print('Error initializing app: $e');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // GoRouter cho toàn app (MainScreen là trang gốc có Convex Bottom Bar)
  static final GoRouter _router = GoRouter(
    initialLocation: '/',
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
        path: '/listening-practice',
        builder: (context, state) => const ListeningPracticeScreen(),
      ),
      GoRoute(
        path: '/reading-practice',
        builder: (context, state) => const ReadingPracticeScreen(),
      ),

      // Listening – chọn thời gian
      GoRoute(
        path: '/listening/part1/timer',
        name: 'listening-part1-timer',
        builder: (context, state) => const ListeningPartTimerSelectionScreen(
          partNumber: 1,
          partName: 'Part 1: Photographs',
        ),
      ),
      GoRoute(
        path: '/listening/part2/timer',
        name: 'listening-part2-timer',
        builder: (context, state) => const ListeningPartTimerSelectionScreen(
          partNumber: 2,
          partName: 'Part 2: Question-Response',
        ),
      ),
      GoRoute(
        path: '/listening/part3/timer',
        name: 'listening-part3-timer',
        builder: (context, state) => const ListeningPartTimerSelectionScreen(
          partNumber: 3,
          partName: 'Part 3: Conversations',
        ),
      ),
      GoRoute(
        path: '/listening/part4/timer',
        name: 'listening-part4-timer',
        builder: (context, state) => const ListeningPartTimerSelectionScreen(
          partNumber: 4,
          partName: 'Part 4: Talks',
        ),
      ),

      // Reading – chọn thời gian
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

      // Reading – màn thi
      GoRoute(
        path: '/reading/part5',
        builder: (context, state) => const Part5Screen(),
      ),
      GoRoute(
        path: '/reading/part6',
        builder: (context, state) => const Part6Screen(),
      ),
      GoRoute(
        path: '/reading/part7',
        builder: (context, state) => const Part7Screen(),
      ),
      GoRoute(
        path: '/listening-hub',                 // ⬅️ alias bạn muốn
        builder: (context, state) => const ListeningHubScreen(),
      ),
      GoRoute(
        path: '/listening/part1/cloze',
        builder: (context, state) => const Part1ClozeScreen(),
      ),


      // Full test hoặc test theo id
      GoRoute(
        path: '/test/:testId',
        builder: (context, state) {
          final testId = state.pathParameters['testId'];
          if (testId == null) {
            return Scaffold(
              appBar: AppBar(title: const Text('Error')),
              body: const Center(child: Text('Invalid test ID')),
            );
          }
          final sessionType =
              state.uri.queryParameters['sessionType'] ?? 'full_test';
          return TestScreen(testId: testId, sessionType: sessionType);
        },
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Error')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Page not found: ${state.uri}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/'),
              child: const Text('Go Home'),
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
      routerConfig: _router, // 👈 có GoRouter trong context
    );
  }
}
