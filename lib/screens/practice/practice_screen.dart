// lib/screens/practice/practice_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
// ✨ THÊM MỚI: Import màn hình PartDetailScreen để điều hướng
import 'package:toeic_practice_app/screens/listening/parts/part_detail_screen.dart';
import '../../config/colors.dart';
import 'package:go_router/go_router.dart';
import '../reading/test_selection_screen.dart';
// Thêm import
import '../../services/history_service.dart';

// ✨ SỬA: Chuyển thành StatelessWidget vì không cần quản lý trạng thái tab nữa
class PracticeScreen extends StatelessWidget {
  const PracticeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // ✨ MỚI: Định nghĩa dữ liệu cho các Part để dễ quản lý
    final listeningParts = [
      {
        'part': 1,
        'title': 'Part 1: Photographs',
        'subtitle': '6 câu hỏi - Nhìn tranh và chọn mô tả đúng.',
        'description': 'Nhìn vào bức tranh và chọn mô tả đúng nhất.',
        'icon': Icons.photo_camera_rounded,
        'color': AppColors.part1,
      },
      {
        'part': 2,
        'title': 'Part 2: Question-Response',
        'subtitle': '25 câu hỏi - Nghe câu hỏi và chọn câu trả lời.',
        'description': 'Nghe câu hỏi và chọn câu trả lời phù hợp.',
        'icon': Icons.question_answer_rounded,
        'color': AppColors.part2,
      },
      {
        'part': 3,
        'title': 'Part 3: Conversations',
        'subtitle': '39 câu hỏi - Nghe hội thoại và trả lời.',
        'description': 'Nghe đoạn hội thoại và trả lời câu hỏi.',
        'icon': Icons.people_rounded,
        'color': AppColors.part3,
      },
      {
        'part': 4,
        'title': 'Part 4: Talks',
        'subtitle': '30 câu hỏi - Nghe bài nói và trả lời.',
        'description': 'Nghe bài nói ngắn và trả lời câu hỏi',
        'icon': Icons.mic_rounded,
        'color': AppColors.part4,
      },
    ];

    final readingParts = [
      {
        'part': 5,
        'title': 'Part 5: Incomplete Sentences',
        'subtitle': '30 câu hỏi - Hoàn thành câu.',
        'icon': Icons.short_text_rounded,
        'color': const Color(0xFF4CAF50),
      },
      {
        'part': 6,
        'title': 'Part 6: Text Completion',
        'subtitle': '16 câu hỏi - Hoàn thành đoạn văn.',
        'icon': Icons.description_rounded,
        'color': const Color(0xFF2196F3),
      },
      {
        'part': 7,
        'title': 'Part 7: Reading Comprehension',
        'subtitle': '54 câu hỏi - Đọc hiểu.',
        'icon': Icons.menu_book_rounded,
        'color': const Color(0xFF9C27B0),
      },
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            title: Text(
              'Luyện tập',
              style: GoogleFonts.inter(fontWeight: FontWeight.bold),
            ),
            centerTitle: true,
            floating: true,
            snap: true,
            elevation: 2,
            backgroundColor: Colors.white,
            foregroundColor: AppColors.textPrimary,
            actions: [
              IconButton(
                icon: const Icon(Icons.history_rounded),
                onPressed: () {
                  // TODO: Điều hướng đến màn hình lịch sử luyện tập
                },
                tooltip: 'Lịch sử luyện tập',
              ),
            ],
          ),

          // --- PHẦN LUYỆN NGHE ---
          _buildSectionHeader('Luyện Nghe'),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final part = listeningParts[index];
                  return _partTile(
                    context,
                    title: part['title'] as String,
                    subtitle: part['subtitle'] as String,
                    icon: part['icon'] as IconData,
                    color: part['color'] as Color,
                    onTap: () {
                      // ✨ SỬA: Điều hướng đến PartDetailScreen với đầy đủ thông tin
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PartDetailScreen(
                            partNumber: part['part'] as int,
                            partTitle: part['title'] as String,
                            partDescription: part['description'] as String,
                          ),
                        ),
                      );
                    },
                  );
                },
                childCount: listeningParts.length,
              ),
            ),
          ),

          // --- PHẦN LUYỆN ĐỌC ---
          _buildSectionHeader('Luyện Đọc'),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final part = readingParts[index];
                  return _partTile(
                    context,
                    title: part['title'] as String,
                    subtitle: part['subtitle'] as String,
                    icon: part['icon'] as IconData,
                    color: part['color'] as Color,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              TestSelectionScreen(part: part['part'] as int),
                        ),
                      );
                    },
                  );
                },
                childCount: readingParts.length,
              ),
            ),
          ),
           SliverToBoxAdapter(child: const SizedBox(height: 20)),
        ],
      ),
    );
  }

  // Widget helper cho tiêu đề mỗi phần (Listening, Reading)
  SliverToBoxAdapter _buildSectionHeader(String title) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
        child: Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
  
  // Widget helper để hiển thị card cho mỗi Part
  Widget _partTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Card(
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
          leading: CircleAvatar(
            radius: 25,
            backgroundColor: color.withOpacity(.15),
            child: Icon(icon, color: color, size: 26),
          ),
          title: Text(
            title,
            style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          subtitle: Text(
            subtitle,
            style: GoogleFonts.inter(fontSize: 13, color: Colors.grey.shade600),
          ),
          trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
          onTap: onTap,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
    );
  }

  // Hàm hoàn thành bài luyện tập
  Future<void> _onPracticeComplete(BuildContext context) async {
    // Tính điểm (code của bạn)
    int correctCount = 0;
    int totalQuestions = 10; // Ví dụ
    
    // ... logic tính điểm ...

    // ✅ LƯU LỊCH SỬ
    await HistoryService.savePracticeHistory(
      title: 'Luyện tập TOEIC', // Hoặc tên bài cụ thể
      score: correctCount,
      total: totalQuestions,
      partName: 'Part 5', // Tùy chỉnh theo part đang luyện
    );

    // Hiển thị kết quả
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Kết quả bài thi'),
        content: Column(
          children: [
            Text('ĐÚNG: $correctCount'),
            Text('SAI: ${totalQuestions - correctCount}'),
            Text('TỔNG ĐIỂM: ${((correctCount / totalQuestions) * 100).toStringAsFixed(0)}%'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }
}
