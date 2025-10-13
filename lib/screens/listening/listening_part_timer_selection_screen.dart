import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'parts/part1_screen.dart';
import 'parts/part2_screen.dart';
class ListeningPartTimerSelectionScreen extends StatefulWidget {
  final int partNumber;
  final String partName;

  const ListeningPartTimerSelectionScreen({
    super.key,
    required this.partNumber,
    required this.partName,
  });

  @override
  State<ListeningPartTimerSelectionScreen> createState() =>
      _ListeningPartTimerSelectionScreenState();
}

class _ListeningPartTimerSelectionScreenState
    extends State<ListeningPartTimerSelectionScreen> {
  int selectedTimeLimit = 0;

  // Thời gian gợi ý cho từng part
  Map<int, List<Map<String, dynamic>>> getTimeLimits() {
    return {
      1: [
        {'minutes': 0, 'label': 'Không giới hạn'},
        {'minutes': 3, 'label': '3 phút', 'isRecommended': true},
        {'minutes': 5, 'label': '5 phút'},
      ],
      2: [
        {'minutes': 0, 'label': 'Không giới hạn'},
        {'minutes': 9, 'label': '9 phút', 'isRecommended': true},
        {'minutes': 12, 'label': '12 phút'},
      ],
      3: [
        {'minutes': 0, 'label': 'Không giới hạn'},
        {'minutes': 17, 'label': '17 phút', 'isRecommended': true},
        {'minutes': 20, 'label': '20 phút'},
      ],
      4: [
        {'minutes': 0, 'label': 'Không giới hạn'},
        {'minutes': 16, 'label': '16 phút', 'isRecommended': true},
        {'minutes': 20, 'label': '20 phút'},
      ],
    };
  }

  Color getPartColor() {
    switch (widget.partNumber) {
      case 1:
        return const Color(0xFF4CAF50);
      case 2:
        return const Color(0xFFFF9800);
      case 3:
        return const Color(0xFF9C27B0);
      case 4:
        return const Color(0xFFF44336);
      default:
        return const Color(0xFF2196F3);
    }
  }

  IconData getPartIcon() {
    switch (widget.partNumber) {
      case 1:
        return Icons.photo_camera;
      case 2:
        return Icons.question_answer;
      case 3:
        return Icons.groups;
      case 4:
        return Icons.campaign;
      default:
        return Icons.headphones;
    }
  }

  @override
  Widget build(BuildContext context) {
    final timeLimits = getTimeLimits()[widget.partNumber] ?? [];
    final partColor = getPartColor();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.partName),
        backgroundColor: partColor,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              partColor.withOpacity(0.1),
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeaderCard(partColor),
                      const SizedBox(height: 24),
                      Text(
                        'Chọn thời gian luyện tập',
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                      const SizedBox(height: 16),
                      ...timeLimits.map((timeLimit) {
                        final minutes = timeLimit['minutes'] as int;
                        final label = timeLimit['label'] as String;
                        final isRecommended = timeLimit['isRecommended'] ?? false;

                        return _buildTimeOption(
                          minutes: minutes,
                          label: label,
                          isRecommended: isRecommended,
                          color: partColor,
                        );
                      }).toList(),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        _startPractice(); // ← Sửa: Gọi không cần parameter
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: partColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                      child: Text(
                        'Bắt đầu luyện tập',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCard(Color partColor) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              partColor.withOpacity(0.1),
              partColor.withOpacity(0.05),
            ],
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: partColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: partColor.withOpacity(0.3),
                    blurRadius: 15,
                    spreadRadius: 3,
                  ),
                ],
              ),
              child: Icon(
                getPartIcon(),
                color: Colors.white,
                size: 35,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              widget.partName,
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: partColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              _getPartDescription(),
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  String _getPartDescription() {
    switch (widget.partNumber) {
      case 1:
        return 'Nghe và chọn câu miêu tả đúng bức ảnh';
      case 2:
        return 'Nghe câu hỏi và chọn câu trả lời phù hợp';
      case 3:
        return 'Nghe đoạn hội thoại và trả lời câu hỏi';
      case 4:
        return 'Nghe bài nói ngắn và trả lời câu hỏi';
      default:
        return '';
    }
  }

  Widget _buildTimeOption({
    required int minutes,
    required String label,
    required bool isRecommended,
    required Color color,
  }) {
    final isSelected = selectedTimeLimit == minutes;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          setState(() {
            selectedTimeLimit = minutes;
          });
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected ? color.withOpacity(0.1) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? color : Colors.grey[300]!,
              width: isSelected ? 2 : 1,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: color.withOpacity(0.2),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ]
                : [],
          ),
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? color : Colors.transparent,
                  border: Border.all(
                    color: isSelected ? color : Colors.grey[400]!,
                    width: 2,
                  ),
                ),
                child: isSelected
                    ? const Icon(
                        Icons.check,
                        size: 16,
                        color: Colors.white,
                      )
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          label,
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: isSelected ? color : Colors.grey[800],
                          ),
                        ),
                        if (isRecommended) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green[50],
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.green[200]!),
                            ),
                            child: Text(
                              'Đề xuất',
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Colors.green[700],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (minutes > 0) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Thời gian thi thực tế của Part ${widget.partNumber}',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ] else ...[
                      const SizedBox(height: 4),
                      Text(
                        'Luyện tập thoải mái, không có áp lực thời gian',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (minutes > 0)
                Icon(
                  Icons.timer,
                  color: isSelected ? color : Colors.grey[400],
                  size: 24,
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ← Sửa: Xóa parameter context và minutes, sử dụng state
  void _startPractice() {
    switch (widget.partNumber) {
      case 1:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => Part1Screen(timeLimit: selectedTimeLimit),
          ),
        );
        break;
      case 2:
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => Part2Screen(timeLimit: selectedTimeLimit),
        ),
      );
      break;
      case 3:
      case 4:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Part ${widget.partNumber} đang được phát triển'),
            backgroundColor: Colors.orange,
          ),
        );
        break;
    }
  }
}