// lib/screens/reading/reading_result_screen.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../models/reading_passage.dart'; // Dòng import này bây giờ sẽ hoạt động

class ReadingResultScreen extends StatelessWidget {
  final List<ReadingPassage> passages;
  final Map<String, int> userAnswers;

  const ReadingResultScreen({
    super.key,
    required this.passages,
    required this.userAnswers,
  });

  @override
  Widget build(BuildContext context) {
    // Dòng code này bây giờ sẽ không còn báo lỗi an toàn null
    final allQuestions = passages.expand((p) => p.questions).toList();
    int correctCount = 0;
    
    for (var question in allQuestions) {
      if (userAnswers.containsKey(question.id) &&
          userAnswers[question.id] == question.correctAnswerIndex) {
        correctCount++;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kết quả bài làm'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'), // Quay về trang chủ
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Text('Tổng số câu: ${allQuestions.length}', style: const TextStyle(fontSize: 16)),
                    Text('Đúng: $correctCount', style: const TextStyle(fontSize: 16, color: Colors.green, fontWeight: FontWeight.bold)),
                    Text('Sai: ${allQuestions.length - correctCount}', style: const TextStyle(fontSize: 16, color: Colors.red, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ),
          
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text('Xem lại đáp án', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          
          Expanded(
            child: ListView.builder(
              itemCount: allQuestions.length,
              itemBuilder: (context, index) {
                final question = allQuestions[index];
                final userAnswerIndex = userAnswers[question.id];
                final isCorrect = userAnswerIndex == question.correctAnswerIndex;
                
                String userAnswerText;
                // ✨ SỬA: Xử lý trường hợp người dùng không trả lời
                if (userAnswerIndex == null) {
                  userAnswerText = 'Bạn chọn: (Không trả lời)';
                } else {
                  userAnswerText = 'Bạn chọn: ${question.options[userAnswerIndex]}';
                }

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  color: (userAnswerIndex == null) 
                      ? Colors.grey.shade200 
                      : (isCorrect ? Colors.green.shade50 : Colors.red.shade50),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Câu ${index + 1}: ${question.questionText}', style: const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text('Đáp án đúng: ${question.options[question.correctAnswerIndex]}'),
                        Text(
                          userAnswerText,
                          style: TextStyle(
                            color: (userAnswerIndex == null) 
                              ? Colors.grey.shade700 
                              : (isCorrect ? Colors.green : Colors.red)
                          ),
                        ),
                        if(question.explanation != null && question.explanation!.isNotEmpty) ...[
                          const Divider(height: 20),
                          const Text('Giải thích:', style: TextStyle(fontWeight: FontWeight.bold)),
                          Text(question.explanation!),
                        ]
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}