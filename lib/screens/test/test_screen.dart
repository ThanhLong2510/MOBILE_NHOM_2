import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../services/data_service.dart';
import '../../services/firebase_service.dart';

class TestScreen extends StatefulWidget {
  final String testId;
  final String sessionType;

  const TestScreen({
    super.key,
    required this.testId,
    required this.sessionType,
  });

  @override
  State<TestScreen> createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> {
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.sessionType == 'practice_listening' 
        ? const Color(0xFF2196F3)
        : const Color(0xFFFF9800);

    return Scaffold(
      appBar: AppBar(
        title: Text(_getTestTitle()),
        backgroundColor: color,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.construction,
                size: 64,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 24),
              Text(
                'Test Mode - Under Development',
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'Test ID: ${widget.testId}\nSession: ${widget.sessionType}',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Text(
                'Sử dụng Practice mode để luyện tập từng Part',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => context.pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                ),
                child: const Text('Quay lại'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getTestTitle() {
    switch (widget.sessionType) {
      case 'practice_listening':
        return 'Listening Test';
      case 'practice_reading':
        return 'Reading Test';
      case 'full_test':
        return 'Full TOEIC Test';
      default:
        return 'Test';
    }
  }
}