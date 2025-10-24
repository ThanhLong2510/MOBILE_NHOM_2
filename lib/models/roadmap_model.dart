class RoadmapLevel {
  final String id;
  final String title;
  final String description;
  final int targetScoreMin;
  final int targetScoreMax;
  final List<RoadmapModule> modules;
  final String color;
  final String icon;

  RoadmapLevel({
    required this.id,
    required this.title,
    required this.description,
    required this.targetScoreMin,
    required this.targetScoreMax,
    required this.modules,
    required this.color,
    required this.icon,
  });
}

class RoadmapModule {
  final String id;
  final String title;
  final String description;
  final List<RoadmapTopic> topics;
  final bool isCompleted;

  RoadmapModule({
    required this.id,
    required this.title,
    required this.description,
    required this.topics,
    this.isCompleted = false,
  });
}

class RoadmapTopic {
  final String id;
  final String title;
  final String type; // 'grammar', 'vocabulary', 'practice'
  final String? contentId; // ID của bài học hoặc bài tập
  final bool isCompleted;

  RoadmapTopic({
    required this.id,
    required this.title,
    required this.type,
    this.contentId,
    this.isCompleted = false,
  });
}