// screens/dictation/dictation_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../services/auth_service.dart';

class DictationScreen extends StatefulWidget {
  const DictationScreen({Key? key}) : super(key: key);

  @override
  State<DictationScreen> createState() => _DictationScreenState();
}

class _DictationScreenState extends State<DictationScreen> {
  final List<DictationItem> sampleDictations = [
    DictationItem(
      id: 1,
      title: 'Business Meeting',
      text: 'The meeting will start at nine o\'clock in the conference room.',
      difficulty: 'Easy',
      duration: 5,
      maxPlayCount: 3,
      audioPath: 'assets/audio/dictation/dict_001.mp3',
    ),
    DictationItem(
      id: 2,
      title: 'Office Conversation',
      text: 'Could you please send me the quarterly report by tomorrow morning?',
      difficulty: 'Medium',
      duration: 6,
      maxPlayCount: 3,
      audioPath: 'assets/audio/dictation/dict_002.mp3',
    ),
    DictationItem(
      id: 3,
      title: 'Phone Call',
      text: 'I\'m sorry, but the manager is not available at the moment. Would you like to leave a message?',
      difficulty: 'Hard',
      duration: 8,
      maxPlayCount: 2,
      audioPath: 'assets/audio/dictation/dict_003.mp3',
    ),
  ];

  late List<TextEditingController> controllers;
  late List<bool> showAnswer;
  late List<int> playCount;

  @override
  void initState() {
    super.initState();
    controllers = List.generate(sampleDictations.length, (_) => TextEditingController());
    showAnswer = List.generate(sampleDictations.length, (_) => false);
    playCount = List.generate(sampleDictations.length, (_) => 0);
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
    // Check if user is logged in for this feature
    final user = AuthService.currentUser;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Nghe chép',
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFFFF9800),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.help_outline),
            onPressed: () => _showHelpDialog(),
          ),
        ],
      ),
      body: user == null ? _buildLoginPrompt() : _buildDictationContent(),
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
              Icons.keyboard_voice,
              size: 80,
              color: Colors.orange[400],
            ),
            const SizedBox(height: 24),
            Text(
              'Luyện nghe chép',
              style: GoogleFonts.inter(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.orange[800],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Đăng nhập để lưu tiến độ và truy cập đầy đủ tính năng luyện nghe chép',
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
                  backgroundColor: Colors.orange[600],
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
                foregroundColor: Colors.orange[600],
                side: BorderSide(color: Colors.orange[600]!),
              ),
              child: Text('Về trang chủ'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDictationContent() {
    return Column(
      children: [
        // Header instructions
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.orange[50],
            border: Border(
              bottom: BorderSide(color: Colors.orange[200]!, width: 1),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.keyboard_voice, color: Colors.orange[600], size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Luyện nghe chép',
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange[800],
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.orange[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${sampleDictations.length} bài tập',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.orange[700],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Nghe audio và viết lại chính xác những gì bạn nghe được. Mỗi bài có số lần nghe giới hạn.',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.orange[600],
                ),
              ),
            ],
          ),
        ),
        
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: sampleDictations.length,
            itemBuilder: (context, index) {
              final dictation = sampleDictations[index];
              return _buildDictationCard(dictation, index);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDictationCard(DictationItem dictation, int index) {
    final remainingPlays = dictation.maxPlayCount - playCount[index];
    final isAnswerVisible = showAnswer[index];
    final userText = controllers[index].text;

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
                    color: Colors.orange[600],
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${dictation.id}',
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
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
                        dictation.title,
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                      Text(
                        'Dictation Exercise',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                _buildDifficultyChip(dictation.difficulty),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Audio info
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Text(
                    'Thời gian: ${dictation.duration}s',
                    style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[600]),
                  ),
                  const SizedBox(width: 16),
                  Icon(Icons.repeat, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    'Còn lại: $remainingPlays lần',
                    style: GoogleFonts.inter(
                      fontSize: 13, 
                      color: remainingPlays > 0 ? Colors.grey[600] : Colors.red[600],
                      fontWeight: remainingPlays > 0 ? FontWeight.normal : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Audio player
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange[200]!),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: remainingPlays > 0 ? Colors.orange[600] : Colors.grey[400],
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: Icon(
                        Icons.play_arrow,
                        color: Colors.white,
                        size: 24,
                      ),
                      onPressed: remainingPlays > 0 ? () => _playAudio(index) : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          remainingPlays > 0 ? 'Nhấn để nghe audio' : 'Đã hết lượt nghe',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: remainingPlays > 0 ? Colors.orange[700] : Colors.grey[600],
                          ),
                        ),
                        Text(
                          'Thời lượng: ${dictation.duration} giây',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Text input area
            TextField(
              controller: controllers[index],
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Viết lại những gì bạn nghe được...',
                hintStyle: GoogleFonts.inter(color: Colors.grey[500]),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.orange[600]!, width: 2),
                ),
                contentPadding: const EdgeInsets.all(12),
              ),
              style: GoogleFonts.inter(fontSize: 14),
            ),
            
            if (isAnswerVisible) ...[
              const SizedBox(height: 16),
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
                          'Đáp án chính xác:',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.green[700],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      dictation.text,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Colors.green[800],
                        height: 1.4,
                      ),
                    ),
                    if (userText.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Độ chính xác: ${_calculateAccuracy(userText, dictation.text)}%',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.green[700],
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
                    onPressed: () {
                      setState(() {
                        controllers[index].clear();
                        showAnswer[index] = false;
                      });
                    },
                    icon: Icon(Icons.refresh, size: 18),
                    label: Text('Làm lại'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.grey[600],
                      side: BorderSide(color: Colors.grey[300]!),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: userText.isEmpty ? null : () => _checkAnswer(index),
                    icon: Icon(Icons.check, size: 18),
                    label: Text(isAnswerVisible ? 'Ẩn đáp án' : 'Kiểm tra'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange[600],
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

  void _playAudio(int index) {
    if (playCount[index] >= sampleDictations[index].maxPlayCount) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Bạn đã hết lượt nghe cho bài này'),
          backgroundColor: Colors.red[600],
        ),
      );
      return;
    }

    setState(() {
      playCount[index]++;
    });

    // TODO: Implement actual audio playback
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đang phát audio bài ${index + 1}... (Còn ${sampleDictations[index].maxPlayCount - playCount[index]} lượt)'),
        backgroundColor: Colors.orange[600],
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _checkAnswer(int index) {
    setState(() {
      showAnswer[index] = !showAnswer[index];
    });

    if (showAnswer[index]) {
      final accuracy = _calculateAccuracy(controllers[index].text, sampleDictations[index].text);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Độ chính xác: $accuracy%'),
          backgroundColor: accuracy >= 80 ? Colors.green[600] : Colors.orange[600],
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  int _calculateAccuracy(String userText, String correctText) {
    if (userText.isEmpty) return 0;
    
    final userWords = userText.toLowerCase().trim().split(RegExp(r'\s+'));
    final correctWords = correctText.toLowerCase().trim().split(RegExp(r'\s+'));
    
    int correctCount = 0;
    int minLength = userWords.length < correctWords.length ? userWords.length : correctWords.length;
    
    for (int i = 0; i < minLength; i++) {
      if (userWords[i] == correctWords[i]) {
        correctCount++;
      }
    }
    
    return ((correctCount / correctWords.length) * 100).round();
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Hướng dẫn luyện nghe chép',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHelpItem('1. Nghe audio cẩn thận'),
            _buildHelpItem('2. Viết lại chính xác những gì bạn nghe'),
            _buildHelpItem('3. Mỗi bài có số lần nghe giới hạn'),
            _buildHelpItem('4. Kiểm tra đáp án để xem độ chính xác'),
            _buildHelpItem('5. Luyện tập thường xuyên để cải thiện kỹ năng'),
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

// Model class for dictation items
class DictationItem {
  final int id;
  final String title;
  final String text;
  final String difficulty;
  final int duration; // seconds
  final int maxPlayCount;
  final String audioPath;

  DictationItem({
    required this.id,
    required this.title,
    required this.text,
    required this.difficulty,
    required this.duration,
    required this.maxPlayCount,
    required this.audioPath,
  });
}