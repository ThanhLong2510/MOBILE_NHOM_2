import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import '../../config/colors.dart';
import '../home/widgets/welcome_banner.dart';

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key});

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  String selectedCategory = 'Listening'; // 🔹 Mặc định tab Listening

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // 🔹 AppBar
            SliverAppBar(
              expandedHeight: 120,
              floating: false,
              pinned: true,
              backgroundColor: AppColors.primary,
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  'Practice',
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: AppColors.primaryGradient,
                    ),
                  ),
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined),
                  onPressed: () {},
                ),
                // 🔹 Nút “Hub” theo tab hiện tại
                IconButton(
                  icon: const Icon(Icons.menu_book_outlined),
                  tooltip: 'Go to Hub',
                  onPressed: () {
                    if (selectedCategory == 'Listening') {
                      context.push('/listening_hub_screen');
                    } else {
                      context.push('/reading-practice');
                    }
                  },
                ),
              ],
            ),

            // 🔹 Nội dung chính
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const WelcomeBanner(),
                    const SizedBox(height: 16),

                    // 🔹 Thanh filter
                    Center(
                      child: Wrap(
                        spacing: 8,
                        children: ['Listening', 'Reading'].map((e) {
                          final selected = selectedCategory == e;
                          return ChoiceChip(
                            label: Text(e),
                            labelStyle: GoogleFonts.inter(
                              color: selected
                                  ? Colors.white
                                  : AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                            selected: selected,
                            selectedColor: AppColors.primary,
                            backgroundColor: Colors.grey.shade200,
                            onSelected: (_) {
                              setState(() => selectedCategory = e);
                            },
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 🔹 Hiển thị danh sách tùy tab
                    if (selectedCategory == 'Listening') _listeningList(context),
                    if (selectedCategory == 'Reading') _readingList(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- LISTENING ----------------
  Widget _listeningList(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(
          context,
          title: 'Listening Practice',
          actionLabel: 'More modes',
          onAction: () => context.push('/listening-hub'),
        ),
        const SizedBox(height: 12),

        _partTile(
          context,
          title: 'Part 1 · Photographs',
          icon: Icons.photo_camera_rounded,
          color: AppColors.part1,
          onTap: () => context.push('/listening/part1/timer'),
        ),
        const SizedBox(height: 12),

        _partTile(
          context,
          title: 'Part 2 · Question-Response',
          icon: Icons.question_answer_rounded,
          color: AppColors.part2,
          onTap: () => context.push('/listening/part2/timer'),
        ),
        const SizedBox(height: 12),

        _partTile(
          context,
          title: 'Part 3 · Conversations',
          icon: Icons.people_rounded,
          color: AppColors.part3,
          onTap: () => context.push('/listening/part3/timer'),
        ),
        const SizedBox(height: 12),

        _partTile(
          context,
          title: 'Part 4 · Talks',
          icon: Icons.mic_rounded,
          color: AppColors.part4,
          onTap: () => context.push('/listening/part4/timer'),
        ),
      ],
    );
  }

  // ---------------- READING ----------------
  Widget _readingList(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(
          context,
          title: 'Reading Practice',
          actionLabel: 'See all',
          onAction: () => context.push('/reading'),
        ),
        const SizedBox(height: 12),

        _partTile(
          context,
          title: 'Part 5 · Incomplete Sentences',
          icon: Icons.menu_book_rounded,
          color: const Color(0xFF4CAF50),
          onTap: () => context.push('/reading/part5/timer'),
        ),
        const SizedBox(height: 12),

        _partTile(
          context,
          title: 'Part 6 · Text Completion',
          icon: Icons.menu_book_rounded,
          color: const Color(0xFF2196F3),
          onTap: () => context.push('/reading/part6/timer'),
        ),
        const SizedBox(height: 12),

        _partTile(
          context,
          title: 'Part 7 · Reading Comprehension',
          icon: Icons.menu_book_rounded,
          color: const Color(0xFF9C27B0),
          onTap: () => context.push('/reading/part7/timer'),
        ),
      ],
    );
  }

  // ---------------- HELPERS ----------------
  static Widget _sectionHeader(
    BuildContext context, {
    required String title,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(onPressed: onAction, child: Text(actionLabel)),
      ],
    );
  }

  static Widget _partTile(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(.12),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: GoogleFonts.inter(fontWeight: FontWeight.w700),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
