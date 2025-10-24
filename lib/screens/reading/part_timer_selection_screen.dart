import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class PartTimerSelectionScreen extends StatefulWidget {
  final int part;
  final String testId;

  const PartTimerSelectionScreen({
    super.key,
    required this.part,
    required this.testId,
  });

  @override
  State<PartTimerSelectionScreen> createState() => _PartTimerSelectionScreenState();
}

class _PartTimerSelectionScreenState extends State<PartTimerSelectionScreen> {
  int selectedMinutes = 15;

  void _startPractice() {
    print('DEBUG: Starting test - Part: ${widget.part}, Test: ${widget.testId}, Time: $selectedMinutes');
    print('DEBUG: Navigating to /reading/part/${widget.part}/test?testId=${widget.testId}&timeLimit=$selectedMinutes');
    // SỬ DỤNG context.go() THAY VÌ Navigator.push()
    context.go('/reading/part/${widget.part}/test?testId=${widget.testId}&timeLimit=$selectedMinutes');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/reading/part/${widget.part}'), // Quay lại màn hình chọn đề
        ),
        title: Text('Chọn thời gian cho Part ${widget.part}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Thông tin bài thi',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.book, size: 20, color: Colors.blue),
                        const SizedBox(width: 8),
                        Text(
                          'Part: ${widget.part}',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.quiz, size: 20, color: Colors.green),
                        const SizedBox(width: 8),
                        Text(
                          'Đề thi: ${widget.testId}',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Chọn thời gian làm bài',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(),
                    const SizedBox(height: 8),
                    _buildTimeOption(10, '10 phút', Icons.flash_on),
                    _buildTimeOption(15, '15 phút (Khuyến nghị)', Icons.star),
                    _buildTimeOption(20, '20 phút', Icons.schedule),
                    _buildTimeOption(30, '30 phút', Icons.timer),
                  ],
                ),
              ),
            ),
            const Spacer(),
            ElevatedButton.icon(
              onPressed: _startPractice,
              icon: const Icon(Icons.play_arrow, size: 24),
              label: const Text('Bắt đầu làm bài'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeOption(int minutes, String label, IconData icon) {
    final isSelected = selectedMinutes == minutes;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      color: isSelected ? Colors.blue.withOpacity(0.1) : null,
      child: RadioListTile<int>(
        title: Row(
          children: [
            Icon(icon, size: 20, color: isSelected ? Colors.blue : Colors.grey),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
        value: minutes,
        groupValue: selectedMinutes,
        activeColor: Colors.blue,
        onChanged: (value) {
          setState(() {
            selectedMinutes = value!;
          });
        },
      ),
    );
  }
}