import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/colors.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Text(
          'TOEIC Learning',
          style: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _MotivationBanner(
            title: 'Xin chào',
            message: 'Tiếp tục hành trình 700+ TOEIC nhé!',
          ),
          const SizedBox(height: 16),

          _ContinueBox(
            text: 'Đang dở: Listening – Part 2 (câu 7/25)',
            onResume: () {
              // TODO: điều hướng thẳng tới bài đang dở (đọc từ storage)
              // context.push('/listening/part2/practice?resume=true');
            },
          ),
          const SizedBox(height: 16),

          _DailyGoalCard(
            done: 12, // TODO: đọc từ storage
            target: 30,
            onEditGoal: () {
              // TODO: mở dialog thay đổi mục tiêu
            },
          ),
          const SizedBox(height: 16),

          Text('Kế hoạch học nhanh', style: GoogleFonts.inter(
            fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          _StudyPlanGrid(items: const [
            ('Mini Test 10p', Icons.timer_outlined),
            ('Shadowing', Icons.record_voice_over_outlined),
            ('Từ vựng 10 từ', Icons.text_fields_outlined),
            ('Nghe 1 đoạn', Icons.headphones_outlined),
          ]),
          const SizedBox(height: 16),

          Text('Từ vựng hôm nay', style: GoogleFonts.inter(
            fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          _VocabToday(words: const [
            ('implement', 'thi hành'),
            ('allocate', 'phân bổ'),
            ('tentative', 'tạm thời'),
            ('supervisor', 'giám sát viên'),
          ]),

          const SizedBox(height: 24),
          _TipCard(text: 'Mẹo Part 2: Ưu tiên nghe WH-word đầu câu để đoán loại câu trả lời.'),
        ],
      ),
    );
  }
}

class _MotivationBanner extends StatelessWidget {
  final String title, message;
  const _MotivationBanner({required this.title, required this.message});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: AppColors.primaryGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: GoogleFonts.inter(
            fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
          const SizedBox(height: 6),
          Text(message, style: GoogleFonts.inter(
            fontSize: 14, fontWeight: FontWeight.w500, color: Colors.white)),
        ],
      ),
    );
  }
}

class _ContinueBox extends StatelessWidget {
  final String text;
  final VoidCallback onResume;
  const _ContinueBox({required this.text, required this.onResume});
  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withOpacity(.1),
          child: Icon(Icons.play_circle_outline, color: AppColors.primary),
        ),
        title: Text(text, style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
        trailing: FilledButton(onPressed: onResume, child: const Text('Tiếp tục')),
      ),
    );
  }
}

class _DailyGoalCard extends StatelessWidget {
  final int done, target;
  final VoidCallback onEditGoal;
  const _DailyGoalCard({required this.done, required this.target, required this.onEditGoal});
  @override
  Widget build(BuildContext context) {
    final v = (target == 0) ? 0.0 : (done / target).clamp(0, 1).toDouble();
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(Icons.flag_outlined, color: AppColors.primary),
            const SizedBox(width: 8),
            Text('Mục tiêu hôm nay: $target câu', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
            const Spacer(),
            TextButton(onPressed: onEditGoal, child: const Text('Chỉnh')),
          ]),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: v),
          const SizedBox(height: 4),
          Text('$done/$target đã hoàn thành', style: GoogleFonts.inter()),
        ]),
      ),
    );
  }
}

class _StudyPlanGrid extends StatelessWidget {
  final List<(String, IconData)> items;
  const _StudyPlanGrid({required this.items});
  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 2.6),
      itemCount: items.length,
      itemBuilder: (_, i) {
        final (title, icon) = items[i];
        return InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceVariant,
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Icon(icon, color: AppColors.textPrimary),
              const SizedBox(width: 8),
              Expanded(child: Text(title, maxLines: 2, style: GoogleFonts.inter(fontWeight: FontWeight.w600))),
            ]),
          ),
        );
      },
    );
  }
}

class _VocabToday extends StatelessWidget {
  final List<(String, String)> words;
  const _VocabToday({required this.words});
  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: words.map((w) {
          final (en, vi) = w;
          return ListTile(
            dense: true,
            leading: const Icon(Icons.circle, size: 8),
            title: Text(en, style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
            subtitle: Text(vi),
            trailing: IconButton(
              icon: const Icon(Icons.volume_up_outlined),
              onPressed: () {/* phát audio từ vựng nếu có */},
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  final String text;
  const _TipCard({required this.text});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Theme.of(context).colorScheme.tertiaryContainer,
      ),
      child: Row(children: [
        const Icon(Icons.lightbulb_outline),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: GoogleFonts.inter())),
      ]),
    );
  }
}
