import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:toeic_practice_app/notebook/notebook_screen.dart';
import '../../config/colors.dart';
import '../roadmap/roadmap_selection_screen.dart';
import '../vocabulary/vocabulary_topics_screen.dart';
import '../flashcard/flashcard_home_screen.dart';
 // ⭐ THÊM IMPORT NÀY

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello! 👋',
                          style: GoogleFonts.inter(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user?.displayName ?? 'Guest',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () => context.push('/profile'),
                      child: CircleAvatar(
                        radius: 25,
                        backgroundColor: AppColors.primary,
                        child: Icon(
                          Icons.person,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                // Roadmap Section
                _buildSectionTitle('Lộ trình học TOEIC'),
                const SizedBox(height: 16),
                _buildFeatureCard(
                  context: context,
                  title: 'Roadmap TOEIC',
                  subtitle: 'Các ngữ pháp cơ bản + xuất hiện\ntrong TOEIC',
                  icon: Icons.map_outlined,
                  iconColor: Colors.white,
                  backgroundColor: Colors.blue,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const RoadmapSelectionScreen(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 32),

                // Vocabulary Section
                _buildSectionTitle('Từ vựng'),
                const SizedBox(height: 16),
                _buildFeatureCard(
                  context: context,
                  title: 'Từ vựng theo chủ đề',
                  subtitle: 'Các màn hình về các chủ đề thường\nra trong TOEIC',
                  icon: Icons.article_outlined,
                  iconColor: Colors.white,
                  backgroundColor: Colors.orange,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const VocabularyTopicsScreen(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 32),

                // Flashcard Section
                _buildSectionTitle('Flashcards'),
                const SizedBox(height: 16),
                _buildFeatureCard(
                  context: context,
                  title: 'Học với Flashcards',
                  subtitle: 'Tạo và học từ vựng theo cách riêng\ncủa bạn',
                  icon: Icons.style,
                  iconColor: Colors.white,
                  backgroundColor: Colors.purple,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const FlashCardHomeScreen(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 32),

                // Notebook Section
                _buildSectionTitle('Sổ Tay'),
                const SizedBox(height: 16),
                _buildFeatureCard(
                  context: context,
                  title: '📝 Sổ Tay',
                  subtitle: 'Ghi chú và lưu trữ thông tin\nquan trọng của bạn',
                  icon: Icons.menu_book,
                  iconColor: Colors.white,
                  backgroundColor: Colors.orange,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const NotebookScreen(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.inter(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildFeatureCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required Color backgroundColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: backgroundColor.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(
                icon,
                size: 35,
                color: iconColor,
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.9),
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: Colors.white.withOpacity(0.8),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
