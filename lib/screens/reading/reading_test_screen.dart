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
    Key? key,
    required this.part,
    required this.testId,
    required this.timeLimit,
  }) : super(key: key);
  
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
  
  Timer? _timer;
  late int _remainingSeconds;

  @override
  void initState() {
    super.initState();
    print('DEBUG: Loading test - Part: ${widget.part}, TestId: ${widget.testId}');
    _futurePassages = ReadingRepo.loadTestPassages(widget.part, widget.testId);
    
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

  // ✅ SỬA HÀM NÀY - THÊM NAVIGATION
  void _submitTest() async {
    print('🔵 ========== _submitTest() START ==========');
    
    if (_isSubmitted) {
      print('⚠️ Already submitted, returning');
      return;
    }
    
    print('🟢 Reading test submitted!');
    _timer?.cancel();
    print('✅ Timer cancelled');
    
    setState(() => _isSubmitted = true);
    print('✅ State updated: _isSubmitted = true');
    
    try {
      print('🔵 Awaiting _futurePassages...');
      final passages = await _futurePassages;
      print('✅ Passages loaded: ${passages.length} passages');
      print('📋 Passages IDs: ${passages.map((p) => p.id).toList()}');
      
      final userAnswers = Map<String, int>.from(_userAnswers);
      print('✅ UserAnswers: $userAnswers');
      print('📋 Total answers: ${userAnswers.length}');
      
      if (!mounted) {
        print('❌ Widget not mounted after loading passages!');
        return;
      }
      print('✅ Widget still mounted');
      
      await Future.delayed(const Duration(milliseconds: 100));
      print('✅ Delayed 100ms');
      
      if (!mounted) {
        print('❌ Widget not mounted after delay!');
        return;
      }
      print('✅ Widget still mounted after delay');

      print('🟢 ========== NAVIGATING TO RESULT SCREEN ==========');
      
      // ✅ DÙNG pushAndRemoveUntil THAY VÌ pushReplacement
      await Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) {
            print('🟢 Building ReadingResultScreen...');
            return ReadingResultScreen(
              passages: passages,
              userAnswers: userAnswers,
              isFromHistory: false,
              part: widget.part, // ✅ THÊM THAM SỐ NÀY
            );
          },
        ),
        (route) {
          print('🔵 Checking route: ${route.settings.name ?? "unnamed"}, isFirst: ${route.isFirst}');
          return route.isFirst; // ✅ GIỮ LẠI ROUTE ĐẦU TIÊN (HOME)
        },
      );
      
      print('✅ ========== NAVIGATION COMPLETED ==========');
    } catch (e, stackTrace) {
      print('❌ ========== ERROR IN _submitTest ==========');
      print('❌ Error: $e');
      print('❌ StackTrace: $stackTrace');
    }
  }

  void _autoSubmit() {
    if (!_isSubmitted) {
      _submitTest();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Hết giờ! Bài thi đã được nộp tự động.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // ✅ SỬA NÚT BACK
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () async {
            print('🔵 ========== BACK BUTTON PRESSED ==========');
            
            // ✅ KIỂM TRA TRẠNG THÁI
            print('🔵 Current state: _isSubmitted = $_isSubmitted');
            
            final shouldExit = await showDialog<bool>(
              context: context,
              barrierDismissible: false,
              builder: (dialogContext) => AlertDialog(
                title: const Text('Xác nhận'),
                content: const Text('Bạn có chắc muốn thoát? Kết quả sẽ không được lưu.'),
                actions: [
                  TextButton(
                    onPressed: () {
                      print('🟡 User chose CANCEL');
                      Navigator.of(dialogContext).pop(false);
                    },
                    child: const Text('Hủy'),
                  ),
                  TextButton(
                    onPressed: () {
                      print('🔴 User chose EXIT');
                      Navigator.of(dialogContext).pop(true);
                    },
                    child: const Text('Thoát', style: TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            );
            
            print('🟣 Dialog result: $shouldExit');
            
            if (shouldExit == true) {
              print('🟠 Cancelling timer and exiting...');
              _timer?.cancel();
              
              // ✅ ĐỢI DIALOG ĐÓNG HOÀN TOÀN
              await Future.delayed(const Duration(milliseconds: 300));
              
              if (!mounted) {
                print('⚠️ Widget not mounted after dialog close');
                return;
              }
              
              print('✅ Widget still mounted');
              
              try {
                print('🔵 Method 1: Using context.go("/")');
                context.go('/');
                print('✅ context.go("/") executed');
              } catch (e) {
                print('❌ context.go failed: $e');
                print('🔵 Method 2: Trying popUntil as fallback');
                try {
                  Navigator.of(context, rootNavigator: true).popUntil((route) => route.isFirst);
                  print('✅ popUntil executed');
                } catch (e2) {
                  print('❌ popUntil also failed: $e2');
                }
              }
            } else {
              print('🟢 User cancelled exit');
            }
            
            print('🔵 ========== BACK HANDLER END ==========');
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
              color = Colors.yellow;
            } else if (_userAnswers.containsKey(questionId)) {
              color = Colors.green;
            } else {
              color = Colors.white;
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
                  onChanged: (value) {
                    if (value != null) _selectAnswer(question.id, value);
                  },
                );
              }),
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

