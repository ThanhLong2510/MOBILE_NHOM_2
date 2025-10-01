import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:toeic_practice_app/screens/home/home_screen.dart';

class ReadingPracticeScreen extends StatelessWidget {
  const ReadingPracticeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go("/"),
          tooltip: 'Quay lại',
        ),
        title: const Text('Luyện tập Đọc'),
        backgroundColor: const Color(0xFFFF9800),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFFFF9800).withOpacity(0.1),
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: _buildHeaderCard(),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Chọn Part để luyện tập',
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final parts = [
                        {
                          'part': 5,
                          'title': 'Part 5: Incomplete Sentences',
                          'subtitle': 'Hoàn thành câu • 30 câu • ~10 phút',
                          'description': 'Chọn từ/cụm từ phù hợp để hoàn thành câu',
                          'icon': Icons.text_fields,
                          'color': const Color(0xFF4CAF50),
                          'route': '/reading/part5/timer',
                        },
                        {
                          'part': 6,
                          'title': 'Part 6: Text Completion', 
                          'subtitle': 'Hoàn thành đoạn văn • 16 câu • ~10 phút',
                          'description': 'Điền từ/câu vào chỗ trống trong đoạn văn',
                          'icon': Icons.article,
                          'color': const Color(0xFF2196F3),
                          'route': '/reading/part6/timer',
                        },
                        {
                          'part': 7,
                          'title': 'Part 7: Reading Comprehension',
                          'subtitle': 'Đọc hiểu • 54 câu • ~55 phút', 
                          'description': 'Đọc và trả lời câu hỏi về nội dung',
                          'icon': Icons.library_books,
                          'color': const Color(0xFF9C27B0),
                          'route': '/reading/part7/timer',
                        },
                        {
                          'part': 8,
                          'title': 'Practice Test 1',
                          'subtitle': 'Bài luyện tập tổng hợp • 100 câu',
                          'description': 'Luyện tập tổng hợp tất cả các kỹ năng',
                          'icon': Icons.quiz,
                          'color': const Color(0xFFE91E63),
                          'route': '/reading/practice1',
                        },
                        {
                          'part': 9,
                          'title': 'Practice Test 2',
                          'subtitle': 'Bài luyện tập nâng cao • 100 câu',
                          'description': 'Đề thi thử với độ khó cao hơn',
                          'icon': Icons.assessment,
                          'color': const Color(0xFF607D8B),
                          'route': '/reading/practice2',
                        },
                        {
                          'part': 10,
                          'title': 'Grammar Focus',
                          'subtitle': 'Chuyên đề ngữ pháp • 50 câu',
                          'description': 'Tập trung vào các điểm ngữ pháp quan trọng',
                          'icon': Icons.school,
                          'color': const Color(0xFFFF5722),
                          'route': '/reading/grammar',
                        },
                        {
                          'part': 11,
                          'title': 'Vocabulary Builder',
                          'subtitle': 'Mở rộng từ vựng • 40 câu',
                          'description': 'Củng cố và mở rộng vốn từ vựng TOEIC',
                          'icon': Icons.book,
                          'color': const Color(0xFF795548),
                          'route': '/reading/vocabulary',
                        },
                        {
                          'part': 12,
                          'title': 'Speed Reading',
                          'subtitle': 'Luyện đọc nhanh • 60 câu',
                          'description': 'Nâng cao tốc độ đọc và hiểu',
                          'icon': Icons.speed,
                          'color': const Color(0xFF009688),
                          'route': '/reading/speed',
                        },
                      ];
                      
                      if (index >= parts.length) return null;
                      
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _buildPartCard(context, parts[index]),
                      );
                    },
                    childCount: 8,
                  ),
                ),
              ),
              const SliverToBoxAdapter(
                child: SizedBox(height: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFFFF9800).withOpacity(0.1),
              const Color(0xFFFF9800).withOpacity(0.05),
            ],
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFFFF9800),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF9800).withOpacity(0.3),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: const Icon(
                Icons.menu_book,
                color: Colors.white,
                size: 40,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Luyện tập Reading',
              style: GoogleFonts.inter(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: const Color(0xFFFF9800),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Parts 5-7 • Kỹ năng đọc',
              style: GoogleFonts.inter(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange[200]!),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.orange[600], size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Thông tin luyện tập',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.orange[700],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Part 5: Incomplete Sentences (Hoàn thành câu)\nPart 6: Text Completion (Hoàn thành đoạn văn)\nPart 7: Reading Comprehension (Đọc hiểu)',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: Colors.orange[600],
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPartCard(BuildContext context, Map<String, dynamic> part) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          context.push(part['route']);
        },
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: part['color'],
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: part['color'].withOpacity(0.3),
                          blurRadius: 8,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Icon(
                      part['icon'],
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          part['title'],
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[800],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          part['subtitle'],
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: part['color'].withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.arrow_forward_ios,
                      color: part['color'],
                      size: 16,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                part['description'],
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.grey[600],
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: part['color'].withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Part ${part['part']}',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: part['color'],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}