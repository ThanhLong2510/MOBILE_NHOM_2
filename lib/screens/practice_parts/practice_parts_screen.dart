// screens/practice_parts/practice_parts_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../services/auth_service.dart';

class PracticePartsScreen extends StatefulWidget {
  const PracticePartsScreen({Key? key}) : super(key: key);

  @override
  State<PracticePartsScreen> createState() => _PracticePartsScreenState();
}

class _PracticePartsScreenState extends State<PracticePartsScreen> {
  final List<TOEICPart> toeicParts = [
    TOEICPart(
      partNumber: 1,
      title: 'Part 1 - Photograph Description',
      description: 'Nghe và chọn mô tả đúng nhất cho bức ảnh',
      questionCount: 6,
      timeLimit: 3, // minutes per question avg
      color: 0xFF4CAF50,
      type: 'listening',
      skills: ['Listening comprehension', 'Vocabulary', 'Description'],
      difficulty: 'Easy',
    ),
    TOEICPart(
      partNumber: 2,
      title: 'Part 2 - Question-Response',
      description: 'Nghe câu hỏi và chọn phản hồi phù hợp nhất',
      questionCount: 25,
      timeLimit: 25, // total time for part
      color: 0xFF2196F3,
      type: 'listening',
      skills: ['Listening comprehension', 'Question patterns', 'Context'],
      difficulty: 'Medium',
    ),
    TOEICPart(
      partNumber: 3,
      title: 'Part 3 - Short Conversations',
      description: 'Nghe đoạn hội thoại ngắn và trả lời câu hỏi',
      questionCount: 39,
      timeLimit: 45,
      color: 0xFFFF9800,
      type: 'listening',
      skills: ['Conversation understanding', 'Detail comprehension', 'Inference'],
      difficulty: 'Medium',
    ),
    TOEICPart(
      partNumber: 4,
      title: 'Part 4 - Short Talks',
      description: 'Nghe bài nói ngắn và trả lời câu hỏi',
      questionCount: 30,
      timeLimit: 45,
      color: 0xFF9C27B0,
      type: 'listening',
      skills: ['Monologue understanding', 'Main ideas', 'Specific information'],
      difficulty: 'Hard',
    ),
    TOEICPart(
      partNumber: 5,
      title: 'Part 5 - Incomplete Sentences',
      description: 'Chọn từ hoặc cụm từ để hoàn thành câu',
      questionCount: 30,
      timeLimit: 22,
      color: 0xFFE91E63,
      type: 'reading',
      skills: ['Grammar', 'Vocabulary', 'Sentence structure'],
      difficulty: 'Medium',
    ),
    TOEICPart(
      partNumber: 6,
      title: 'Part 6 - Text Completion',
      description: 'Chọn từ hoặc câu để hoàn thành đoạn văn',
      questionCount: 16,
      timeLimit: 12,
      color: 0xFF00BCD4,
      type: 'reading',
      skills: ['Context clues', 'Cohesion', 'Text structure'],
      difficulty: 'Medium',
    ),
    TOEICPart(
      partNumber: 7,
      title: 'Part 7 - Reading Comprehension',
      description: 'Đọc hiểu các đoạn văn và trả lời câu hỏi',
      questionCount: 54,
      timeLimit: 54,
      color: 0xFF795548,
      type: 'reading',
      skills: ['Reading comprehension', 'Detail questions', 'Inference'],
      difficulty: 'Hard',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Luyện đề theo Part',
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFF9C27B0),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.help_outline),
            onPressed: () => _showPartGuide(),
          ),
        ],
      ),
      body: user == null ? _buildLoginPrompt() : _buildPartsContent(),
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
              Icons.psychology,
              size: 80,
              color: Colors.purple[400],
            ),
            const SizedBox(height: 24),
            Text(
              'Luyện tập theo Part',
              style: GoogleFonts.inter(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.purple[800],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Đăng nhập để lưu tiến độ và truy cập đầy đủ tính năng luyện tập theo từng phần TOEIC',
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
                  backgroundColor: Colors.purple[600],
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
                foregroundColor: Colors.purple[600],
                side: BorderSide(color: Colors.purple[600]!),
              ),
              child: Text('Về trang chủ'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPartsContent() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.purple[50],
            border: Border(
              bottom: BorderSide(color: Colors.purple[200]!, width: 1),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.psychology, color: Colors.purple[600], size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Chọn Part để luyện tập',
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.purple[800],
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.purple[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '7 Parts',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.purple[700],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Luyện tập riêng từng phần để cải thiện kỹ năng. Mỗi part có độ khó và kỹ năng riêng.',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.purple[600],
                ),
              ),
            ],
          ),
        ),
        
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: toeicParts.length,
            itemBuilder: (context, index) {
              return _buildPartCard(toeicParts[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPartCard(TOEICPart part) {
    final color = Color(part.color);
    final isListening = part.type == 'listening';
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _startPartPractice(part),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${part.partNumber}',
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    
                    const SizedBox(width: 16),
                    
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            part.title,
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[800],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            part.description,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    
                    Column(
                      children: [
                        _buildDifficultyChip(part.difficulty),
                        const SizedBox(height: 4),
                        Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.grey[400],
                          size: 16,
                        ),
                      ],
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: color.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isListening ? Icons.headphones : Icons.menu_book,
                            size: 14,
                            color: color,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isListening ? 'Listening' : 'Reading',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: color,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.quiz,
                            size: 14,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${part.questionCount} câu',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 14,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${part.timeLimit} phút',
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
                
                const SizedBox(height: 12),
                
                // Skills
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: part.skills.map((skill) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: color.withOpacity(0.2)),
                    ),
                    child: Text(
                      skill,
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        color: color,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  )).toList(),
                ),
              ],
            ),
          ),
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
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        difficulty,
        style: GoogleFonts.inter(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  void _startPartPractice(TOEICPart part) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Luyện tập ${part.title.split(' - ')[0]}',
            style: GoogleFonts.inter(fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  part.description,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Chọn số lượng câu hỏi:',
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 12),
                _buildQuestionCountOption('5 câu', '~${(part.timeLimit * 5 / part.questionCount).ceil()} phút'),
                _buildQuestionCountOption('10 câu', '~${(part.timeLimit * 10 / part.questionCount).ceil()} phút'),
                _buildQuestionCountOption('15 câu', '~${(part.timeLimit * 15 / part.questionCount).ceil()} phút'),
                _buildQuestionCountOption('Tất cả (${part.questionCount})', '~${part.timeLimit} phút'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Hủy'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildQuestionCountOption(String title, String duration) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      child: OutlinedButton(
        onPressed: () {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Bắt đầu luyện tập: $title'),
              backgroundColor: Colors.purple[600],
              duration: Duration(seconds: 2),
            ),
          );
        },
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.purple[600],
          side: BorderSide(color: Colors.purple[300]!),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: GoogleFonts.inter(fontWeight: FontWeight.w500),
              ),
              Text(
                duration,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPartGuide() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Hướng dẫn luyện tập theo Part',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildGuideSection(
                'Listening (Parts 1-4)',
                'Tập trung vào kỹ năng nghe hiểu với các dạng bài khác nhau.',
                [
                  'Part 1: Mô tả hình ảnh',
                  'Part 2: Hỏi - đáp',
                  'Part 3: Hội thoại ngắn', 
                  'Part 4: Bài nói ngắn'
                ],
              ),
              const SizedBox(height: 16),
              _buildGuideSection(
                'Reading (Parts 5-7)',
                'Phát triển kỹ năng đọc hiểu và ngữ pháp.',
                [
                  'Part 5: Hoàn thành câu',
                  'Part 6: Hoàn thành đoạn văn',
                  'Part 7: Đọc hiểu'
                ],
              ),
            ],
          ),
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

  Widget _buildGuideSection(String title, String description, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.inter(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          description,
          style: GoogleFonts.inter(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 8),
        ...items.map((item) => Padding(
          padding: const EdgeInsets.only(left: 16, bottom: 4),
          child: Text(
            '• $item',
            style: GoogleFonts.inter(fontSize: 13),
          ),
        )).toList(),
      ],
    );
  }
}

// Model class for TOEIC Parts
class TOEICPart {
  final int partNumber;
  final String title;
  final String description;
  final int questionCount;
  final int timeLimit; // in minutes
  final int color;
  final String type; // 'listening' or 'reading'
  final List<String> skills;
  final String difficulty;

  TOEICPart({
    required this.partNumber,
    required this.title,
    required this.description,
    required this.questionCount,
    required this.timeLimit,
    required this.color,
    required this.type,
    required this.skills,
    required this.difficulty,
  });
}