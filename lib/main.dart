import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'services/database_service.dart';
import 'services/json_loader_service.dart';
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
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize database and load JSON data
  await _initializeApp();
  
  runApp(MyApp());
}

Future<void> _initializeApp() async {
  try {
    print('Initializing database...');
    // Initialize database first
    await DatabaseService.database;
    print('Database initialized successfully');
    
    // Check if JSON data is already loaded
    final isLoaded = await JsonLoaderService.isJsonDataLoaded();
    
    if (!isLoaded) {
      print('Loading JSON data for the first time...');
      await JsonLoaderService.loadJsonDataToDatabase();
      print('JSON data loaded successfully');
    } else {
      print('JSON data already exists in database');
    }
    
    // Debug: Show available tests
    final tests = await DatabaseService.getAvailableTests();
    print('Available tests: ${tests.length}');
    for (var test in tests) {
      print('- ${test['id']}: ${test['name']} (${test['question_count'] ?? 0} questions)');
    }
    
  } catch (e) {
    print('Error initializing app: $e');
    // Don't throw error - allow app to continue even if initialization fails
  }
}

class MyApp extends StatelessWidget {
  MyApp({super.key});

  // GoRouter configuration
  final GoRouter _router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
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
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2196F3),
        ),
        useMaterial3: true,
        textTheme: GoogleFonts.interTextTheme(),
        appBarTheme: AppBarTheme(
          centerTitle: true,
          titleTextStyle: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            textStyle: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}

// HomeScreen - Main screen with navigation options
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TOEIC Practice'),
        backgroundColor: const Color(0xFF2196F3),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF2196F3).withOpacity(0.1),
              Colors.white,
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const SizedBox(height: 20),
              // Welcome section
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF2196F3).withOpacity(0.1),
                        const Color(0xFF2196F3).withOpacity(0.05),
                      ],
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.school,
                        size: 64,
                        color: const Color(0xFF2196F3),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'TOEIC Practice App',
                        style: GoogleFonts.inter(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2196F3),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Luyện thi TOEIC hiệu quả với bài tập đa dạng',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              
              // Practice options
              _buildPracticeCard(
                context,
                icon: Icons.headphones,
                title: 'Listening Practice',
                subtitle: 'Parts 1-4 • Kỹ năng nghe',
                color: const Color(0xFF2196F3),
                onTap: () => context.push('/listening-practice'),
              ),
              const SizedBox(height: 16),
              _buildPracticeCard(
                context,
                icon: Icons.menu_book,
                title: 'Reading Practice',
                subtitle: 'Parts 5-7 • Kỹ năng đọc',
                color: const Color(0xFFFF9800),
                onTap: () => context.push('/reading-practice'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPracticeCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.3),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[800],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_forward_ios,
                  color: color,
                  size: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}