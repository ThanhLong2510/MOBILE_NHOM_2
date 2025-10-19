// lib/screens/listening_practice/listening_practice_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
// Đảm bảo đường dẫn import này chính xác với cấu trúc thư mục của bạn
import '../listening/parts/part_detail_screen.dart'; 

class ListeningPracticeScreen extends StatelessWidget {
  const ListeningPracticeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
          tooltip: 'Quay lại',
        ),
        title: const Text('Luyện tập Nghe'),
        backgroundColor: const Color(0xFF2196F3),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF2196F3).withOpacity(0.1),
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
                          'part': 1,
                          'title': 'Part 1: Photographs',
                          'subtitle': 'Miêu tả tranh • 6 câu • ~3 phút',
                          'description': 'Nghe và chọn câu miêu tả đúng bức ảnh',
                          'icon': Icons.photo_camera,
                          'color': const Color(0xFF4CAF50),
                        },
                        {
                          'part': 2,
                          'title': 'Part 2: Question-Response',
                          'subtitle': 'Hỏi đáp • 25 câu • ~9 phút',
                          'description': 'Nghe câu hỏi và chọn câu trả lời phù hợp',
                          'icon': Icons.question_answer,
                          'color': const Color(0xFFFF9800),
                        },
                        {
                          'part': 3,
                          'title': 'Part 3: Conversations',
                          'subtitle': 'Hội thoại • 39 câu • ~17 phút',
                          'description': 'Nghe đoạn hội thoại và trả lời câu hỏi',
                          'icon': Icons.groups,
                          'color': const Color(0xFF9C27B0),
                        },
                        {
                          'part': 4,
                          'title': 'Part 4: Talks',
                          'subtitle': 'Bài nói • 30 câu • ~16 phút',
                          'description': 'Nghe bài nói ngắn và trả lời câu hỏi',
                          'icon': Icons.campaign,
                          'color': const Color(0xFFF44336),
                        },
                      ];

                      if (index >= parts.length) return null;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _buildPartCard(context, parts[index]),
                      );
                    },
                    childCount: 4,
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
    // Giữ nguyên như cũ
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
              const Color(0xFF2196F3).withOpacity(0.1),
              const Color(0xFF2196F3).withOpacity(0.05),
            ],
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFF2196F3),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2196F3).withOpacity(0.3),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: const Icon(
                Icons.headphones,
                color: Colors.white,
                size: 40,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Luyện tập Listening',
              style: GoogleFonts.inter(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2196F3),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Parts 1-4 • Kỹ năng nghe',
              style: GoogleFonts.inter(
                fontSize: 16,
                color: Colors.grey[600],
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
          // ✨ CHỖ SỬA DUY NHẤT LÀ ĐÂY ✨
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PartDetailScreen(
                partNumber: part['part'],
                partTitle: part['title'],
                partDescription: part['description'],
              ),
            ),
          );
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