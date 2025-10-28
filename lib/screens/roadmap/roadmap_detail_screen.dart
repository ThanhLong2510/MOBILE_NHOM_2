import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../config/colors.dart';
import '../../data/roadmap_data.dart';
import '../../models/roadmap_model.dart';
import '../../services/progress_service.dart';
import '../lesson/lesson_detail_screen.dart';

class RoadmapDetailScreen extends StatefulWidget {
  final String roadmapId;

  const RoadmapDetailScreen({super.key, required this.roadmapId});

  @override
  State<RoadmapDetailScreen> createState() => _RoadmapDetailScreenState();
}

class _RoadmapDetailScreenState extends State<RoadmapDetailScreen> {
  Map<String, dynamic> _progress = {};
  bool _isLoading = true;
  late RoadmapLevel _roadmap;

  @override
  void initState() {
    super.initState();
    _roadmap = RoadmapData.getAllRoadmaps()
        .firstWhere((r) => r.id == widget.roadmapId);
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    setState(() => _isLoading = true);
    final progress = await ProgressService.getUserProgress();
    
    // ✅ Debug
    print('📊 Full Progress: $progress');
    
    if (mounted) {
      setState(() {
        _progress = progress;
        _isLoading = false;
      });
    }
  }

  Color _hexToColor(String hex) {
    hex = hex.replaceAll('#', '');
    return Color(int.parse('FF$hex', radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    final color = _hexToColor(_roadmap.color);

    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(_roadmap.title),
          backgroundColor: color,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: color,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                _roadmap.title,
                style: GoogleFonts.inter(fontWeight: FontWeight.bold),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withOpacity(0.7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: Text(
                    _roadmap.icon,
                    style: const TextStyle(fontSize: 80),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _roadmap.description,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ..._roadmap.modules.asMap().entries.map((entry) {
                    final index = entry.key;
                    final module = entry.value;
                    return _buildModuleCard(
                      context,
                      module,
                      index + 1,
                      color,
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModuleCard(
    BuildContext context,
    RoadmapModule module,
    int moduleNumber,
    Color color,
  ) {
    // ✅ Tính progress với dấu chấm
    int completedTopics = 0;
    
    for (var topic in module.topics) {
      // Dùng dấu chấm giống Firebase
      final key = '${widget.roadmapId}.${module.id}.${topic.id}';
      final topicData = _progress[key] as Map<String, dynamic>?;
      
      // ✅ Debug
      print('🔑 Checking key: $key → $topicData');
      
      if (topicData?['completed'] == true) {
        completedTopics++;
      }
    }
    
    final totalTopics = module.topics.length;
    final progress = totalTopics > 0 ? completedTopics / totalTopics : 0.0;
    
    // ✅ Debug
    print('📈 Module ${module.id}: $completedTopics/$totalTopics');

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '$moduleNumber',
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        module.title,
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        module.description,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Progress
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Progress',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      '$completedTopics/$totalTopics',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: color.withOpacity(0.2),
                    valueColor: AlwaysStoppedAnimation(color),
                    minHeight: 8,
                  ),
                ),
              ],
            ),
          ),

          // Topics
          ...module.topics.map((topic) => _buildTopicTile(
            context,
            topic,
            color,
            module.id,
          )),

          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildTopicTile(
    BuildContext context,
    RoadmapTopic topic,
    Color color,
    String moduleId,
  ) {
    // ✅ Dùng dấu chấm
    final key = '${widget.roadmapId}.$moduleId.${topic.id}';
    final topicData = _progress[key] as Map<String, dynamic>?;
    
    final isCompleted = topicData?['completed'] == true;
    final score = topicData?['score'] as int?;
    
    IconData icon;
    switch (topic.type) {
      case 'grammar':
        icon = Icons.menu_book;
        break;
      case 'vocabulary':
        icon = Icons.translate;
        break;
      case 'practice':
        icon = Icons.edit_note;
        break;
      default:
        icon = Icons.circle;
    }

    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isCompleted
              ? color.withOpacity(0.2)
              : Colors.grey.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(
          isCompleted ? Icons.check_circle : icon,
          color: isCompleted ? color : Colors.grey,
          size: 20,
        ),
      ),
      title: Text(
        topic.title,
        style: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: isCompleted
              ? AppColors.textSecondary
              : AppColors.textPrimary,
          decoration: isCompleted
              ? TextDecoration.lineThrough
              : TextDecoration.none,
        ),
      ),
      subtitle: score != null
          ? Text(
              'Score: $score%',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: color,
                fontWeight: FontWeight.w600,
              ),
            )
          : null,
      trailing: const Icon(
        Icons.chevron_right,
        color: Colors.grey,
      ),
      onTap: () async {
        if (topic.contentId != null) {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => LessonDetailScreen(
                lessonId: topic.contentId!,
                topicId: topic.id,
                roadmapId: widget.roadmapId,
                moduleId: moduleId,
              ),
            ),
          );
          
          if (result == true) {
            _loadProgress();
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Nội dung đang được cập nhật')),
          );
        }
      },
    );
  }
}