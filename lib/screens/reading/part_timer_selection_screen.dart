import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
class PartTimerSelectionScreen extends StatefulWidget {
  final int partNumber;
  final String partTitle;
  final Color partColor;
  final String nextRoute;

  const PartTimerSelectionScreen({
    super.key,
    required this.partNumber,
    required this.partTitle,
    required this.partColor,
    required this.nextRoute,
  });

  @override
  State<PartTimerSelectionScreen> createState() => _PartTimerSelectionScreenState();
}

class _PartTimerSelectionScreenState extends State<PartTimerSelectionScreen> {
  int? selectedMinutes;

  @override
  Widget build(BuildContext context) {
    final timeOptions = [
      {'label': '5 phút', 'minutes': 5, 'icon': Icons.speed},
      {'label': '10 phút', 'minutes': 10, 'icon': Icons.timer},
      {'label': '15 phút', 'minutes': 15, 'icon': Icons.timer_outlined},
      {'label': '30 phút', 'minutes': 30, 'icon': Icons.watch_later},
      {'label': '1 giờ', 'minutes': 60, 'icon': Icons.hourglass_bottom},
      {'label': 'Không giới hạn', 'minutes': 0, 'icon': Icons.all_inclusive},
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.partTitle),
        backgroundColor: widget.partColor,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              widget.partColor.withOpacity(0.1),
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Card(
                        elevation: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.timer, color: widget.partColor, size: 32),
                                  const SizedBox(width: 12),
                                  Text(
                                    'Chọn thời gian làm bài',
                                    style: GoogleFonts.inter(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: widget.partColor,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Chọn thời gian phù hợp với mục tiêu luyện tập của bạn',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Expanded(
                        child: ListView.builder(
                          itemCount: timeOptions.length,
                          itemBuilder: (context, index) {
                            final option = timeOptions[index];
                            final minutes = option['minutes'] as int;
                            final isSelected = selectedMinutes == minutes;
                            
                            return _buildTimeOption(
                              option['label'] as String,
                              minutes,
                              option['icon'] as IconData,
                              isSelected,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Button bắt đầu
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: selectedMinutes != null
                          ? () {
                              context.go('${widget.nextRoute}?timeLimit=$selectedMinutes');
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: widget.partColor,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.grey[300],
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            selectedMinutes != null ? Icons.play_arrow : Icons.timer,
                            size: 24,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            selectedMinutes != null ? 'Bắt đầu làm bài' : 'Chọn thời gian',
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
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

  Widget _buildTimeOption(String label, int minutes, IconData icon, bool isSelected) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Card(
        elevation: isSelected ? 6 : 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isSelected ? widget.partColor : Colors.transparent,
            width: 2,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            setState(() {
              selectedMinutes = minutes;
            });
          },
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: isSelected ? widget.partColor.withOpacity(0.1) : null,
            ),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: isSelected ? widget.partColor : Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    size: 24,
                    color: isSelected ? Colors.white : Colors.grey[600],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                          color: isSelected ? widget.partColor : Colors.grey[800],
                        ),
                      ),
                      if (minutes > 0) ...[
                        const SizedBox(height: 4),
                        Text(
                          minutes >= 60 ? '${minutes ~/ 60} giờ' : '${minutes} phút',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: isSelected ? widget.partColor : Colors.grey[600],
                          ),
                        ),
                      ] else ...[
                        const SizedBox(height: 4),
                        Text(
                          'Làm bài không giới hạn thời gian',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: isSelected ? widget.partColor : Colors.grey[600],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (isSelected) ...[
                  Icon(Icons.check_circle, color: widget.partColor, size: 24),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}