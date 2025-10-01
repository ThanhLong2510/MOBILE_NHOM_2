import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/test/test_screen.dart';
import '../../screens/result/result_screen.dart';
import '../../screens/stats/stats_screen.dart';
import '../../screens/fill_blanks/fill_blanks_screen.dart';
import '../../screens/dictation/dictation_screen.dart';
import '../../screens/practice_parts/practice_parts_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../services/database_service.dart';
import '../../screens/reading/part_timer_selection_screen.dart';
import '../../screens/listening/listening_part_timer_selection_screen.dart';
import '../../screens/listening_practice/listening_practice_screen.dart';


class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      // Home Screen
      
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      
      // Auth routes
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),
      
      // Test Screen - Updated to use database
      GoRoute(
        path: '/test/:testId',
        name: 'test',
        builder: (context, state) {
          final testId = state.pathParameters['testId']!;
          final sessionType = state.uri.queryParameters['sessionType'] ?? 'full_test';
          return TestScreen(
            testId: testId,
            sessionType: sessionType,
          );
        },
      ),
      
      // Legacy test route with TestItem (for backward compatibility)
      GoRoute(
        path: '/test-item',
        name: 'test-item',
        builder: (context, state) {
          return _buildTestSelectionScreen();
        },
      ),
      
      // Test selection screen
      GoRoute(
        path: '/test-selection',
        name: 'test-selection',
        builder: (context, state) => _buildTestSelectionScreen(),
      ),
      
      // Fill Blanks Screen (Nghe điền từ) - redirect to listening practice
      GoRoute(
        path: '/fill-blanks',
        name: 'fill-blanks',
        builder: (context, state) => const FillBlanksScreen(),
      ),
      
      // Dictation Screen (Nghe chép) - redirect to listening practice
      GoRoute(
        path: '/dictation',
        name: 'dictation',
        builder: (context, state) => const DictationScreen(),
      ),
      
      // Practice Parts Screen (Luyện đề) - redirect to reading practice
      GoRoute(
        path: '/practice-parts',
        name: 'practice-parts',
        builder: (context, state) => const PracticePartsScreen(),
      ),
      
      // Listening practice
      GoRoute(
        path: '/listening-practice',
        name: 'listening-practice',
        builder: (context, state) =>  const ListeningPracticeScreen(),
      ),
      
      // Reading practice
      GoRoute(
        path: '/reading-practice',
        name: 'reading-practice',
        builder: (context, state) => _buildReadingPracticeScreen(),
      ),
      
      // Result Screen - Updated to handle session ID
      GoRoute(
        path: '/result',
        name: 'result',
        builder: (context, state) {
          final sessionId = state.uri.queryParameters['sessionId'];
          
          if (sessionId != null && sessionId.isNotEmpty) {
            return ResultScreen(sessionId: sessionId);
          }
          
          if (state.extra != null) {
            return _buildResultPlaceholder();
          }
          
          return _buildResultPlaceholder();
        },
      ),
      
      // Stats Screen - Updated version
      GoRoute(
        path: '/stats',
        name: 'stats',
        builder: (context, state) => const StatsScreen(),
      ),
      
      // Profile and other routes
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => _buildProfileScreen(),
      ),
    ],
    
    // Error handling
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(
        title: const Text('Lỗi'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              const Text(
                'Trang không tìm thấy',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Đường dẫn: ${state.matchedLocation}',
                style: const TextStyle(color: Colors.grey),
              ),
              if (state.error != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Lỗi: ${state.error}',
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => context.go('/'),
                  child: const Text('Về trang chủ'),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );


  // Test selection screen with database integration
  static Widget _buildTestSelectionScreen() {
    return Builder(
      builder: (context) => Scaffold(
        appBar: AppBar(
          title: const Text('Chọn đề thi'),
          backgroundColor: const Color(0xFF4CAF50),
          foregroundColor: Colors.white,
        ),
        body: FutureBuilder<List<Map<String, dynamic>>>(
          future: DatabaseService.getAvailableTests(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF4CAF50)),
                ),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 64, color: Colors.grey),
                      const SizedBox(height: 16),
                      Text(
                        'Lỗi: ${snapshot.error}',
                        style: const TextStyle(color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => context.go('/'),
                        child: const Text('Về trang chủ'),
                      ),
                    ],
                  ),
                ),
              );
            }

            final tests = snapshot.data ?? [];
            if (tests.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.quiz_outlined, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'Chưa có đề thi nào',
                        style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () => context.go('/'),
                        child: const Text('Về trang chủ'),
                      ),
                    ],
                  ),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: tests.length,
              itemBuilder: (context, index) {
                final test = tests[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFF4CAF50),
                      radius: 25,
                      child: Text(
                        ((test['type'] as String? ?? 'T').toUpperCase()).substring(0, 1),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    title: Text(
                      test['name'] as String? ?? 'Unknown Test',
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (test['description'] != null && test['description'].toString().isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            test['description'] as String,
                            style: const TextStyle(fontSize: 14),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(Icons.quiz, size: 16, color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Text(
                              '${test['total_questions'] ?? 200} câu',
                              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                            ),
                            const SizedBox(width: 16),
                            Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Text(
                              '${test['duration_minutes'] ?? 120} phút',
                              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ],
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, color: Color(0xFF4CAF50)),
                    onTap: () {
                      context.push('/test/${test['id']}');
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  

  static Widget _buildReadingPracticeScreen() {
    return Builder(
      builder: (context) => Scaffold(
        appBar: AppBar(
          title: const Text('Luyện tập Đọc'),
          backgroundColor: const Color(0xFFFF9800),
          foregroundColor: Colors.white,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFFF9800),
                    radius: 25,
                    child: Icon(Icons.menu_book, color: Colors.white, size: 24),
                  ),
                  title: const Text(
                    'Luyện tập Reading',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  subtitle: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 4),
                      Text('Parts 5-7 • 75 phút'),
                      SizedBox(height: 4),
                      Text(
                        'Luyện tập kỹ năng đọc với các câu hỏi từ Part 5 đến Part 7',
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, color: Color(0xFFFF9800)),
                  onTap: () {
                    context.push('/test/ets2024_test01?sessionType=practice_reading');
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget r(String sessionId) {
    return ResultScreen(sessionId: sessionId);
  }

  static Future<Map<String, dynamic>?> _getSessionResult(String sessionId) async {
    try {
      final db = await DatabaseService.database;
      final result = await db.query(
        'test_sessions',
        where: 'id = ?',
        whereArgs: [sessionId],
        limit: 1,
      );
      return result.isNotEmpty ? result.first : null;
    } catch (e) {
      print('Error getting session result: $e');
      return null;
    }
  }

  static Widget _buildResultPlaceholder({String? sessionId}) {
    return Builder(
      builder: (context) => Scaffold(
        appBar: AppBar(
          title: const Text('Kết quả'),
          backgroundColor: const Color(0xFF4CAF50),
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.assessment, size: 80, color: Color(0xFF4CAF50)),
                const SizedBox(height: 24),
                const Text(
                  'Kết quả bài thi',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                if (sessionId != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Session ID: $sessionId',
                      style: const TextStyle(fontSize: 12, fontFamily: 'monospace', color: Colors.grey),
                    ),
                  ),
                ],
                const SizedBox(height: 32),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4CAF50).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF4CAF50).withOpacity(0.3)),
                  ),
                  child: const Text(
                    'Result Screen sẽ được cập nhật để hiển thị kết quả từ database',
                    style: TextStyle(fontWeight: FontWeight.w500),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => context.go('/stats'),
                        icon: const Icon(Icons.analytics),
                        label: const Text('Thống kê'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => context.go('/'),
                        icon: const Icon(Icons.home),
                        label: const Text('Trang chủ'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Widget _buildProfileScreen() {
    return Builder(
      builder: (context) => Scaffold(
        appBar: AppBar(
          title: const Text('Hồ sơ'),
          backgroundColor: const Color(0xFF4CAF50),
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircleAvatar(
                  radius: 50,
                  backgroundColor: Color(0xFF4CAF50),
                  child: Text(
                    'U',
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'User Profile',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 32),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4CAF50).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF4CAF50).withOpacity(0.3)),
                  ),
                  child: const Text(
                    'Profile sẽ được implement với AuthService',
                    style: TextStyle(fontWeight: FontWeight.w500),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => context.go('/'),
                    child: const Text('Về trang chủ'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}