import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/colors.dart';
import '../../models/listening_passage.dart';
import '../../services/history_service.dart';
import 'question_review_screen.dart';

class TestResultScreen extends StatefulWidget {
  final List<ListeningPassage> passages;
  final Map<String, int> userAnswers;
  final bool isFromHistory; // ✅ THÊM FLAG MỚI

  const TestResultScreen({
    super.key,
    required this.passages,
    required this.userAnswers,
    this.isFromHistory = false, // ✅ MẶC ĐỊNH FALSE
  });

  @override
  State<TestResultScreen> createState() => _TestResultScreenState();
}

class _TestResultScreenState extends State<TestResultScreen> {
  bool _historySaved = false;

  @override
  void initState() {
    super.initState();
    // ✅ CHỈ LƯU NẾU KHÔNG PHẢI TỪ HISTORY
    if (!widget.isFromHistory) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_historySaved) {
          _saveHistory();
          _historySaved = true;
        }
      });
    }
  }

  Future<void> _saveHistory() async {
    int totalCorrect = 0;
    int totalQuestions = 0;
    for (var passage in widget.passages) {
      totalQuestions += passage.questions.length;
      for (var question in passage.questions) {
        final correctAnswerIndex = (question.correctAnswer.codeUnitAt(0)) - 65;
        if (widget.userAnswers[question.id] == correctAnswerIndex) {
          totalCorrect++;
        }
      }
    }

    String partName = 'Listening';
    if (widget.passages.isNotEmpty) {
      final part = widget.passages.first.part;
      partName = 'Part $part - Listening';
    }

    final detailData = {
      'type': 'listening',
      'passages': widget.passages.map((p) => {
        'id': p.id,
        'part': p.part,
        'audioUrl': p.audioUrl,
        'questions': p.questions.map((q) => {
          'id': q.id,
          'questionText': q.questionText,
          'options': q.options,
          'correctAnswer': q.correctAnswer,
        }).toList(),
      }).toList(),
      'userAnswers': widget.userAnswers,
    };

    await HistoryService.savePracticeHistory(
      title: 'Luyện tập $partName',
      score: totalCorrect,
      total: totalQuestions,
      partName: partName,
      detailData: detailData,
    );

    print('✅ History saved: $totalCorrect/$totalQuestions');
  }

  @override
  Widget build(BuildContext context) {
    int totalCorrect = 0;
    int totalQuestions = 0;
    for (var passage in widget.passages) {
      totalQuestions += passage.questions.length;
      for (var question in passage.questions) {
        final correctAnswerIndex = (question.correctAnswer.codeUnitAt(0)) - 65;
        if (widget.userAnswers[question.id] == correctAnswerIndex) {
          totalCorrect++;
        }
      }
    }
    double percentage = totalQuestions > 0 ? (totalCorrect / totalQuestions) * 100 : 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.isFromHistory ? 'Xem Lại Kết Quả' : 'Kết quả bài thi'), // ✅ THAY ĐỔI TITLE
        automaticallyImplyLeading: widget.isFromHistory, // ✅ HIỆN NÚT BACK NẾU TỪ HISTORY
        actions: [
          if (!widget.isFromHistory) // ✅ CHỈ HIỆN NÚT X KHI LÀ KẾT QUẢ MỚI
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
              tooltip: 'Về trang chủ',
            ),
        ],
      ),
      body: Column(
        children: [
          _buildSummaryCard(totalCorrect, totalQuestions, percentage),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Xem lại chi tiết',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              itemCount: widget.passages.length,
              itemBuilder: (context, index) {
                final passage = widget.passages[index];
                return _buildPassageResultTile(context, passage, widget.userAnswers);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(int correctCount, int total, double percentage) {
    return Card(
      margin: const EdgeInsets.all(16.0),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Column(
              children: [
                Text('ĐÚNG', style: GoogleFonts.inter(color: Colors.green, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('$correctCount', style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.bold)),
              ],
            ),
            Column(
              children: [
                Text('SAI', style: GoogleFonts.inter(color: Colors.red, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('${total - correctCount}', style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.bold)),
              ],
            ),
            Column(
              children: [
                Text('TỔNG ĐIỂM', style: GoogleFonts.inter(color: AppColors.primary, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('${percentage.toStringAsFixed(0)}%', style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPassageResultTile(BuildContext context, ListeningPassage passage, Map<String, int> userAnswers) {
    int correctInPassage = 0;
    for (var question in passage.questions) {
      final correctAnswerIndex = (question.correctAnswer.codeUnitAt(0)) - 65;
      if (userAnswers[question.id] == correctAnswerIndex) {
        correctInPassage++;
      }
    }

    String title;
    if (passage.part <= 2) {
      final questionNumber = passage.questions.first.id.split('q').last;
      title = 'Câu $questionNumber';
    } else {
      final firstQ = passage.questions.first.id.split('q').last;
      final lastQ = passage.questions.last.id.split('q').last;
      title = 'Các câu $firstQ - $lastQ';
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: correctInPassage == passage.questions.length ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
          child: Text(
            '$correctInPassage/${passage.questions.length}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: correctInPassage == passage.questions.length ? Colors.green : Colors.red,
            ),
          ),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => QuestionReviewScreen(
                passage: passage,
                userAnswers: userAnswers,
              ),
            ),
          );
        },
      ),
    );
  }
}