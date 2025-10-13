import 'package:flutter/material.dart';
import '../../../config/colors.dart';

/// Widget hiển thị tiến độ học gọn nhẹ.
/// - Dùng thanh progress ngang thay vì vòng tròn.
/// - Chỉ hiển thị số câu hoàn thành và độ chính xác (%).
class ProgressOverview extends StatelessWidget {
  final int done;      // số câu đã hoàn thành
  final int total;     // tổng số câu
  final double acc;    // tỉ lệ chính xác (0..1)

  const ProgressOverview({
    super.key,
    this.done = 24,
    this.total = 100,
    this.acc = 0.75,
  });

  @override
  Widget build(BuildContext context) {
    final double progress = total > 0 ? (done / total).clamp(0, 1).toDouble() : 0.0;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tiêu đề + phần trăm
            Row(
              children: [
                const Text(
                  'Your Progress',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    '${(progress * 100).round()}%',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Thanh tiến độ
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: Colors.grey.shade200,
                color: AppColors.primary,
              ),
            ),

            const SizedBox(height: 12),

            // Hai chỉ số nhỏ: Questions + Accuracy
            Row(
              children: [
                _metric('Questions', '$done/$total'),
                const SizedBox(width: 20),
                _dot(),
                const SizedBox(width: 20),
                _metric('Accuracy', '${(acc * 100).toStringAsFixed(0)}%'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---- widget phụ nhỏ ----

  Widget _metric(String label, String value) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ],
      );

  Widget _dot() => Container(
        width: 6,
        height: 6,
        decoration: const BoxDecoration(
          color: Colors.black26,
          shape: BoxShape.circle,
        ),
      );
}
