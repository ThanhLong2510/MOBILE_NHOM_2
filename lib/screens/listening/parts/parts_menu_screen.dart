import 'package:flutter/material.dart';
import '../../../config/colors.dart'; // nếu bạn dùng AppColors

/// Hiển thị danh sách Part 1–4
/// Khi nhấn, show ModalBottomSheet để chọn chế độ luyện tập
class PartsMenuScreen extends StatelessWidget {
  const PartsMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final parts = [
      {'part': 1, 'name': 'Photographs'},
      {'part': 2, 'name': 'Question–Response'},
      {'part': 3, 'name': 'Conversations'},
      {'part': 4, 'name': 'Talks'},
    ];

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: parts.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final p = parts[i];
        return _partCard(
          context,
          p['part'] as int,
          p['name'] as String,
        );
      },
    );
  }

  /// Thẻ hiển thị từng Part
  Widget _partCard(BuildContext context, int part, String name) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showPartOptions(context, part),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.primary.withOpacity(0.1),
                child: Text(
                  'P$part',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  /// Hiển thị lựa chọn chế độ khi bấm vào 1 Part
  Future<void> _showPartOptions(BuildContext context, int part) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.quiz_outlined),
              title: const Text('Trắc nghiệm (chuẩn TOEIC)'),
              onTap: () => Navigator.pop(context, 'mcq'),
            ),
            if (part == 1)
              ListTile(
                leading: const Icon(Icons.edit_note_outlined),
                title: const Text('Điền từ (Cloze – Part 1)'),
                onTap: () => Navigator.pop(context, 'cloze'),
              ),
            ListTile(
              leading: const Icon(Icons.mic_outlined),
              title: const Text('Chép chính tả (Dictation)'),
              onTap: () => Navigator.pop(context, 'dict'),
            ),
          ],
        ),
      ),
    );

    if (selected == null) return;

    // Xử lý điều hướng
    switch (selected) {
      case 'mcq':
        Navigator.pushNamed(context, '/listening/part$part/mcq');
        break;
      case 'cloze':
        Navigator.pushNamed(context, '/listening/part1/cloze');
        break;
      case 'dict':
        Navigator.pushNamed(context, '/listening/part$part/dictation');
        break;
    }
  }
}
