import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../models/reading_passage.dart';
import '../../services/reading_repo.dart';
import 'reading_result_screen.dart';

class ReadingTestScreen extends StatefulWidget {
  final int part;
  final String testId;
  final int timeLimit;

  const ReadingTestScreen({
    Key? key,  // ✅ Đảm bảo có key parameter
    required this.part,
    required this.testId,
    required this.timeLimit,
  }) : super(key: key);  // ✅ Đảm bảo truyền key cho super
  
  @override
  State<ReadingTestScreen> createState() => _ReadingTestScreenState();
}

class _ReadingTestScreenState extends State<ReadingTestScreen> {
  late Future<List<ReadingPassage>> _futurePassages;
  final PageController _pageController = PageController();
  final Map<String, int> _userAnswers = {};
  int _currentPage = 0;
  List<bool> _flags = [];
  bool _isFlagsInitialized = false;
  bool _isSubmitted = false;
  
  // Timer variables
  Timer? _timer;
  late int _remainingSeconds;

  @override
  void initState() {
    super.initState();
    print('DEBUG: Loading test - Part: ${widget.part}, TestId: ${widget.testId}');
    _futurePassages = ReadingRepo.loadTestPassages(widget.part, widget.testId);
    
    // Initialize timer
    _remainingSeconds = widget.timeLimit * 60;
    if (widget.timeLimit > 0) {
      _startTimer();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        _timer?.cancel();
        _autoSubmit();
      }
    });
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  void _selectAnswer(String questionId, int answerIndex) {
    setState(() => _userAnswers[questionId] = answerIndex);
  }

  void _toggleFlag() {
    setState(() {
      if (_flags.length > _currentPage) {
        _flags[_currentPage] = !_flags[_currentPage];
      }
    });
  }

  void _showSubmitDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nộp bài'),
        content: const Text('Bạn có chắc muốn nộp bài không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _submitTest();
            },
            child: const Text('Nộp bài'),
          ),
        ],
      ),
    );
  }

  void _submitTest() {
    _timer?.cancel();
    setState(() => _isSubmitted = true);
  }

  void _autoSubmit() {
    if (!_isSubmitted) {
      _submitTest();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hết giờ! Bài thi đã được nộp tự động.')),
      );
    }
  }

  void _navigateToResults() async {
    final passages = await _futurePassages;
    if (!mounted) return;
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReadingResultScreen(
          passages: passages,
          userAnswers: _userAnswers,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            showDialog(
              context: context,
              builder: (dialogContext) => AlertDialog(
                title: const Text('Xác nhận'),
                content: const Text('Bạn có chắc muốn thoát? Kết quả sẽ không được lưu.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('Hủy'),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                      context.go('/');
                    },
                    child: const Text('Thoát', style: TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            );
          },
        ),
        title: Text('Làm bài Part ${widget.part}'),
        actions: [
          if (widget.timeLimit > 0)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: Text(
                  _formatDuration(_remainingSeconds),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          
          // ✅ XÓA PHẦN NÀY
          // if (_isSubmitted)
          //   TextButton(
          //     onPressed: _navigateToResults,
          //     child: const Text('Xem kết quả', style: TextStyle(color: Colors.white)),
          //   )
          // else
          
          // ✅ CHỈ GIỮ LẠI NÚT NỘP BÀI
          if (!_isSubmitted)
            IconButton(
              icon: const Icon(Icons.check_circle_outline),
              onPressed: _showSubmitDialog,
              tooltip: 'Nộp bài',
            ),
        ],
      ),
      body: FutureBuilder<List<ReadingPassage>>(
        future: _futurePassages,
        builder: (context, snapshot) {
          // ✨ THÊM LẠI PHẦN BUILD UI BỊ THIẾU ✨
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Lỗi tải đề thi'));
          }
          final passages = snapshot.data!;
          final allQuestions = passages.expand((p) => p.questions).toList();

          if (!_isFlagsInitialized) {
            _flags = List<bool>.filled(allQuestions.length, false);
            _isFlagsInitialized = true;
          }

          return Column(
            children: [
              _buildQuestionNavigator(allQuestions),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: allQuestions.length,
                  onPageChanged: (index) => setState(() => _currentPage = index),
                  itemBuilder: (context, index) => _buildQuestionCard(allQuestions[index], index, passages),
                ),
              ),
              _buildBottomNavigation(allQuestions.length),
            ],
          );
        },
      ),
    );
  }

  Widget _buildQuestionNavigator(List<ReadingQuestion> allQuestions) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      color: Colors.grey.shade100,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(allQuestions.length, (index) {
            final questionId = allQuestions[index].id;
            Color color;
            Color borderColor = _currentPage == index ? Colors.blue : Colors.grey.shade400;

            if (_flags.length > index && _flags[index]) {
              color = Colors.yellow; // ✅ Đánh dấu cờ
            } else if (_userAnswers.containsKey(questionId)) {
              color = Colors.green; // ✅ Đã trả lời
            } else {
              color = Colors.white; // ✅ Chưa trả lời
            }

            return GestureDetector(
              onTap: () => _pageController.animateToPage(index, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(color: borderColor, width: 2),
                ),
                child: Center(child: Text('${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold))),
              ),
            );
          }),
        ),
      ),
    );
  }
  
  Widget _buildQuestionCard(ReadingQuestion question, int index, List<ReadingPassage> passages) {
    final selectedAnswer = _userAnswers[question.id];
    final isCorrect = selectedAnswer == question.correctAnswerIndex;
    
    // ✅ Tìm passage chứa question này
    ReadingPassage? currentPassage;
    for (var passage in passages) {
      if (passage.questions.any((q) => q.id == question.id)) {
        currentPassage = passage;
        break;
      }
    }
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ✅ Hiển thị passage text cho Part 6, 7
              if (currentPassage != null && 
                  currentPassage.passageText != null && 
                  currentPassage.passageText!.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    currentPassage.passageText!,
                    style: const TextStyle(fontSize: 16, height: 1.5),
                  ),
                ),
                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 10),
              ],
              
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'Câu ${index + 1}: ${question.questionText}',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      _flags.length > index && _flags[index] ? Icons.flag : Icons.flag_outlined,
                      color: _flags.length > index && _flags[index] ? Colors.amber : Colors.grey,
                    ),
                    onPressed: _toggleFlag,
                    tooltip: 'Đánh dấu câu hỏi',
                  )
                ],
              ),
              const SizedBox(height: 20),
              ...List.generate(question.options.length, (i) {
                return RadioListTile<int>(
                  title: Text(question.options[i]),
                  value: i,
                  groupValue: selectedAnswer,
                  onChanged: _isSubmitted ? null : (value) {
                    if (value != null) _selectAnswer(question.id, value);
                  },
                );
              }),

              if (_isSubmitted) ...[
                const Divider(height: 30),
                if (selectedAnswer != null) ...[
                  Text(
                    isCorrect ? '✓ Trả lời đúng' : '✗ Trả lời sai',
                    style: TextStyle(
                      color: isCorrect ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                ] else ...[
                  const Text(
                    '⊘ Bạn chưa trả lời câu này',
                    style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
                  )
                ],
                const SizedBox(height: 8),
                Text('Đáp án đúng: ${question.options[question.correctAnswerIndex]}'),
                if (question.explanation != null && question.explanation!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text('Giải thích:', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(question.explanation!),
                ]
              ]
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavigation(int totalQuestions) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ElevatedButton(
            onPressed: _currentPage > 0
                ? () {
                    _pageController.previousPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  }
                : null,
            child: const Text('Câu trước'),
          ),
          ElevatedButton(
            onPressed: _currentPage < totalQuestions - 1
                ? () {
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  }
                : null,
            child: const Text('Câu tiếp'),
          ),
        ],
      ),
    );
  }
}

