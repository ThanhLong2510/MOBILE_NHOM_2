import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

class ListeningPart3Screen extends StatefulWidget {
  final int timeLimit;

  const ListeningPart3Screen({super.key, this.timeLimit = 0});

  @override
  State<ListeningPart3Screen> createState() => _ListeningPart3ScreenState();
}

class _ListeningPart3ScreenState extends State<ListeningPart3Screen> {
  int currentQuestion = 1;
  final int totalQuestions = 39;
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Part 3: Conversations'),
        backgroundColor: const Color(0xFF9C27B0),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.groups, size: 80, color: Color(0xFF9C27B0)),
            const SizedBox(height: 24),
            Text(
              'Part 3: Conversations',
              style: GoogleFonts.inter(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '39 câu hỏi • Hội thoại',
              style: GoogleFonts.inter(fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 32),
            const Padding(
              padding: EdgeInsets.all(24.0),
              child: Text(
                'Màn hình này sẽ được phát triển tương tự Part 1 & 2\nvới format hội thoại giữa 2-3 người',
                textAlign: TextAlign.center,
              ),
            ),
            ElevatedButton(
              onPressed: () => context.pop(),
              child: const Text('Quay lại'),
            ),
          ],
        ),
      ),
    );
  }
}