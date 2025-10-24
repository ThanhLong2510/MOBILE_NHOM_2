import 'package:flutter/material.dart';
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

            _buildModeOption(
              context,
              icon: Icons.assignment_outlined,
              title: 'Luyện theo đề',
              subtitle: 'Làm một bài test trắc nghiệm.',
              onTap: () {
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
            
            if (partNumber == 1 || partNumber == 2)
              _buildModeOption(
                context,
                icon: Icons.edit_note_rounded,
                title: 'Nghe điền từ',
                subtitle: 'Nghe và điền từ còn thiếu.',
                onTap: () {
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
            
            if (partNumber == 3 || partNumber == 4)
              _buildModeOption(
                context,
                icon: Icons.hearing_rounded,
                title: 'Nghe chép chính tả',
                subtitle: 'Nghe và gõ lại toàn bộ đoạn văn.',
                onTap: () {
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