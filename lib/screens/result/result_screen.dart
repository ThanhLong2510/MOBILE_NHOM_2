// screens/result/result_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';

class ResultScreen extends StatefulWidget {
  final String sessionId;
  final Map<String, dynamic>? testData;

  const ResultScreen({
    Key? key,
    required this.sessionId,
    this.testData,
  }) : super(key: key);

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  Map<String, dynamic>? sessionData;
  List<Map<String, dynamic>> userAnswers = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadResultData();
  }

  Future<void> _loadResultData() async {
    try {
      setState(() => isLoading = true);

      // Load session data from database
      final db = await DatabaseService.database;
      final sessionResult = await db.query(
        'test_sessions',
        where: 'id = ?',
        whereArgs: [widget.sessionId],
        limit: 1,
      );

      if (sessionResult.isNotEmpty) {
        sessionData = sessionResult.first;

        // Load user answers for detailed analysis
        userAnswers = await db.query(
          'user_answers',
          where: 'session_id = ?',
          whereArgs: [widget.sessionId],
          orderBy: 'created_at ASC',
        );
      } else {
        errorMessage = 'Không tìm thấy kết quả bài thi';
      }
    } catch (e) {
      errorMessage = 'Có lỗi xảy ra khi tải kết quả: $e';
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text('Kết quả'),
          backgroundColor: const Color(0xFF4CAF50),
          foregroundColor: Colors.white,
          automaticallyImplyLeading: false,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: Color(0xFF4CAF50)),
              SizedBox(height: 16),
              Text(
                'Đang tải kết quả...',
                style: GoogleFonts.inter(fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    if (errorMessage != null) {
      return Scaffold(
        appBar: AppBar(
          title: Text('Lỗi'),
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          automaticallyImplyLeading: false,
        ),
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: Colors.red),
                SizedBox(height: 16),
                Text(
                  errorMessage!,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    color: Colors.red,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => context.go('/'),
                  child: Text('Về trang chủ'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (sessionData == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text('Kết quả không tìm thấy'),
          backgroundColor: Colors.orange,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Text('Không tìm thấy dữ liệu kết quả'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Kết quả bài thi',
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: () => context.go('/'),
            icon: const Icon(Icons.home),
            tooltip: 'Về trang chủ',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildScoreCard(),
            const SizedBox(height: 16),
            _buildDetailsCard(),
            const SizedBox(height: 16),
            _buildPerformanceAnalysis(),
            const SizedBox(height: 24),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreCard() {
    final totalScore = sessionData!['total_score'] ?? 0;
    final correctAnswers = sessionData!['correct_answers'] ?? 0;
    final totalQuestions = sessionData!['total_questions'] ?? 200;
    final accuracyPercentage = totalQuestions > 0 
        ? (correctAnswers / totalQuestions * 100).toStringAsFixed(1)
        : '0.0';

    Color scoreColor = _getScoreColor(totalScore);
    String scoreLevel = _getScoreLevel(totalScore);

    return Card(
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
              scoreColor.withOpacity(0.1),
              scoreColor.withOpacity(0.05),
            ],
          ),
        ),
        child: Column(
          children: [
            Icon(
              Icons.emoji_events,
              size: 48,
              color: scoreColor,
            ),
            const SizedBox(height: 12),
            Text(
              'Điểm TOEIC của bạn',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$totalScore',
              style: GoogleFonts.inter(
                fontSize: 56,
                fontWeight: FontWeight.bold,
                color: scoreColor,
              ),
            ),
            Text(
              scoreLevel,
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: scoreColor,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$correctAnswers/$totalQuestions câu đúng ($accuracyPercentage%)',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsCard() {
    final startTime = DateTime.fromMillisecondsSinceEpoch(
      (sessionData!['start_time'] as int) * 1000
    );
    final endTime = sessionData!['end_time'] != null
        ? DateTime.fromMillisecondsSinceEpoch((sessionData!['end_time'] as int) * 1000)
        : DateTime.now();
    final timeSpent = endTime.difference(startTime);
    
    final listeningScore = sessionData!['listening_score'];
    final readingScore = sessionData!['reading_score'];

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.analytics, color: Colors.blue[600]),
                const SizedBox(width: 8),
                Text(
                  'Chi tiết kết quả',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildDetailRow(
              'Thời gian làm bài', 
              _formatDuration(timeSpent),
              Icons.access_time,
            ),
            _buildDetailRow(
              'Độ chính xác', 
              '${((sessionData!['correct_answers'] ?? 0) / (sessionData!['total_questions'] ?? 200) * 100).toStringAsFixed(1)}%',
              Icons.percent,
            ),
            if (listeningScore != null)
              _buildDetailRow(
                'Listening', 
                '$listeningScore',
                Icons.headphones,
              ),
            if (readingScore != null)
              _buildDetailRow(
                'Reading', 
                '$readingScore',
                Icons.menu_book,
              ),
            _buildDetailRow(
              'Loại bài thi', 
              _getTestTypeDisplay(sessionData!['session_type']),
              Icons.quiz,
            ),
            _buildDetailRow(
              'Thời gian hoàn thành', 
              _formatDateTime(endTime),
              Icons.schedule,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPerformanceAnalysis() {
    final totalScore = sessionData!['total_score'] ?? 0;
    final correctAnswers = sessionData!['correct_answers'] ?? 0;
    final totalQuestions = sessionData!['total_questions'] ?? 200;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.insights, color: Colors.green[600]),
                const SizedBox(width: 8),
                Text(
                  'Phân tích kết quả',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildPerformanceInsight(totalScore),
            const SizedBox(height: 12),
            _buildProgressBar(correctAnswers, totalQuestions),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    final user = AuthService.currentUser;
    
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => context.go('/'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4CAF50),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: Icon(Icons.home),
            label: Text(
              'Về trang chủ',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (user != null) ...[
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => context.push('/analytics'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF4CAF50),
                side: BorderSide(color: const Color(0xFF4CAF50)),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: Icon(Icons.bar_chart),
              label: Text(
                'Xem thống kê chi tiết',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: () => _shareResult(),
              icon: Icon(Icons.share),
              label: Text('Chia sẻ kết quả'),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.grey[700],
              ),
            ),
          ),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.grey[800],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceInsight(int score) {
    String insight = _getPerformanceInsight(score);
    Color insightColor = _getScoreColor(score);
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: insightColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: insightColor.withOpacity(0.3)),
      ),
      child: Text(
        insight,
        style: GoogleFonts.inter(
          fontSize: 14,
          color: insightColor,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildProgressBar(int correct, int total) {
    double percentage = correct / total;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Tiến độ hoàn thành',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            Text(
              '${(percentage * 100).toInt()}%',
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: percentage,
          backgroundColor: Colors.grey[200],
          valueColor: AlwaysStoppedAnimation<Color>(_getScoreColor(sessionData!['total_score'] ?? 0)),
          minHeight: 6,
        ),
      ],
    );
  }

  Color _getScoreColor(int score) {
    if (score >= 800) return Colors.green;
    if (score >= 600) return Colors.blue;
    if (score >= 400) return Colors.orange;
    return Colors.red;
  }

  String _getScoreLevel(int score) {
    if (score >= 800) return 'Xuất sắc';
    if (score >= 600) return 'Khá';
    if (score >= 400) return 'Trung bình';
    return 'Cần cải thiện';
  }

  String _getPerformanceInsight(int score) {
    if (score >= 800) {
      return 'Xuất sắc! Bạn đã đạt trình độ rất cao trong TOEIC. Tiếp tục duy trì và phát triển kỹ năng.';
    } else if (score >= 600) {
      return 'Khá tốt! Bạn có nền tảng vững chắc. Hãy tập trung luyện tập thêm để đạt mục tiêu cao hơn.';
    } else if (score >= 400) {
      return 'Trình độ trung bình. Bạn cần luyện tập nhiều hơn để cải thiện các kỹ năng cơ bản.';
    } else {
      return 'Cần cố gắng nhiều hơn. Hãy tập trung vào các kỹ năng cơ bản và luyện tập thường xuyên.';
    }
  }

  String _getTestTypeDisplay(String? sessionType) {
    switch (sessionType) {
      case 'full_test':
        return 'Thi thử đầy đủ';
      case 'practice_listening':
        return 'Luyện tập Nghe';
      case 'practice_reading':
        return 'Luyện tập Đọc';
      case 'dictation':
        return 'Nghe chép';
      default:
        return 'Bài thi';
    }
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;
    
    if (hours > 0) {
      return '${hours}h ${minutes}m ${seconds}s';
    } else if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    } else {
      return '${seconds}s';
    }
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  void _shareResult() {
    final score = sessionData!['total_score'] ?? 0;
    final accuracy = ((sessionData!['correct_answers'] ?? 0) / (sessionData!['total_questions'] ?? 200) * 100).toStringAsFixed(1);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Chia sẻ: Điểm TOEIC: $score ($accuracy% độ chính xác)'),
        backgroundColor: Colors.green[600],
        duration: Duration(seconds: 3),
      ),
    );
  }
}