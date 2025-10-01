import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

class ListeningPart4Screen extends StatefulWidget {
  final int timeLimit;

  const ListeningPart4Screen({super.key, this.timeLimit = 0});

  @override
  State<ListeningPart4Screen> createState() => _ListeningPart4ScreenState();
}

class _ListeningPart4ScreenState extends State<ListeningPart4Screen> {
  int currentQuestion = 1;
  final int totalQuestions = 30;
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Part 4: Talks'),
        backgroundColor: const Color(0xFFF44336),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.campaign, size: 80, color: Color(0xFFF44336)),
            const SizedBox(height: 24),
            Text(
              'Part 4: Talks',
              style: GoogleFonts.inter(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '30 câu hỏi • Bài nói ngắn',
              style: GoogleFonts.inter(fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 32),
            const Padding(
              padding: EdgeInsets.all(24.0),
              child: Text(
                'Màn hình này sẽ được phát triển tương tự Part 1 & 2\nvới format bài nói của 1 người',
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