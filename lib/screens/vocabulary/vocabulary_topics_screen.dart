import 'package:flutter/material.dart';
import 'vocabulary_list_screen.dart';
import '../../services/vocabulary_service.dart';

class VocabularyTopicsScreen extends StatelessWidget {
  const VocabularyTopicsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Lấy số lượng từ cho mỗi topic
    final wordCounts = VocabularyService.getAllTopicCounts();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Từ vựng theo chủ đề',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.orange,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.orange.shade400, Colors.orange.shade600],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.bookmark_added, color: Colors.white, size: 40),
                const SizedBox(height: 10),
                const Text(
                  'Từ vựng TOEIC',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Học từ vựng theo các chủ đề phổ biến trong TOEIC',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          // Topics
          _buildTopicCard(
            context: context,
            topicId: 'office',
            title: 'Văn phòng',
            subtitle: 'Office vocabulary',
            icon: Icons.business,
            color: Colors.blue,
            wordCount: wordCounts['office'] ?? 0,
          ),

          _buildTopicCard(
            context: context,
            topicId: 'business',
            title: 'Kinh doanh',
            subtitle: 'Business vocabulary',
            icon: Icons.trending_up,
            color: Colors.green,
            wordCount: wordCounts['business'] ?? 0,
          ),

          _buildTopicCard(
            context: context,
            topicId: 'travel',
            title: 'Du lịch',
            subtitle: 'Travel vocabulary',
            icon: Icons.flight,
            color: Colors.purple,
            wordCount: wordCounts['travel'] ?? 0,
          ),

          _buildTopicCard(
            context: context,
            topicId: 'finance',
            title: 'Tài chính',
            subtitle: 'Finance vocabulary',
            icon: Icons.account_balance,
            color: Colors.teal,
            wordCount: wordCounts['finance'] ?? 0,
          ),

          _buildTopicCard(
            context: context,
            topicId: 'marketing',
            title: 'Marketing',
            subtitle: 'Marketing vocabulary',
            icon: Icons.campaign,
            color: Colors.orange,
            wordCount: wordCounts['marketing'] ?? 0,
          ),

          _buildTopicCard(
            context: context,
            topicId: 'hr',
            title: 'Nhân sự',
            subtitle: 'HR vocabulary',
            icon: Icons.people,
            color: Colors.indigo,
            wordCount: wordCounts['hr'] ?? 0,
          ),
        ],
      ),
    );
  }

  Widget _buildTopicCard({
    required BuildContext context,
    required String topicId,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required int wordCount,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        elevation: 2,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => VocabularyListScreen(
                  topicId: topicId,
                  topicTitle: title,
                  topicColor: color,
                ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(15),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 30, color: color),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 6),
                      // Hiển thị số từ
                      Row(
                        children: [
                          Icon(Icons.book, size: 16, color: Colors.grey[500]),
                          const SizedBox(width: 4),
                          Text(
                            '$wordCount từ vựng',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_ios, size: 18, color: Colors.grey[400]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}