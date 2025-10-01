import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';
import 'dart:convert';
import '../../services/database_service.dart';

class TestScreen extends StatefulWidget {
  final String testId;
  final String sessionType;

  const TestScreen({
    super.key,
    required this.testId,
    required this.sessionType,
  });

  @override
  State<TestScreen> createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> {
  PageController _pageController = PageController();
  List<Map<String, dynamic>> questions = [];
  Map<String, dynamic>? testInfo;
  Map<int, int> userAnswers = {}; // questionIndex -> selectedChoice
  bool isLoading = true;
  String? errorMessage;
  int currentQuestionIndex = 0;
  bool isTestCompleted = false;

  @override
  void initState() {
    super.initState();
    _loadTestData();
  }

  Future<void> _loadTestData() async {
    try {
      // Get test info
      testInfo = await DatabaseService.getTestById(widget.testId);
      
      if (testInfo == null) {
        setState(() {
          errorMessage = 'Không tìm thấy bài test với ID: ${widget.testId}';
          isLoading = false;
        });
        return;
      }

      // Get questions based on session type
      List<Map<String, dynamic>> allQuestions = [];
      
      if (widget.sessionType == 'practice_listening') {
        // Load listening questions (Parts 1-4)
        for (int part = 1; part <= 4; part++) {
          final partQuestions = await DatabaseService.getQuestionsByPart(
            testId: widget.testId,
            part: part,
          );
          allQuestions.addAll(partQuestions);
        }
      } else if (widget.sessionType == 'practice_reading') {
        // Load reading questions (Parts 5-7)
        for (int part = 5; part <= 7; part++) {
          final partQuestions = await DatabaseService.getQuestionsByPart(
            testId: widget.testId,
            part: part,
          );
          allQuestions.addAll(partQuestions);
        }
      } else {
        // Full test - load all questions
        for (int part = 1; part <= 7; part++) {
          final partQuestions = await DatabaseService.getQuestionsByPart(
            testId: widget.testId,
            part: part,
          );
          allQuestions.addAll(partQuestions);
        }
      }

      // Sort by question number
      allQuestions.sort((a, b) => 
        (a['question_number'] as int).compareTo(b['question_number'] as int));

      setState(() {
        questions = allQuestions;
        isLoading = false;
      });

    } catch (e) {
      setState(() {
        errorMessage = 'Lỗi khi tải dữ liệu: $e';
        isLoading = false;
      });
    }
  }

  void _onAnswerSelected(int choiceIndex) {
    setState(() {
      userAnswers[currentQuestionIndex] = choiceIndex;
    });
  }

  void _nextQuestion() {
    if (currentQuestionIndex < questions.length - 1) {
      setState(() {
        currentQuestionIndex++;
      });
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeTest();
    }
  }

  void _previousQuestion() {
    if (currentQuestionIndex > 0) {
      setState(() {
        currentQuestionIndex--;
      });
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _completeTest() {
    setState(() {
      isTestCompleted = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.sessionType == 'practice_listening' 
        ? const Color(0xFF2196F3)
        : const Color(0xFFFF9800);

    return Scaffold(
      appBar: AppBar(
        title: Text(testInfo?['name'] ?? 'Test'),
        backgroundColor: color,
        foregroundColor: Colors.white,
        actions: [
          if (questions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  '${currentQuestionIndex + 1}/${questions.length}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: _buildBody(color),
      bottomNavigationBar: _buildBottomNavigation(color),
    );
  }

  Widget _buildBody(Color color) {
    if (isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: color),
            const SizedBox(height: 16),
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
              Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _loadTestData,
                child: const Text('Thử lại'),
              ),
            ],
          ),
        ),
      );
    }

    if (questions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.quiz_outlined, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text('Không có câu hỏi nào'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.pop(),
              child: const Text('Quay lại'),
            ),
          ],
        ),
      );
    }

    return PageView.builder(
      controller: _pageController,
      onPageChanged: (index) {
        setState(() {
          currentQuestionIndex = index;
        });
      },
      itemCount: questions.length,
      itemBuilder: (context, index) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: QuestionCard(
            questionData: questions[index],
            selectedAnswer: userAnswers[index],
            onAnswerSelected: _onAnswerSelected,
            showResults: isTestCompleted,
          ),
        );
      },
    );
  }

  Widget _buildBottomNavigation(Color color) {
    if (questions.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Previous button
            Expanded(
              child: ElevatedButton(
                onPressed: currentQuestionIndex > 0 ? _previousQuestion : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[300],
                  foregroundColor: Colors.grey[700],
                ),
                child: const Text('Trước'),
              ),
            ),
            const SizedBox(width: 16),

            // Next/Finish button
            Expanded(
              child: ElevatedButton(
                onPressed: currentQuestionIndex < questions.length - 1
                    ? _nextQuestion
                    : _completeTest,
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                ),
                child: Text(
                  currentQuestionIndex < questions.length - 1 
                      ? 'Tiếp' 
                      : 'Hoàn thành',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class QuestionCard extends StatefulWidget {
  final Map<String, dynamic> questionData;
  final int? selectedAnswer;
  final Function(int) onAnswerSelected;
  final bool showResults;

  const QuestionCard({
    super.key,
    required this.questionData,
    this.selectedAnswer,
    required this.onAnswerSelected,
    this.showResults = false,
  });

  @override
  State<QuestionCard> createState() => _QuestionCardState();
}

class _QuestionCardState extends State<QuestionCard> {
  late AudioPlayer _audioPlayer;
  bool isPlaying = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _setupAudioPlayer();
  }

  void _setupAudioPlayer() {
    _audioPlayer.playerStateStream.listen((state) {
      if (mounted) {
        setState(() {
          isPlaying = state.playing;
          isLoading = state.processingState == ProcessingState.loading;
        });
      }
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _playAudio() async {
    try {
      final audioPath = widget.questionData['audio_path'] as String?;
      if (audioPath != null && audioPath.isNotEmpty) {
        await _audioPlayer.setAsset(audioPath);
        await _audioPlayer.play();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi phát audio: Không tìm thấy file âm thanh'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  Future<void> _stopAudio() async {
    await _audioPlayer.stop();
  }

  @override
  Widget build(BuildContext context) {
    final part = widget.questionData['part'] as int;
    final questionNumber = widget.questionData['question_number'] as int;
    final choices = _parseChoices(widget.questionData['choices'] as String);
    final correctAnswerIndex = widget.questionData['correct_answer_index'] as int;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            _buildHeader(part, questionNumber),
            const SizedBox(height: 16),

            // Image (for Part 1) - Always show if available
            if (part == 1) _buildImageDisplay(),

            // Audio controls (for listening parts) - Always show if available
            if (part <= 4) _buildAudioControls(),

            // Question text
            _buildQuestionText(),

            // Passage (for Part 6, 7)
            if (widget.questionData['passage_text'] != null)
              _buildPassageText(),

            const SizedBox(height: 16),

            // Choices
            _buildChoices(choices, correctAnswerIndex),

            // Show explanation and transcript only after test completion
            if (widget.showResults) ...[
              _buildExplanation(),
              if (part <= 4) _buildTranscript(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(int part, int questionNumber) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: part <= 4 ? Colors.blue : Colors.orange,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            'Part $part',
            style: GoogleFonts.inter(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          'Question $questionNumber',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.grey[800],
          ),
        ),
      ],
    );
  }

  Widget _buildImageDisplay() {
    final imagePath = widget.questionData['image_path'] as String?;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: imagePath != null && imagePath.isNotEmpty
          ? ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                imagePath,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return _buildImagePlaceholder('Không thể tải hình ảnh\n$imagePath');
                },
              ),
            )
          : _buildImagePlaceholder('Hình ảnh chưa được thêm'),
    );
  }

  Widget _buildImagePlaceholder(String message) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.image_outlined, size: 48, color: Colors.grey[400]),
        const SizedBox(height: 8),
        Text(
          message,
          style: GoogleFonts.inter(color: Colors.grey[500], fontSize: 12),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildAudioControls() {
    final audioPath = widget.questionData['audio_path'] as String?;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.headphones, color: Colors.blue[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Audio Question',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                color: Colors.blue[700],
              ),
            ),
          ),
          if (audioPath != null && audioPath.isNotEmpty) ...[
            if (isLoading)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              Row(
                children: [
                  IconButton(
                    onPressed: isPlaying ? _stopAudio : _playAudio,
                    icon: Icon(
                      isPlaying ? Icons.stop : Icons.play_arrow,
                      color: Colors.blue[600],
                    ),
                    tooltip: isPlaying ? 'Stop' : 'Play',
                  ),
                  IconButton(
                    onPressed: _playAudio,
                    icon: Icon(Icons.replay, color: Colors.blue[600]),
                    tooltip: 'Replay',
                  ),
                ],
              ),
          ] else
            Text(
              'Audio chưa có sẵn',
              style: GoogleFonts.inter(
                color: Colors.grey[500],
                fontSize: 12,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildQuestionText() {
    final questionText = widget.questionData['question_text'] as String?;
    if (questionText == null || questionText.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Text(
        questionText,
        style: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Colors.grey[800],
          height: 1.5,
        ),
      ),
    );
  }

  Widget _buildPassageText() {
    final passageText = widget.questionData['passage_text'] as String?;
    if (passageText == null || passageText.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Text(
        passageText.replaceAll('\\n', '\n'),
        style: GoogleFonts.inter(
          fontSize: 14,
          color: Colors.grey[700],
          height: 1.6,
        ),
      ),
    );
  }

  Widget _buildChoices(List<String> choices, int correctAnswerIndex) {
    return Column(
      children: choices.asMap().entries.map((entry) {
        final index = entry.key;
        final choice = entry.value;
        final isSelected = widget.selectedAnswer == index;
        final isCorrect = index == correctAnswerIndex;
        
        Color? backgroundColor;
        Color? textColor;
        Color? borderColor;

        if (widget.showResults) {
          if (isCorrect) {
            backgroundColor = Colors.green[50];
            borderColor = Colors.green;
            textColor = Colors.green[700];
          } else if (isSelected && !isCorrect) {
            backgroundColor = Colors.red[50];
            borderColor = Colors.red;
            textColor = Colors.red[700];
          }
        } else if (isSelected) {
          backgroundColor = Colors.blue[50];
          borderColor = Colors.blue;
          textColor = Colors.blue[700];
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          child: InkWell(
            onTap: widget.showResults ? null : () => widget.onAnswerSelected(index),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: borderColor ?? Colors.grey[300]!,
                  width: borderColor != null ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected || (widget.showResults && isCorrect)
                          ? (textColor ?? Colors.blue)
                          : Colors.transparent,
                      border: Border.all(
                        color: textColor ?? Colors.grey[400]!,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        String.fromCharCode(65 + index), // A, B, C, D
                        style: GoogleFonts.inter(
                          color: isSelected || (widget.showResults && isCorrect)
                              ? Colors.white
                              : (textColor ?? Colors.grey[600]),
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
                        color: textColor ?? Colors.grey[800],
                        fontSize: 14,
                        fontWeight: isSelected || (widget.showResults && isCorrect)
                            ? FontWeight.w500
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                  if (widget.showResults && isCorrect)
                    Icon(Icons.check_circle, color: Colors.green),
                  if (widget.showResults && isSelected && !isCorrect)
                    Icon(Icons.cancel, color: Colors.red),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildExplanation() {
    final explanation = widget.questionData['explanation'] as String?;
    if (explanation == null || explanation.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb, color: Colors.green[600], size: 20),
              const SizedBox(width: 8),
              Text(
                'Giải thích',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  color: Colors.green[700],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            explanation,
            style: GoogleFonts.inter(
              color: Colors.green[700],
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTranscript() {
    final transcript = widget.questionData['transcript'] as String?;
    if (transcript == null || transcript.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.transcribe, color: Colors.blue[600], size: 20),
              const SizedBox(width: 8),
              Text(
                'Transcript',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  color: Colors.blue[700],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            transcript,
            style: GoogleFonts.inter(
              color: Colors.blue[700],
              fontSize: 14,
              height: 1.5,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  List<String> _parseChoices(String choicesJson) {
    try {
      final parsed = json.decode(choicesJson) as List<dynamic>;
      return parsed.map((choice) => choice.toString()).toList();
    } catch (e) {
      // Fallback parsing for malformed JSON
      return choicesJson
          .replaceAll(RegExp(r'[\[\]"]'), '')
          .split(',')
          .map((choice) => choice.trim())
          .toList();
    }
  }
}