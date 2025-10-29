import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../config/colors.dart';
import '../../services/history_service.dart';
import '../../models/listening_passage.dart';
import '../../models/reading_passage.dart';
import '../listening/test_result_screen.dart';
import '../reading/reading_result_screen.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Lịch Sử Luyện Tập',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.primary,
        automaticallyImplyLeading: false,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            tooltip: 'Thêm tùy chọn',
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            onSelected: (value) async {
              if (value == 'clear') {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    title: Row(
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          color: Colors.orange[700],
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        const Expanded(child: Text('Xác Nhận Xóa')),
                      ],
                    ),
                    content: const Text(
                      'Bạn có chắc muốn xóa toàn bộ lịch sử luyện tập?\n\n'
                      'Hành động này không thể hoàn tác!',
                      style: TextStyle(fontSize: 15, height: 1.5),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: Text(
                          'Hủy',
                          style: TextStyle(
                            color: Colors.grey[700],
                            fontSize: 15,
                          ),
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                        ),
                        child: const Text('Xóa Tất Cả'),
                      ),
                    ],
                  ),
                );

                if (confirm == true && context.mounted) {
                  // Hiển thị loading
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (context) => const Center(
                      child: CircularProgressIndicator(),
                    ),
                  );

                  await HistoryService.clearAllHistory();

                  if (context.mounted) {
                    Navigator.pop(context); // Đóng loading
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Row(
                          children: [
                            Icon(Icons.check_circle, color: Colors.white),
                            SizedBox(width: 12),
                            Text('Đã xóa toàn bộ lịch sử'),
                          ],
                        ),
                        backgroundColor: Colors.green,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  }
                }
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'clear',
                child: Row(
                  children: [
                    Icon(Icons.delete_forever, color: Colors.red, size: 22),
                    SizedBox(width: 12),
                    Text('Xóa Tất Cả Lịch Sử'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: userId == null
          ? _buildLoginRequired()
          : StreamBuilder<List<Map<String, dynamic>>>(
              stream: HistoryService.streamPracticeHistory(),
              builder: (context, snapshot) {
                // ✅ THÊM DEBUG LOG
                print('📊 History Stream State: ${snapshot.connectionState}');
                print('📊 Has Error: ${snapshot.hasError}');
                print('📊 Data Count: ${snapshot.data?.length ?? 0}');

                // Loading
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                // Error
                if (snapshot.hasError) {
                  print('❌ History Error: ${snapshot.error}');
                  return _buildErrorState(snapshot.error.toString());
                }

                final history = snapshot.data ?? [];

                // Empty
                if (history.isEmpty) {
                  return _buildEmptyState(context);
                }

                // List
                return RefreshIndicator(
                  onRefresh: () async {
                    // Stream tự động refresh
                    await Future.delayed(const Duration(milliseconds: 500));
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: history.length,
                    itemBuilder: (context, index) {
                      return _buildHistoryCard(context, history[index]);
                    },
                  ),
                );
              },
            ),
    );
  }

  // Widget: Login Required
  Widget _buildLoginRequired() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.lock_outline, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 20),
          Text(
            'Vui lòng đăng nhập',
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Đăng nhập để xem lịch sử luyện tập',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  // Widget: Error State
  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 80, color: Colors.red[300]),
            const SizedBox(height: 20),
            Text(
              'Có lỗi xảy ra',
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // Widget: Empty State
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.history, size: 80, color: Colors.grey[400]),
            ),
            const SizedBox(height: 32),

            // Title
            Text(
              'Chưa có lịch sử luyện tập',
              style: GoogleFonts.inter(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 12),

            // Description
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Hoàn thành các bài luyện tập để xem lịch sử và theo dõi tiến độ của bạn',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey[600],
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 32),

            // Button
            ElevatedButton.icon(
              onPressed: () {
                // Quay về trang chủ
                DefaultTabController.of(context).animateTo(0);
              },
              icon: const Icon(Icons.play_arrow, size: 22),
              label: const Text(
                'Bắt Đầu Luyện Tập',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget: History Card
  Widget _buildHistoryCard(BuildContext context, Map<String, dynamic> item) {
    final title = item['title'] ?? 'Practice';
    final score = item['score'] ?? 0;
    final total = item['total'] ?? 0;
    final accuracy = item['accuracy'] ?? 0;
    final partName = item['partName'] as String?;
    final timestamp = item['timestamp'] as DateTime?;
    final historyId = item['id'] as String;

    // ✅ KIỂM TRA TIMESTAMP
    if (timestamp == null) {
      print('⚠️ Missing timestamp for history ID: $historyId');
      return const SizedBox.shrink();
    }

    return Dismissible(
      key: Key(historyId),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.delete, color: Colors.white, size: 32),
            SizedBox(height: 4),
            Text('Xóa', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
          ],
        ),
      ),
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text('Xác nhận xóa'),
            content: Text('Bạn có chắc muốn xóa bản ghi này?\n\n"$title"', style: const TextStyle(fontSize: 15)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text('Hủy', style: TextStyle(color: Colors.grey[700])),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('Xóa'),
              ),
            ],
          ),
        );
      },
      onDismissed: (direction) async {
        await HistoryService.deleteHistory(historyId);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.white),
                  SizedBox(width: 12),
                  Text('Đã xóa bản ghi'),
                ],
              ),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.1),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _navigateToResult(context, item),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Icon
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColors.primary.withOpacity(0.8), AppColors.primary],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.quiz, color: Colors.white, size: 28),
                    ),
                    const SizedBox(width: 16),

                    // Content
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: Colors.black87,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (partName != null) ...[
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: Colors.blue[50],
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.blue[200]!, width: 1),
                              ),
                              child: Text(
                                partName,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.blue[700],
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Score badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: _getScoreColor(accuracy).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _getScoreColor(accuracy).withOpacity(0.3),
                          width: 2,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            '$accuracy%',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _getScoreColor(accuracy),
                            ),
                          ),
                          Text(
                            '$score/$total',
                            style: TextStyle(
                              fontSize: 11,
                              color: _getScoreColor(accuracy).withOpacity(0.8),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Footer
                Row(
                  children: [
                    Icon(Icons.access_time, size: 16, color: Colors.grey[500]),
                    const SizedBox(width: 6),
                    Text(
                      _formatDate(timestamp),
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    _getScoreBadge(accuracy),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Show detail dialog
  void _showHistoryDetail(BuildContext context, Map<String, dynamic> item) {
    final title = item['title'] ?? 'Practice';
    final score = item['score'] ?? 0;
    final total = item['total'] ?? 0;
    final accuracy = item['accuracy'] ?? 0;
    final timestamp = item['timestamp'] as DateTime?;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.info_outline, color: AppColors.primary),
            const SizedBox(width: 12),
            const Expanded(child: Text('Chi Tiết')),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildDetailRow('Điểm số', '$score/$total'),
            _buildDetailRow('Độ chính xác', '$accuracy%'),
            if (timestamp != null) _buildDetailRow('Thời gian', _formatDate(timestamp)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 14, color: Colors.grey[700])),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _getScoreBadge(int accuracy) {
    String text;
    Color color;

    if (accuracy >= 90) {
      text = '🏆 Xuất sắc';
      color = Colors.amber;
    } else if (accuracy >= 80) {
      text = '⭐ Tốt lắm';
      color = Colors.green;
    } else if (accuracy >= 70) {
      text = '👍 Khá tốt';
      color = Colors.blue;
    } else if (accuracy >= 50) {
      text = '💪 Cố gắng';
      color = Colors.orange;
    } else {
      text = '📚 Cần ôn';
      color = Colors.red;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }

  Color _getScoreColor(int accuracy) {
    if (accuracy >= 80) return Colors.green;
    if (accuracy >= 60) return Colors.orange;
    return Colors.red;
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inSeconds < 60) {
      return 'Vừa xong';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} phút trước';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} giờ trước';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} ngày trước';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks tuần trước';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  void _navigateToResult(BuildContext context, Map<String, dynamic> item) {
    final detailData = item['detailData'] as Map<String, dynamic>?;

    if (detailData == null) {
      _showHistoryDetail(context, item);
      return;
    }

    final type = detailData['type'] as String?;

    if (type == 'listening') {
      try {
        final passagesData = detailData['passages'] as List<dynamic>;
        final userAnswersData = Map<String, int>.from(detailData['userAnswers'] as Map);

        final passages = passagesData.map((pData) {
          final pMap = pData as Map<String, dynamic>;
          final questionsData = pMap['questions'] as List<dynamic>;
          
          final questions = questionsData.map((qData) {
            final qMap = qData as Map<String, dynamic>;
            return ListeningItem(
              id: qMap['id'] as String,
              questionText: qMap['questionText'] as String,
              options: List<String>.from(qMap['options'] as List),
              correctAnswer: qMap['correctAnswer'] as String,
            );
          }).toList();

          return ListeningPassage(
            id: pMap['id'] as String,
            part: pMap['part'] as int,
            testId: 'history_${item['id']}',
            audioUrl: pMap['audioUrl'] as String,
            questions: questions,
          );
        }).toList();

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TestResultScreen(
              passages: passages,
              userAnswers: userAnswersData,
              isFromHistory: true, // ✅ THÊM FLAG
            ),
          ),
        );
      } catch (e) {
        print('❌ Error navigating to listening result: $e');
        _showHistoryDetail(context, item);
      }
    } else if (type == 'reading') {
      try {
        final passagesData = detailData['passages'] as List<dynamic>;
        final userAnswersData = Map<String, int>.from(detailData['userAnswers'] as Map);

        final passages = passagesData.map((pData) {
          final pMap = pData as Map<String, dynamic>;
          final questionsData = pMap['questions'] as List<dynamic>;
          
          final questions = questionsData.map((qData) {
            final qMap = qData as Map<String, dynamic>;
            return ReadingQuestion(
              id: qMap['id'] as String,
              questionText: qMap['questionText'] as String,
              options: List<String>.from(qMap['options'] as List),
              correctAnswerIndex: qMap['correctAnswerIndex'] as int,
              explanation: qMap['explanation'] as String?,
            );
          }).toList();

          return ReadingPassage(
            id: pMap['id'] as String,
            part: 0,
            testId: 'history_${item['id']}',
            passageText: pMap['passage'] as String?,
            questions: questions,
          );
        }).toList();

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ReadingResultScreen(
              passages: passages,
              userAnswers: userAnswersData,
              isFromHistory: true, // ✅ THÊM FLAG
            ),
          ),
        );
      } catch (e) {
        print('❌ Error navigating to reading result: $e');
        _showHistoryDetail(context, item);
      }
    } else {
      _showHistoryDetail(context, item);
    }
  }
}

// Cần thêm class này để navigate được
class _MainScreenState extends State<StatefulWidget> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Container();
  }
}