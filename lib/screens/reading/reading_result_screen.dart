// lib/screens/reading/reading_result_screen.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/reading_passage.dart';
import '../../services/history_service.dart';

class ReadingResultScreen extends StatefulWidget {
  final List<ReadingPassage> passages;
  final Map<String, int> userAnswers;
  final bool isFromHistory;
  final int? part;
  
  const ReadingResultScreen({
    super.key,
    required this.passages,
    required this.userAnswers,
    this.isFromHistory = false,
    this.part,
  });

  @override
  State<ReadingResultScreen> createState() => _ReadingResultScreenState();
}

class _ReadingResultScreenState extends State<ReadingResultScreen> {
  bool _historySaved = false;

  @override
  void initState() {
    super.initState();
    print('🟢 ========== ReadingResultScreen initState ==========');
    print('🟢 isFromHistory: ${widget.isFromHistory}');
    print('🟢 Passages count: ${widget.passages.length}');
    print('🟢 UserAnswers count: ${widget.userAnswers.length}');
    print('🟢 Part: ${widget.part}');
    
    if (!widget.isFromHistory) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_historySaved) {
          print('🟡 Preparing to save history...');
          _saveHistory();
          _historySaved = true;
        } else {
          print('⚠️ History already saved, skipping');
        }
      });
    } else {
      print('ℹ️ Viewing from history, no need to save');
    }
  }

  Future<void> _saveHistory() async {
    print('🟠 _saveHistory() called');
    
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        print('❌ No user logged in');
        return;
      }

      final allQuestions = widget.passages.expand((p) => p.questions).toList();
      final correctAnswers = allQuestions.where((q) {
        final userAnswer = widget.userAnswers[q.id];
        return userAnswer == q.correctAnswerIndex;
      }).length;
      final totalQuestions = allQuestions.length;

      print('🟠 Score: $correctAnswers/$totalQuestions');

      // ✅ TẠO TITLE VÀ PART NAME DỰA TRÊN widget.part
      String title;
      String partName;
      
      if (widget.part != null) {
        switch (widget.part) {
          case 5:
            title = 'Luyện tập Part 5 - Reading';
            partName = 'Part 5 - Sentence Completion';
            break;
          case 6:
            title = 'Luyện tập Part 6 - Reading';
            partName = 'Part 6 - Text Completion';
            break;
          case 7:
            title = 'Luyện tập Part 7 - Reading';
            partName = 'Part 7 - Reading Comprehension';
            break;
          default:
            title = 'Luyện tập Part ${widget.part} - Reading';
            partName = 'Part ${widget.part} - Reading';
        }
      } else {
        title = 'Luyện tập Reading';
        partName = 'Reading Comprehension';
      }

      print('📝 Title: $title');
      print('📝 Part Name: $partName');

      // ✅ GỌI HÀM ĐÚNG VỚI SIGNATURE
      await HistoryService.savePracticeHistory(
        title: title,
        score: correctAnswers,
        total: totalQuestions,
        partName: partName,
        detailData: {
          'type': 'reading',
          'part': widget.part,
          'passages': widget.passages.map((p) => _passageToJson(p)).toList(),
          'userAnswers': widget.userAnswers,
        },
      );

      print('✅ Reading history saved successfully!');
    } catch (e, stackTrace) {
      print('❌ Error saving history: $e');
      print('❌ StackTrace: $stackTrace');
    }
  }

  /// ✅ HELPER: Convert ReadingPassage sang JSON
  Map<String, dynamic> _passageToJson(ReadingPassage passage) {
    return {
      'id': passage.id,
      'passageText': passage.passageText,
      'questions': passage.questions.map((q) => {
        'id': q.id,
        'questionText': q.questionText,
        'options': q.options,
        'correctAnswerIndex': q.correctAnswerIndex,
        'explanation': q.explanation,
      }).toList(),
    };
  }

  /// ✅ HÀM XỬ LÝ NÚT BACK
  void _handleBack() {
    print('🔵 ========== ReadingResultScreen _handleBack ==========');
    print('🔵 isFromHistory: ${widget.isFromHistory}');
    
    if (widget.isFromHistory) {
      print('🔵 Popping back to History tab');
      Navigator.of(context).pop();
    } else {
      print('🔵 Going back to home');
      try {
        context.go('/');
        print('✅ context.go("/") executed');
      } catch (e) {
        print('❌ context.go failed: $e');
        print('🔵 Trying popUntil as fallback');
        try {
          Navigator.of(context, rootNavigator: true).popUntil((route) => route.isFirst);
          print('✅ popUntil executed');
        } catch (e2) {
          print('❌ popUntil also failed: $e2');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final allQuestions = widget.passages.expand((p) => p.questions).toList();
    int correctCount = 0;
    
    for (var question in allQuestions) {
      if (widget.userAnswers.containsKey(question.id) &&
          widget.userAnswers[question.id] == question.correctAnswerIndex) {
        correctCount++;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isFromHistory ? 'Xem Lại Kết Quả' : 'Kết quả bài làm'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _handleBack,
        ),
      ),
      body: Column(
        children: [
          // ✅ THỐNG KÊ KẾT QUẢ
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Text(
                      'Tổng số câu: ${allQuestions.length}',
                      style: const TextStyle(fontSize: 16),
                    ),
                    Text(
                      'Đúng: $correctCount',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Sai: ${allQuestions.length - correctCount}',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text(
              'Xem lại đáp án',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          
          // ✅ DANH SÁCH CÂU HỎI THEO PASSAGE
          Expanded(
            child: ListView.builder(
              itemCount: widget.passages.length,
              itemBuilder: (context, passageIndex) {
                final passage = widget.passages[passageIndex];
                
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ✅ HIỂN THỊ ĐOẠN VĂN (NẾU CÓ)
                    if (passage.passageText != null && passage.passageText!.isNotEmpty) ...[
                      Container(
                        margin: const EdgeInsets.all(16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.blue.shade200, width: 2),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.blue,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'Đoạn văn ${passageIndex + 1}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            const Divider(),
                            const SizedBox(height: 12),
                            Text(
                              passage.passageText!,
                              style: TextStyle(
                                fontSize: 15,
                                height: 1.6,
                                color: Colors.grey.shade800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    
                    // ✅ HIỂN THỊ CÁC CÂU HỎI CỦA PASSAGE NÀY
                    ...passage.questions.asMap().entries.map((entry) {
                      final questionIndex = entry.key;
                      final question = entry.value;
                      final globalIndex = widget.passages
                          .take(passageIndex)
                          .fold<int>(0, (sum, p) => sum + p.questions.length) + questionIndex;
                      
                      final userAnswerIndex = widget.userAnswers[question.id];
                      final isCorrect = userAnswerIndex == question.correctAnswerIndex;
                      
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
                              // ✅ TIÊU ĐỀ CÂU HỎI
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: (userAnswerIndex == null) 
                                          ? Colors.grey 
                                          : (isCorrect ? Colors.green : Colors.red),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      'Câu ${globalIndex + 1}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  if (userAnswerIndex == null)
                                    const Chip(
                                      label: Text('Bỏ qua', style: TextStyle(fontSize: 12)),
                                      backgroundColor: Colors.grey,
                                      labelStyle: TextStyle(color: Colors.white),
                                    )
                                  else if (isCorrect)
                                    const Chip(
                                      label: Text('Đúng', style: TextStyle(fontSize: 12)),
                                      backgroundColor: Colors.green,
                                      labelStyle: TextStyle(color: Colors.white),
                                    )
                                  else
                                    const Chip(
                                      label: Text('Sai', style: TextStyle(fontSize: 12)),
                                      backgroundColor: Colors.red,
                                      labelStyle: TextStyle(color: Colors.white),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              
                              // ✅ CÂU HỎI ĐẦY ĐỦ
                              Text(
                                question.questionText,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 16),
                              
                              // ✅ HIỂN THỊ TẤT CẢ CÁC ĐÁP ÁN
                              ...List.generate(question.options.length, (optionIndex) {
                                final isUserAnswer = userAnswerIndex == optionIndex;
                                final isCorrectAnswer = question.correctAnswerIndex == optionIndex;
                                
                                Color backgroundColor;
                                Color textColor;
                                IconData? icon;
                                
                                if (isCorrectAnswer) {
                                  backgroundColor = Colors.green.shade100;
                                  textColor = Colors.green.shade900;
                                  icon = Icons.check_circle;
                                } else if (isUserAnswer && !isCorrect) {
                                  backgroundColor = Colors.red.shade100;
                                  textColor = Colors.red.shade900;
                                  icon = Icons.cancel;
                                } else {
                                  backgroundColor = Colors.grey.shade50;
                                  textColor = Colors.black87;
                                  icon = null;
                                }
                                
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: backgroundColor,
                                    border: Border.all(
                                      color: isCorrectAnswer 
                                          ? Colors.green 
                                          : (isUserAnswer ? Colors.red : Colors.grey.shade300),
                                      width: isCorrectAnswer || isUserAnswer ? 2 : 1,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      if (icon != null)
                                        Icon(icon, color: textColor, size: 20),
                                      if (icon != null) const SizedBox(width: 8),
                                      
                                      Container(
                                        width: 28,
                                        height: 28,
                                        decoration: BoxDecoration(
                                          color: isCorrectAnswer || isUserAnswer 
                                              ? textColor.withOpacity(0.2) 
                                              : Colors.grey.shade300,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Center(
                                          child: Text(
                                            String.fromCharCode(65 + optionIndex),
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: textColor,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      
                                      Expanded(
                                        child: Text(
                                          question.options[optionIndex],
                                          style: TextStyle(
                                            fontSize: 15,
                                            color: textColor,
                                            fontWeight: isCorrectAnswer || isUserAnswer 
                                                ? FontWeight.w600 
                                                : FontWeight.normal,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                              
                              const SizedBox(height: 12),
                              
                              // ✅ THÔNG TIN TÓM TẮT
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.blue.shade200),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(Icons.info_outline, size: 18, color: Colors.blue),
                                        const SizedBox(width: 8),
                                        const Text(
                                          'Thông tin:',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.blue,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Đáp án đúng: (${String.fromCharCode(65 + question.correctAnswerIndex)}) ${question.options[question.correctAnswerIndex]}',
                                      style: const TextStyle(
                                        color: Colors.green,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      userAnswerIndex == null
                                          ? 'Bạn chọn: (Không trả lời)'
                                          : 'Bạn chọn: (${String.fromCharCode(65 + userAnswerIndex)}) ${question.options[userAnswerIndex]}',
                                      style: TextStyle(
                                        color: userAnswerIndex == null
                                            ? Colors.grey.shade700
                                            : (isCorrect ? Colors.green : Colors.red),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              
                              // ✅ GIẢI THÍCH (NẾU CÓ)
                              if (question.explanation != null && question.explanation!.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.amber.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.amber.shade200),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(Icons.lightbulb_outline, size: 18, color: Colors.amber),
                                          const SizedBox(width: 8),
                                          const Text(
                                            'Giải thích:',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.amber,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        question.explanation!,
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.brown.shade800,
                                          height: 1.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                    
                    // ✅ THÊM KHOẢNG CÁCH GIỮA CÁC PASSAGE
                    const SizedBox(height: 16),
                    const Divider(thickness: 2),
                    const SizedBox(height: 16),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}