import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/reading_part_loader_service.dart';
import 'dart:async';
import 'package:go_router/go_router.dart';

class Part6Screen extends StatefulWidget {
  const Part6Screen({super.key});

  @override
  State<Part6Screen> createState() => _Part6ScreenState();
}

class _Part6ScreenState extends State<Part6Screen> {
  Map<String, dynamic>? partData;
  List<dynamic> passages = [];
  Map<int, int> userAnswers = {};
  Set<int> flaggedQuestions = {};
  bool isLoading = true;
  String? errorMessage;
  int currentPassageIndex = 0;
  PageController _pageController = PageController();
  bool isTestCompleted = false;
  int? timeLimitMinutes;
  DateTime? startTime;
  DateTime? endTime;
  int remainingSeconds = 0;
  Timer? countdownTimer;
  bool isTimeUp = false;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uri = GoRouterState.of(context).uri;
      final timeLimitStr = uri.queryParameters['timeLimit'];
      if (timeLimitStr != null && timeLimitStr != '0') {
        setState(() {
          timeLimitMinutes = int.parse(timeLimitStr);
          remainingSeconds = timeLimitMinutes! * 60;
          startTime = DateTime.now();
        });
        _startTimer();
      }
    });
  }

  void _startTimer() {
    countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || isTestCompleted) {
        timer.cancel();
        return;
      }
      
      setState(() {
        if (remainingSeconds > 0) {
          remainingSeconds--;
        } else {
          timer.cancel();
          isTimeUp = true;
          _completeTest();
        }
      });
    });
  }

  @override
  void dispose() {
    countdownTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadQuestions() async {
    try {
      final data = await ReadingPartLoader.loadPart6();
      setState(() {
        partData = data;
        passages = data['passages'] as List;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Không thể tải câu hỏi: $e';
        isLoading = false;
      });
    }
  }

  List<int> _getAllQuestionNumbers() {
    List<int> questionNumbers = [];
    for (var passage in passages) {
      final questions = passage['questions'] as List;
      for (var question in questions) {
        questionNumbers.add(question['question_number'] as int);
      }
    }
    return questionNumbers;
  }

  void _onAnswerSelected(int questionNumber, int answerIndex) {
    setState(() {
      userAnswers[questionNumber] = answerIndex;
    });
  }

  void _toggleFlag(int questionNumber) {
    setState(() {
      if (flaggedQuestions.contains(questionNumber)) {
        flaggedQuestions.remove(questionNumber);
      } else {
        flaggedQuestions.add(questionNumber);
      }
    });
  }

  void _showQuestionNavigator() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFF2196F3),
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.grid_view, color: Colors.white),
                  const SizedBox(width: 12),
                  Text(
                    'Danh sách câu hỏi',
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildLegendItem('Đã trả lời', const Color(0xFF2196F3)),
                  _buildLegendItem('Đánh dấu', Colors.amber),
                  _buildLegendItem('Chưa trả lời', Colors.grey[300]!),
                ],
              ),
            ),
            Expanded(
              child: GridView.builder(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1,
                ),
                itemCount: _getAllQuestionNumbers().length,
                itemBuilder: (context, index) {
                  final questionNumber = _getAllQuestionNumbers()[index];
                  final isAnswered = userAnswers.containsKey(questionNumber);
                  final isFlagged = flaggedQuestions.contains(questionNumber);
                  
                  Color backgroundColor;
                  Color textColor;
                  
                  if (isFlagged) {
                    backgroundColor = Colors.amber;
                    textColor = Colors.white;
                  } else if (isAnswered) {
                    backgroundColor = const Color(0xFF2196F3);
                    textColor = Colors.white;
                  } else {
                    backgroundColor = Colors.grey[300]!;
                    textColor = Colors.grey[700]!;
                  }

                  return InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      // Find passage containing this question
                      for (int i = 0; i < passages.length; i++) {
                        final questions = passages[i]['questions'] as List;
                        if (questions.any((q) => q['question_number'] == questionNumber)) {
                          setState(() {
                            currentPassageIndex = i;
                          });
                          _pageController.jumpToPage(i);
                          break;
                        }
                      }
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: backgroundColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          '$questionNumber',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: GoogleFonts.inter(fontSize: 12)),
      ],
    );
  }

  void _showSubmitDialog() {
    final totalQuestions = _getTotalQuestions();
    final unansweredCount = totalQuestions - userAnswers.length;
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.orange[700]),
              const SizedBox(width: 12),
              const Text('Xác nhận nộp bài'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Bạn đã hoàn thành:',
                style: GoogleFonts.inter(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Text('✓ Đã làm: ${userAnswers.length}/$totalQuestions câu',
                style: GoogleFonts.inter(color: Colors.green[700])),
              if (unansweredCount > 0)
                Text('✗ Chưa làm: $unansweredCount câu',
                  style: GoogleFonts.inter(color: Colors.red[700])),
              const SizedBox(height: 16),
              Text(
                unansweredCount > 0
                    ? 'Bạn có chắc muốn nộp bài ngay bây giờ?'
                    : 'Bạn đã hoàn thành tất cả câu hỏi!',
                style: GoogleFonts.inter(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Tiếp tục làm bài'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _completeTest();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2196F3),
                foregroundColor: Colors.white,
              ),
              child: const Text('Nộp bài'),
            ),
          ],
        );
      },
    );
  }

  void _nextPassage() {
    if (currentPassageIndex < passages.length - 1) {
      setState(() {
        currentPassageIndex++;
      });
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeTest();
    }
  }

  void _previousPassage() {
    if (currentPassageIndex > 0) {
      setState(() {
        currentPassageIndex--;
      });
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _completeTest() {
    countdownTimer?.cancel();
    
    setState(() {
      isTestCompleted = true;
      endTime = DateTime.now();
    });
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    if (minutes > 0) {
      return '${minutes} phút ${seconds} giây';
    } else {
      return '${seconds} giây';
    }
  }

  Duration? _getTimeTaken() {
    if (startTime != null && endTime != null) {
      return endTime!.difference(startTime!);
    }
    return null;
  }

  int _getTimeRemaining() {
    if (timeLimitMinutes != null && timeLimitMinutes! > 0 && startTime != null && endTime != null) {
      final totalSeconds = timeLimitMinutes! * 60;
      final timeTaken = endTime!.difference(startTime!).inSeconds;
      return totalSeconds - timeTaken;
    }
    return 0;
  }

  int _calculateScore() {
    int correct = 0;
    for (var passage in passages) {
      final questions = passage['questions'] as List;
      for (var question in questions) {
        final questionNumber = question['question_number'] as int;
        final correctAnswer = question['correct_answer'] as int;
        final userAnswer = userAnswers[questionNumber];
        if (userAnswer == correctAnswer) {
          correct++;
        }
      }
    }
    return correct;
  }

  int _getTotalQuestions() {
    int total = 0;
    for (var passage in passages) {
      total += (passage['questions'] as List).length;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(partData?['part_info']?['name'] ?? 'Part 6'),
        backgroundColor: const Color(0xFF2196F3),
        foregroundColor: Colors.white,
        leading: isTestCompleted
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.go('/reading-practice'),
                tooltip: 'Quay lại',
              )
            : null,
        actions: [
          if (!isTestCompleted && passages.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.grid_view),
              onPressed: _showQuestionNavigator,
              tooltip: 'Danh sách câu hỏi',
            ),
          if (!isTestCompleted && passages.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.check_circle_outline),
              onPressed: _showSubmitDialog,
              tooltip: 'Nộp bài',
            ),
          if (!isTestCompleted && timeLimitMinutes != null && timeLimitMinutes! > 0)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: remainingSeconds < 60 ? Colors.red : Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.timer, size: 18, color: Colors.white),
                      const SizedBox(width: 6),
                      Text(_formatTime(remainingSeconds),
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                    ],
                  ),
                ),
              ),
            ),
          if (passages.isNotEmpty && !isTestCompleted && (timeLimitMinutes == null || timeLimitMinutes == 0))
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  'Passage ${currentPassageIndex + 1}/${passages.length}',
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                ),
              ),
            ),
        ],
      ),
      body: _buildBody(),
      persistentFooterButtons: _buildPersistentFooterButtons(),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Color(0xFF2196F3)),
            SizedBox(height: 16),
            Text('Đang tải câu hỏi...'),
          ],
        ),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _loadQuestions,
                child: const Text('Thử lại'),
              ),
            ],
          ),
        ),
      );
    }

    if (passages.isEmpty) {
      return const Center(child: Text('Không có câu hỏi nào'));
    }

    if (isTestCompleted) {
      return _buildResultScreen();
    }

    return PageView.builder(
      controller: _pageController,
      onPageChanged: (index) {
        setState(() {
          currentPassageIndex = index;
        });
      },
      itemCount: passages.length,
      itemBuilder: (context, index) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: _buildPassageCard(passages[index]),
        );
      },
    );
  }

  Widget _buildPassageCard(Map<String, dynamic> passage) {
    final passageText = passage['passage_text'] as String;
    final questions = passage['questions'] as List;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Text(
                passageText,
                style: GoogleFonts.inter(
                  fontSize: 15,
                  height: 1.6,
                  color: Colors.grey[800],
                ),
              ),
            ),
            const SizedBox(height: 24),
            ...questions.map((question) => _buildQuestionWidget(question)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionWidget(Map<String, dynamic> question) {
    final questionNumber = question['question_number'] as int;
    final choices = (question['choices'] as List).cast<String>();
    final userAnswer = userAnswers[questionNumber];
    final isFlagged = flaggedQuestions.contains(questionNumber);

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF2196F3),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Question $questionNumber',
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () => _toggleFlag(questionNumber),
                icon: Icon(
                  isFlagged ? Icons.flag : Icons.flag_outlined,
                  color: isFlagged ? Colors.amber : Colors.grey,
                ),
                tooltip: isFlagged ? 'Bỏ đánh dấu' : 'Đánh dấu',
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...choices.asMap().entries.map((entry) {
            final index = entry.key;
            final choice = entry.value;
            final isSelected = userAnswer == index;

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                onTap: () => _onAnswerSelected(questionNumber, index),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF2196F3).withOpacity(0.1)
                        : null,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF2196F3)
                          : Colors.grey[300]!,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected ? const Color(0xFF2196F3) : Colors.transparent,
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF2196F3)
                                : Colors.grey[400]!,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            String.fromCharCode(65 + index),
                            style: GoogleFonts.inter(
                              color: isSelected ? Colors.white : Colors.grey[600],
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          choice,
                          style: GoogleFonts.inter(
                            color: isSelected
                                ? const Color(0xFF2196F3)
                                : Colors.grey[800],
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildResultScreen() {
    final score = _calculateScore();
    final totalQuestions = _getTotalQuestions();
    final percentage = (score / totalQuestions * 100).round();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Card(
            elevation: 4,
            color: const Color(0xFF2196F3),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Icon(Icons.emoji_events, size: 64, color: Colors.white),
                  const SizedBox(height: 16),
                  Text(
                    '$score/$totalQuestions',
                    style: GoogleFonts.inter(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    '$percentage%',
                    style: GoogleFonts.inter(fontSize: 24, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          if (timeLimitMinutes != null && timeLimitMinutes! > 0) ...[
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Thông tin thời gian',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTimeInfoCard(
                            'Thời gian làm bài',
                            _getTimeTaken() != null ? _formatDuration(_getTimeTaken()!) : 'N/A',
                            Icons.timer,
                            Colors.blue,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildTimeInfoCard(
                            'Thời gian còn lại',
                            _getTimeRemaining() > 0 ? _formatTime(_getTimeRemaining()) : 'Hết thời gian',
                            Icons.schedule,
                            _getTimeRemaining() > 0 ? Colors.green : Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
          Text(
            'Xem lại đáp án',
            style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ...passages.map((passage) => _buildReviewPassage(passage)).toList(),
        ],
      ),
    );
  }

  Widget _buildTimeInfoCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildReviewPassage(Map<String, dynamic> passage) {
    final passageText = passage['passage_text'] as String;
    final questions = passage['questions'] as List;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(passageText, style: GoogleFonts.inter(fontSize: 13)),
            ),
            const SizedBox(height: 16),
            ...questions.map((q) => _buildReviewQuestion(q)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewQuestion(Map<String, dynamic> question) {
    final questionNumber = question['question_number'] as int;
    final choices = (question['choices'] as List).cast<String>();
    final correctAnswer = question['correct_answer'] as int;
    final userAnswer = userAnswers[questionNumber];
    final isCorrect = userAnswer == correctAnswer;
    final explanation = question['explanation'] as String?;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isCorrect ? Icons.check_circle : Icons.cancel,
                color: isCorrect ? Colors.green : Colors.red,
              ),
              const SizedBox(width: 8),
              Text(
                'Question $questionNumber',
                style: GoogleFonts.inter(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...choices.asMap().entries.map((entry) {
            final index = entry.key;
            final choice = entry.value;
            final isUserAnswer = userAnswer == index;
            final isCorrectAnswer = index == correctAnswer;

            Color? backgroundColor;
            if (isCorrectAnswer) {
              backgroundColor = Colors.green[50];
            } else if (isUserAnswer && !isCorrect) {
              backgroundColor = Colors.red[50];
            }

            return Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: isCorrectAnswer
                      ? Colors.green
                      : (isUserAnswer ? Colors.red : Colors.grey[300]!),
                ),
              ),
              child: Row(
                children: [
                  Text('${String.fromCharCode(65 + index)}) ', 
                    style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                  Expanded(child: Text(choice, style: GoogleFonts.inter(fontSize: 13))),
                  if (isCorrectAnswer)
                    const Icon(Icons.check, color: Colors.green, size: 18),
                  if (isUserAnswer && !isCorrect)
                    const Icon(Icons.close, color: Colors.red, size: 18),
                ],
              ),
            );
          }).toList(),
          if (explanation != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.lightbulb, color: Colors.blue[700], size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      explanation,
                      style: TextStyle(color: Colors.blue[700], fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _buildPersistentFooterButtons() {
    if (passages.isEmpty || isTestCompleted) return [];

    return [
      Expanded(
        child: ElevatedButton(
          onPressed: currentPassageIndex > 0 ? _previousPassage : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.grey[300],
            foregroundColor: Colors.grey[700],
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
          child: const Text('Trước'),
        ),
      ),
      const SizedBox(width: 16),
      Expanded(
        child: ElevatedButton(
          onPressed: currentPassageIndex < passages.length - 1
              ? _nextPassage
              : _completeTest,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2196F3),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
          child: Text(
            currentPassageIndex < passages.length - 1 ? 'Tiếp' : 'Hoàn thành',
          ),
        ),
      ),
    ];
  }
}