import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../listening_part_timer_selection_screen.dart';
import '../../../config/colors.dart';
import '../../../services/listening_repo.dart';

class PartTestListScreen extends StatelessWidget {
  final int partNumber;
  final String? selectedMode;

  const PartTestListScreen({
    super.key,
    required this.partNumber,
    this.selectedMode,
  });

  @override
  Widget build(BuildContext context) {
    const partNames = {
      1: 'Part 1: Photographs',
      2: 'Part 2: Question-Response',
      3: 'Part 3: Conversations',
      4: 'Part 4: Talks',
    };

    String getTitle() {
      switch (selectedMode) {
        case 'test':
          return 'Chọn đề thi Part $partNumber';
        case 'cloze':
          return 'Chọn đề điền từ Part $partNumber';
        case 'dictation':
          return 'Chọn đề chép chính tả Part $partNumber';
        default:
          return 'Chọn đề Part $partNumber';
      }
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(getTitle()),
      ),
      body: FutureBuilder<List<Map<String, String>>>(
        future: ListeningRepo.getAvailableTests(partNumber),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Không có đề thi nào cho phần này.'));
          }

          final tests = snapshot.data!;
          return ListView.separated(
            padding: const EdgeInsets.all(16.0),
            itemCount: tests.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final test = tests[index];
              final String testId = test['id'] ?? '';
              final String testName = test['name'] ?? 'Không có tên';

              return Card(
                elevation: 2,
                shadowColor: Colors.black.withOpacity(0.05),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  leading: CircleAvatar(
                    radius: 25,
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    child: const Icon(Icons.article_rounded,
                        color: AppColors.primary),
                  ),
                  title: Text(
                    testName,
                    style: GoogleFonts.inter(
                        fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded,
                      color: Colors.grey),
                  onTap: () {
                    if (selectedMode == 'test') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              ListeningPartTimerSelectionScreen(
                            partNumber: partNumber,
                            partName:
                                partNames[partNumber] ?? 'Part $partNumber',
                            testId: testId,
                          ),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Tính năng này đang được phát triển.'),
                          backgroundColor: Colors.orange,
                        ),
                      );
                    }
                  },
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}