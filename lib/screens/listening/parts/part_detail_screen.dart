// lib/screens/listening/parts/part_detail_screen.dart

import 'package:flutter/material.dart';
// ✨ QUAN TRỌNG: Import màn hình PartTestListScreen
import 'part_test_list_screen.dart';

class PartDetailScreen extends StatelessWidget {
  final int partNumber;
  final String partTitle;
  final String partDescription;

  const PartDetailScreen({
    Key? key,
    required this.partNumber,
    required this.partTitle,
    required this.partDescription,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Luyện tập Part $partNumber'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(partTitle, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Text(partDescription, style: TextStyle(fontSize: 16, color: Colors.grey[600])),
            const SizedBox(height: 30),

            // --- CÁC NÚT ĐÃ ĐƯỢC SỬA ---

            // 1. Luyện theo đề
            _buildModeOption(
              context,
              icon: Icons.assignment_outlined,
              title: 'Luyện theo đề',
              subtitle: 'Làm một bài test hoàn chỉnh.',
              onTap: () {
                // Điều hướng đến màn hình chọn đề với mode='test'
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PartTestListScreen(
                      partNumber: partNumber,
                      selectedMode: 'test',
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),

            // 2. Nghe điền từ (Chỉ cho Part 1)
            if (partNumber == 1)
              _buildModeOption(
                context,
                icon: Icons.edit,
                title: 'Nghe điền từ',
                subtitle: 'Nghe và điền từ còn thiếu vào chỗ trống.',
                onTap: () {
                  // Điều hướng đến màn hình chọn đề với mode='cloze'
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PartTestListScreen(
                        partNumber: partNumber,
                        selectedMode: 'cloze',
                      ),
                    ),
                  );
                },
              ),

            // 3. Nghe chép chính tả (Chỉ cho Part 3 và 4)
            if (partNumber == 3 || partNumber == 4)
              _buildModeOption(
                context,
                icon: Icons.hearing,
                title: 'Nghe chép chính tả',
                subtitle: 'Nghe và chép lại toàn bộ câu.',
                onTap: () {
                  // Điều hướng đến màn hình chọn đề với mode='dictation'
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PartTestListScreen(
                        partNumber: partNumber,
                        selectedMode: 'dictation',
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  // Widget helper để tạo thẻ lựa chọn (giữ nguyên)
  Widget _buildModeOption(BuildContext context, { required IconData icon, required String title, required String subtitle, required VoidCallback onTap}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Icon(icon, size: 40, color: Theme.of(context).primaryColor),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(subtitle, style: const TextStyle(fontSize: 14, color: Colors.grey)),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}