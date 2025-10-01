import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/database_service.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  Map<String, dynamic>? userStats;
  List<Map<String, dynamic>> recentSessions = [];
  List<Map<String, dynamic>> partPerformance = [];
  bool isLoading = true;
  String? errorMessage;
  int? currentUserId; // Sẽ lấy từ authentication service hoặc SharedPreferences

  @override
  void initState() {
    super.initState();
    _getCurrentUser();
  }

  Future<void> _getCurrentUser() async {
    try {
      // TODO: Lấy user ID hiện tại từ authentication service hoặc SharedPreferences
      // Tạm thời dùng user ID = 1 để test
      currentUserId = 1;
      await _loadStats();
    } catch (e) {
      print('Error getting current user: $e');
      if (mounted) {
        setState(() {
          isLoading = false;
          errorMessage = 'Không thể tải thông tin người dùng. Vui lòng đăng nhập lại.';
        });
      }
    }
  }

  Future<void> _loadStats() async {
    if (currentUserId == null) return;

    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      // Load user stats
      final stats = await DatabaseService.getUserStats(currentUserId!);
      
      // Load recent test sessions
      final db = await DatabaseService.database;
      final sessions = await db.query(
        'test_sessions',
        where: 'user_id = ? AND is_completed = ?',
        whereArgs: [currentUserId, 1],
        orderBy: 'end_time DESC',
        limit: 5,
      );

      // Load part performance data
      final partStats = await _getPartPerformance(currentUserId!);
      
      if (mounted) {
        setState(() {
          userStats = stats;
          recentSessions = sessions;
          partPerformance = partStats;
          isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading stats: $e');
      if (mounted) {
        setState(() {
          isLoading = false;
          errorMessage = 'Không thể tải dữ liệu thống kê. Vui lòng thử lại.';
        });
      }
    }
  }

  Future<List<Map<String, dynamic>>> _getPartPerformance(int userId) async {
    final db = await DatabaseService.database;
    
    // Get user answers grouped by part
    final result = await db.rawQuery('''
      SELECT 
        q.part,
        COUNT(ua.id) as total_questions,
        SUM(ua.is_correct) as correct_answers,
        AVG(CAST(ua.is_correct AS REAL)) * 100 as accuracy
      FROM user_answers ua
      JOIN questions q ON ua.question_id = q.id
      JOIN test_sessions ts ON ua.session_id = ts.id
      WHERE ts.user_id = ? AND ts.is_completed = 1
      GROUP BY q.part
      ORDER BY q.part
    ''', [userId]);
    
    return result;
  }

  String _getSessionTypeName(String sessionType) {
    switch (sessionType) {
      case 'full_test': return 'Thi thử hoàn chỉnh';
      case 'practice_listening': return 'Luyện Listening';
      case 'practice_reading': return 'Luyện Reading';
      case 'dictation': return 'Nghe chép';
      default: return 'Luyện tập';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thống kê'),
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF4CAF50)),
        ),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              errorMessage!,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadStats,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
                foregroundColor: Colors.white,
              ),
              child: const Text('Thử lại'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadStats,
      color: const Color(0xFF4CAF50),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Overall Stats
            _buildOverallStatsCard(),
            
            const SizedBox(height: 16),
            
            // Activity Stats (derived from sessions)
            _buildActivityStatsCard(),
            
            const SizedBox(height: 16),
            
            // Recent Results
            _buildRecentResultsCard(),
            
            const SizedBox(height: 16),
            
            // Part Performance
            _buildPartPerformanceCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildOverallStatsCard() {
    if (userStats == null) {
      return _buildEmptyCard('Tổng quan', 'Chưa có dữ liệu thống kê');
    }
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tổng quan',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Số bài đã làm',
                    '${userStats!['totalTestsTaken']}',
                    Icons.quiz,
                    Colors.blue,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Điểm cao nhất',
                    '${userStats!['bestScore']}',
                    Icons.trending_up,
                    Colors.green,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Điểm trung bình',
                    '${userStats!['averageScore']}',
                    Icons.analytics,
                    Colors.purple,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Streak hiện tại',
                    '${userStats!['currentStreak']} ngày',
                    Icons.local_fire_department,
                    Colors.orange,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityStatsCard() {
    if (recentSessions.isEmpty) {
      return _buildEmptyCard('Hoạt động', 'Chưa có hoạt động nào');
    }
    
    // Calculate activity stats from sessions
    int listeningTests = 0;
    int readingTests = 0;
    int fullTests = 0;
    int totalTimeHours = (userStats?['totalTimeSpent'] as int? ?? 0) ~/ 3600;

    for (var session in recentSessions) {
      switch (session['session_type']) {
        case 'practice_listening':
        case 'dictation':
          listeningTests++;
          break;
        case 'practice_reading':
          readingTests++;
          break;
        case 'full_test':
          fullTests++;
          break;
      }
    }
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hoạt động luyện tập',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            _buildActivityStatRow(
              'Luyện Listening',
              '$listeningTests bài',
              '${listeningTests > 0 ? (listeningTests * 100 / recentSessions.length).round() : 0}%',
              Colors.blue,
            ),
            
            _buildActivityStatRow(
              'Luyện Reading',
              '$readingTests bài',
              '${readingTests > 0 ? (readingTests * 100 / recentSessions.length).round() : 0}%',
              Colors.orange,
            ),
            
            _buildActivityStatRow(
              'Thi thử đầy đủ',
              '$fullTests bài',
              '${totalTimeHours}h luyện tập',
              Colors.purple,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentResultsCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Kết quả gần đây',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (recentSessions.length > 3)
                  TextButton(
                    onPressed: () {
                      // Navigate to full results screen
                      Navigator.pushNamed(context, '/result');
                    },
                    child: Text(
                      'Xem tất cả',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: const Color(0xFF4CAF50),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            
            if (recentSessions.isEmpty)
              Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.assignment_outlined,
                      size: 48,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Chưa có kết quả nào',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              )
            else
              ...recentSessions.take(3).map((session) => _buildResultItem(session)),
          ],
        ),
      ),
    );
  }

  Widget _buildPartPerformanceCard() {
    if (partPerformance.isEmpty) {
      return _buildEmptyCard('Hiệu suất theo Part', 'Chưa có dữ liệu luyện tập');
    }
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hiệu suất theo Part',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            ...partPerformance.map((partData) {
              return _buildPartPerformanceItem(
                partData['part'] as int,
                (partData['accuracy'] as double?) ?? 0.0,
                partData['total_questions'] as int,
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyCard(String title, String message) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                message,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildActivityStatRow(String title, String count, String percentage, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.inter(fontSize: 14),
            ),
          ),
          Text(
            count,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              percentage,
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultItem(Map<String, dynamic> session) {
    final score = session['total_score'] as int? ?? 0;
    final sessionType = session['session_type'] as String? ?? 'unknown';
    final endTime = session['end_time'] as int?;
    final correctAnswers = session['correct_answers'] as int? ?? 0;
    final totalQuestions = session['total_questions'] as int? ?? 200;
    final accuracy = totalQuestions > 0 ? (correctAnswers * 100 / totalQuestions) : 0.0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          // Navigate to detailed result
          Navigator.pushNamed(context, '/result', arguments: session['id']);
        },
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _getResultColor(score).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '$score',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _getResultColor(score),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getSessionTypeName(sessionType),
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      _formatDate(endTime),
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${accuracy.toStringAsFixed(0)}%',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _getResultColor(score),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: Colors.grey[400],
                    size: 16,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPartPerformanceItem(int part, double accuracy, int totalQuestions) {
    final color = _getPartColor(part);
    final clampedAccuracy = accuracy.clamp(0.0, 100.0);
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$part',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Part $part',
                  style: GoogleFonts.inter(fontSize: 14),
                ),
                Text(
                  '$totalQuestions câu hỏi',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 100,
            height: 6,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(3),
            ),
            child: FractionallySizedBox(
              widthFactor: clampedAccuracy / 100,
              alignment: Alignment.centerLeft,
              child: Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${clampedAccuracy.toStringAsFixed(1)}%',
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Color _getResultColor(int score) {
    if (score >= 850) return Colors.green;
    if (score >= 700) return Colors.blue;
    if (score >= 500) return Colors.orange;
    return Colors.red;
  }

  Color _getPartColor(int part) {
    const colors = [
      Color(0xFFE57373), Color(0xFF81C784), Color(0xFF64B5F6), Color(0xFFBA68C8),
      Color(0xFFFFB74D), Color(0xFFA1C181), Color(0xFF9575CD),
    ];
    return colors[(part - 1) % colors.length];
  }

  String _formatDate(int? timestamp) {
    if (timestamp == null) return 'Không rõ';
    
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    final now = DateTime.now();
    final difference = now.difference(date).inDays;
    
    if (difference == 0) return 'Hôm nay';
    if (difference == 1) return 'Hôm qua';
    if (difference < 7) return '${difference} ngày trước';
    if (difference < 30) return '${(difference / 7).floor()} tuần trước';
    return '${(difference / 30).floor()} tháng trước';
  }
}