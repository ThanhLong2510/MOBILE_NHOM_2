import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ReadingPracticeScreen extends StatelessWidget {
  const ReadingPracticeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
        title: const Text('Luyện tập Đọc'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildPartCard(context, 5, 'Part 5: Incomplete Sentences', Colors.green),
          _buildPartCard(context, 6, 'Part 6: Text Completion', Colors.blue),
          _buildPartCard(context, 7, 'Part 7: Reading Comprehension', Colors.purple),
        ],
      ),
    );
  }

  Widget _buildPartCard(BuildContext context, int part, String title, Color color) {
    return Card(
      color: color.withOpacity(0.1),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        title: Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () {
          print('DEBUG: Navigating to part $part using GoRouter');
          context.go('/reading/part/$part');
        },
      ),
    );
  }
}