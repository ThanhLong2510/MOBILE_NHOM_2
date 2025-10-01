// screens/fill_blanks/fill_blanks_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../services/auth_service.dart';

class FillBlanksScreen extends StatefulWidget {
  const FillBlanksScreen({Key? key}) : super(key: key);

  @override
  State<FillBlanksScreen> createState() => _FillBlanksScreenState();
}

class _FillBlanksScreenState extends State<FillBlanksScreen> {
  final List<FillBlankItem> sampleQuestions = [
    FillBlankItem(
      id: 1,
      title: 'Part 1 - Photo Description',
      blankText: 'The woman is _____ a book in the library.',
      correctAnswer: 'reading',
      hint: 'What action is she doing with the book?',
      difficulty: 'Easy',
      audioPath: 'assets/audio/fill_blanks/fb_001.mp3',
      audioDuration: 8,
    ),
    FillBlankItem(
      id: 2,
      title: 'Part 2 - Question Response',
      blankText: 'When will the meeting _____? - It starts at 3 PM.',
      correctAnswer: 'start',
      hint: 'Think about the beginning of an event',
      difficulty: 'Medium',
      audioPath: 'assets/audio/fill_blanks/fb_002.mp3',
      audioDuration: 10,
    ),
    FillBlankItem(
      id: 3,
      title: 'Part 3 - Short Conversation',
      blankText: 'I need to _____ the quarterly report before the deadline.',
      correctAnswer: 'submit',
      hint: 'What do you do with a completed report?',
      difficulty: 'Medium',
      audioPath: 'assets/audio/fill_blanks/fb_003.mp3',
      audioDuration: 12,
    ),
    FillBlankItem(
      id: 4,
      title: 'Part 4 - Short Talk',
      blankText: 'The conference will be _____ next month in downtown.',
      correctAnswer: 'held',
      hint: 'What happens to events at venues?',
      difficulty: 'Hard',
      audioPath: 'assets/audio/fill_blanks/fb_004.mp3',
      audioDuration: 15,
    ),
  ];

  late List<TextEditingController> controllers;
  late List<bool> showAnswer;
  late List<bool> showHint;
  late List<String> userAnswers;

  @override
  void initState() {
    super.initState();
    controllers = List.generate(sampleQuestions.length, (_) => TextEditingController());
    showAnswer = List.generate(sampleQuestions.length, (_) => false);
    showHint = List.generate(sampleQuestions.length, (_) => false);
    userAnswers = List.generate(sampleQuestions.length, (_) => '');
    
    // Listen to text changes
    for (int i = 0; i < controllers.length; i++) {
      controllers[i].addListener(() {
        setState(() {
          userAnswers[i] = controllers[i].text;
        });
      });
    }
  }

  @override
  void dispose() {
    for (var controller in controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Nghe điền từ',
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFF2196F3),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.help_outline),
            onPressed: () => _showHelpDialog(),
          ),
        ],
      ),
      body: user == null ? _buildLoginPrompt() : _buildFillBlanksContent(),
    );
  }

  Widget _buildLoginPrompt() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.hearing,
              size: 80,
              color: Colors.blue[400],
            ),
            const SizedBox(height: 24),
            Text(
              'Luyện nghe điền từ',
              style: GoogleFonts.inter(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.blue[800],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Đăng nhập để lưu tiến độ và truy cập đầy đủ tính năng luyện nghe điền từ',
              style: GoogleFonts.inter(
                fontSize: 16,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => context.push('/login'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[600],
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  'Đăng nhập ngay',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => context.go('/'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.blue[600],
                side: BorderSide(color: Colors.blue[600]!),
              ),
              child: Text('Về trang chủ'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFillBlanksContent() {
    return Column(
      children: [
        // Header instructions
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.blue[50],
            border: Border(
              bottom: BorderSide(color: Colors.blue[200]!, width: 1),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.hearing, color: Colors.blue[600], size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Luyện nghe điền từ',
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue[800],
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.blue[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${sampleQuestions.length} bài tập',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.blue[700],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Nghe audio và điền từ còn thiếu vào chỗ trống. Tập trung vào từ khóa quan trọng.',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.blue[600],
                ),
              ),
            ],
          ),
        ),
        
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: sampleQuestions.length,
            itemBuilder: (context, index) {
              final question = sampleQuestions[index];
              return _buildQuestionCard(question, index);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionCard(FillBlankItem question, int index) {
    final isAnswerVisible = showAnswer[index];
    final isHintVisible = showHint[index];
    final userAnswer = userAnswers[index].trim().toLowerCase();
    final correctAnswer = question.correctAnswer.toLowerCase();
    final isCorrect = userAnswer == correctAnswer;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.blue[600],
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${question.id}',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        question.title,
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                      Text(
                        'Fill in the blank',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                _buildDifficultyChip(question.difficulty),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Audio player
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.blue[600],
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: Icon(
                        Icons.play_arrow,
                        color: Colors.white,
                        size: 24,
                      ),
                      onPressed: () => _playAudio(index),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Audio ${question.id}',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.blue[700],
                          ),
                        ),
                        Text(
                          'Thời lượng: ${question.audioDuration}s',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: Colors.blue[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Sentence with blank
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Điền từ vào chỗ trống:',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 12),
                  RichText(
                    text: TextSpan(
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        height: 1.6,
                        color: Colors.grey[800],
                      ),
                      children: _buildTextWithBlank(question.blankText),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Input field
            TextField(
              controller: controllers[index],
              decoration: InputDecoration(
                hintText: 'Nhập từ bạn nghe được...',
                hintStyle: GoogleFonts.inter(color: Colors.grey[500]),
                prefixIcon: Icon(Icons.edit, color: Colors.blue[600]),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.blue[600]!, width: 2),
                ),
                suffixIcon: userAnswer.isNotEmpty
                    ? Icon(
                        isCorrect ? Icons.check_circle : Icons.cancel,
                        color: isCorrect ? Colors.green : Colors.red,
                      )
                    : null,
              ),
              style: GoogleFonts.inter(fontSize: 16),
            ),
            
            // Hint section
            if (isHintVisible) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber[200]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.lightbulb_outline, color: Colors.amber[700], size: 16),
                    const SizedBox(width: 8),
                    Text(
                      'Gợi ý: ',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.amber[800],
                      ),
                    ),
                    Expanded(
                      child: Text(
                        question.hint,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: Colors.amber[800],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            
            // Answer section
            if (isAnswerVisible) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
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
                        Icon(Icons.check_circle, color: Colors.green[600], size: 16),
                        const SizedBox(width: 6),
                        Text(
                          'Đáp án đúng:',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.green[700],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      question.correctAnswer,
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.green[800],
                      ),
                    ),
                    if (userAnswer.isNotEmpty && !isCorrect) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Câu trả lời của bạn: "$userAnswer"',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: Colors.red[600],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            
            const SizedBox(height: 16),
            
            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => setState(() {
                      showHint[index] = !showHint[index];
                    }),
                    icon: Icon(Icons.lightbulb_outline, size: 18),
                    label: Text(isHintVisible ? 'Ẩn gợi ý' : 'Gợi ý'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.amber[700],
                      side: BorderSide(color: Colors.amber[300]!),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _checkAnswer(index),
                    icon: Icon(Icons.check, size: 18),
                    label: Text(isAnswerVisible ? 'Ẩn đáp án' : 'Kiểm tra'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[600],
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDifficultyChip(String difficulty) {
    Color color;
    switch (difficulty.toLowerCase()) {
      case 'easy':
        color = Colors.green;
        break;
      case 'medium':
        color = Colors.orange;
        break;
      case 'hard':
        color = Colors.red;
        break;
      default:
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        difficulty,
        style: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  List<TextSpan> _buildTextWithBlank(String text) {
    final parts = text.split('_____');
    final List<TextSpan> spans = [];
    
    for (int i = 0; i < parts.length; i++) {
      spans.add(TextSpan(text: parts[i]));
      
      if (i < parts.length - 1) {
        spans.add(TextSpan(
          text: '_____',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.bold,
            color: Colors.blue[600],
            decoration: TextDecoration.underline,
          ),
        ));
      }
    }
    
    return spans;
  }

  void _playAudio(int index) {
    // TODO: Implement actual audio playback
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đang phát audio bài ${index + 1}...'),
        backgroundColor: Colors.blue[600],
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _checkAnswer(int index) {
    setState(() {
      showAnswer[index] = !showAnswer[index];
    });

    if (showAnswer[index]) {
      final userAnswer = userAnswers[index].trim().toLowerCase();
      final correctAnswer = sampleQuestions[index].correctAnswer.toLowerCase();
      final isCorrect = userAnswer == correctAnswer;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isCorrect ? 'Chính xác!' : 'Chưa đúng, hãy thử lại'),
          backgroundColor: isCorrect ? Colors.green[600] : Colors.red[600],
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Hướng dẫn nghe điền từ',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHelpItem('1. Nghe audio cẩn thận'),
            _buildHelpItem('2. Xác định từ còn thiếu trong câu'),
            _buildHelpItem('3. Điền từ vào ô trống'),
            _buildHelpItem('4. Sử dụng gợi ý nếu cần'),
            _buildHelpItem('5. Kiểm tra đáp án để xem kết quả'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Đã hiểu'),
          ),
        ],
      ),
    );
  }

  Widget _buildHelpItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: GoogleFonts.inter(fontSize: 14),
      ),
    );
  }
}

// Model class for fill blank items
class FillBlankItem {
  final int id;
  final String title;
  final String blankText;
  final String correctAnswer;
  final String hint;
  final String difficulty;
  final String audioPath;
  final int audioDuration; // seconds

  FillBlankItem({
    required this.id,
    required this.title,
    required this.blankText,
    required this.correctAnswer,
    required this.hint,
    required this.difficulty,
    required this.audioPath,
    required this.audioDuration,
  });
}