import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class TrainingModesMenu extends StatelessWidget {
  final int partNumber;

  const TrainingModesMenu({super.key, required this.partNumber});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildModeCard(
          context,
          icon: Icons.edit_note,
          title: 'Điền từ (Dictation)',
          subtitle: 'Nghe và điền từ còn thiếu',
          color: Colors.blue,
          onTap: () {
            // Flow mới: đi tới trang CHỌN ĐỀ, kèm mode=dictation
            context.push('/listening/$partNumber/tests?mode=dictation');
          },
        ),
        const SizedBox(height: 12),
        _buildModeCard(
          context,
          icon: Icons.keyboard,
          title: 'Chép chính tả (Spelling)',
          subtitle: 'Nghe và gõ lại toàn bộ câu',
          color: Colors.green,
          onTap: () {
            // Flow mới: đi tới trang CHỌN ĐỀ, kèm mode=spelling
            context.push('/listening/$partNumber/tests?mode=spelling');
          },
        ),
        if (partNumber == 1) ...[
          const SizedBox(height: 12),
          _buildModeCard(
            context,
            icon: Icons.text_fields,
            title: 'Cloze Test',
            subtitle: 'Điền từ vào transcript',
            color: Colors.orange,
            onTap: () {
              // Flow mới: cũng đi qua CHỌN ĐỀ (nếu bạn muốn chọn đề trước)
              context.push('/listening/$partNumber/tests?mode=cloze');
            },
          ),
        ],
      ],
    );
  }

  Widget _buildModeCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        title: Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 14)),
        trailing: Icon(Icons.arrow_forward_ios, color: color, size: 16),
      ),
    );
  }
}
