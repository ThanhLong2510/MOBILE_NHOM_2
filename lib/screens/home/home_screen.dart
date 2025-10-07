import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../config/colors.dart';
import 'widgets/welcome_banner.dart';
import 'widgets/progress_overview.dart';
import 'widgets/part_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // App Bar
            SliverAppBar(
              expandedHeight: 120,
              floating: false,
              pinned: true,
              backgroundColor: AppColors.primary,
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  'TOEIC Learning',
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
              ],
            ),
            
            // Content
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Welcome Banner
                    const WelcomeBanner(),
                    
                    const SizedBox(height: 20),
                    
                    // Progress Overview
                    const ProgressOverview(),
                    
                    const SizedBox(height: 24),
                    
                    // Section Title
                    Text(
                      'Listening Practice',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    
                    const SizedBox(height: 12),
                    
                    // Part Cards - Listening
                    PartCard(
                      partNumber: 1,
                      partName: 'Photographs',
                      totalQuestions: 6,
                      completedQuestions: 4,
                      color: AppColors.part1,
                      icon: Icons.photo_camera_rounded,
                      onTap: () => context.push('/listening/part1/timer'),
                    ),
                    
                    const SizedBox(height: 12),
                    
                    PartCard(
                      partNumber: 2,
                      partName: 'Question-Response',
                      totalQuestions: 25,
                      completedQuestions: 20,
                      color: AppColors.part2,
                      icon: Icons.question_answer_rounded,
                      onTap: () => context.push('/listening/part2/timer'),
                    ),
                    
                    const SizedBox(height: 12),
                    
                    PartCard(
                      partNumber: 3,
                      partName: 'Conversations',
                      totalQuestions: 39,
                      completedQuestions: 0,
                      color: AppColors.part3,
                      icon: Icons.people_rounded,
                      onTap: () => context.push('/listening/part3/timer'),
                    ),
                    
                    const SizedBox(height: 12),
                    
                    PartCard(
                      partNumber: 4,
                      partName: 'Talks',
                      totalQuestions: 30,
                      completedQuestions: 0,
                      color: AppColors.part4,
                      icon: Icons.mic_rounded,
                      onTap: () => context.push('/listening/part4/timer'),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Quick Actions
                    _buildQuickActions(context),
                    
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                context,
                icon: Icons.shuffle_rounded,
                label: 'Random',
                color: AppColors.secondary,
                onTap: () {},
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionButton(
                context,
                icon: Icons.bookmark_rounded,
                label: 'Bookmarks',
                color: AppColors.warning,
                onTap: () {},
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}