import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/colors.dart';
import '../../models/listening_passage.dart';
import 'question_review_screen.dart';

class TestResultScreen extends StatelessWidget {
  final List<ListeningPassage> passages;
  final Map<String, int> userAnswers;

  const TestResultScreen({
    super.key,
    required this.passages,
    required this.userAnswers,
  });

  @override
  Widget build(BuildContext context) {
    int totalCorrect = 0;
    int totalQuestions = 0;
    for (var passage in passages) {
      totalQuestions += passage.questions.length;
      for (var question in passage.questions) {
        final correctAnswerIndex = (question.correctAnswer.codeUnitAt(0)) - 65;
        if (userAnswers[question.id] == correctAnswerIndex) {
          totalCorrect++;
        }
      }
    }
    double percentage = totalQuestions > 0 ? (totalCorrect / totalQuestions) * 100 : 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Kết quả bài thi'),
        automaticallyImplyLeading: false,
        actions: [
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
              itemCount: passages.length,
              itemBuilder: (context, index) {
                final passage = passages[index];
                return _buildPassageResultTile(context, passage, userAnswers);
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