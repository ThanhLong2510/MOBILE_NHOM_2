import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'config/theme.dart';
import 'services/database_service.dart';
import 'services/json_loader_service.dart';
import 'services/auth_service.dart';  // ← THÊM DÒNG NÀY
import 'screens/main_screen.dart';
import 'screens/listening_practice/listening_practice_screen.dart';
import 'screens/reading_practice/reading_practice_screen.dart';
import 'screens/test/test_screen.dart';
import 'screens/reading/part5_screen.dart';
import 'screens/reading/part6_screen.dart';
import 'screens/reading/part7_screen.dart';
import 'screens/reading/part_timer_selection_screen.dart';
import 'screens/listening/listening_part_timer_selection_screen.dart';
import 'screens/listening/part1_screen.dart';
import 'screens/listening/part2_screen.dart';
import 'screens/listening/part3_screen.dart'; 
import 'screens/listening/part4_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/profile/edit_profile_screen.dart';
import 'screens/profile/change_password_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize database and load JSON data
  await _initializeApp();
  
  // Initialize AuthService  ← THÊM DÒNG NÀY
  await AuthService.initialize();
  
  runApp(MyApp());
}

Future<void> _initializeApp() async {
  try {
    print('Initializing database...');
    await DatabaseService.database;
    print('Database initialized successfully');
    
    final isLoaded = await JsonLoaderService.isJsonDataLoaded();
    
    if (!isLoaded) {
      print('Loading JSON data for the first time...');
      await JsonLoaderService.loadJsonDataToDatabase();
      print('JSON data loaded successfully');
    } else {
      print('JSON data already exists in database');
    }
    
    final tests = await DatabaseService.getAvailableTests();
    print('Available tests: ${tests.length}');
    for (var test in tests) {
      print('- ${test['id']}: ${test['name']} (${test['question_count'] ?? 0} questions)');
    }
    
  } catch (e) {
    print('Error initializing app: $e');
  }
}

class MyApp extends StatelessWidget {
  MyApp({super.key});

  final GoRouter _router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const MainScreen(),  // ← THÊM ROUTE NÀY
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
        path: '/edit-profile',
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/change-password',
        builder: (context, state) => const ChangePasswordScreen(),
      ),
      GoRoute(
        path: '/listening-practice',
        builder: (context, state) => const ListeningPracticeScreen(),
      ),
      GoRoute(
        path: '/reading-practice',
        builder: (context, state) => const ReadingPracticeScreen(),
      ),

      // Listening Part Timer Selection Routes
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

      // Reading Timer selection routes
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
      
      // Part screens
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
        path: '/test/:testId',
        builder: (context, state) {
          final testId = state.pathParameters['testId'];
          if (testId == null) {
            return Scaffold(
              appBar: AppBar(title: const Text('Error')),
              body: const Center(
                child: Text('Invalid test ID'),
              ),
            );
          }
          final sessionType = state.uri.queryParameters['sessionType'] ?? 'full_test';
          return TestScreen(
            testId: testId,
            sessionType: sessionType,
          );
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
            Text('Page not found: ${state.uri.toString()}'),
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
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}