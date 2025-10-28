import '../models/roadmap_model.dart';

class RoadmapData {
  static List<RoadmapLevel> getAllRoadmaps() {
    return [
      // ==================== BEGINNER ====================
      RoadmapLevel(
        id: 'beginner',
        title: 'Beginner (0 → 600)',
        description: 'Dành cho người mới bắt đầu, xây dựng nền tảng cơ bản',
        icon: '🌱',
        color: '#4CAF50',
        targetScoreMin: 0,
        targetScoreMax: 600,
        modules: [
          // Module 1: Ngữ pháp cơ bản
          RoadmapModule(
            id: 'basic_grammar',
            title: 'Module 1: Ngữ pháp cơ bản',
            description: 'Các thì cơ bản và cấu trúc câu đơn giản',
            topics: [
              RoadmapTopic(
                id: 'present_simple',
                title: 'Thì hiện tại đơn',
                type: 'grammar',
                contentId: 'g001',
              ),
              RoadmapTopic(
                id: 'present_continuous',
                title: 'Thì hiện tại tiếp diễn',
                type: 'grammar',
                contentId: 'g002',
              ),
              RoadmapTopic(
                id: 'past_simple',
                title: 'Thì quá khứ đơn',
                type: 'grammar',
                contentId: 'g003',
              ),
              RoadmapTopic(
                id: 'future_simple',
                title: 'Thì tương lai đơn',
                type: 'grammar',
                contentId: 'g004',
              ),
            ],
          ),

          // Module 2: Từ vựng cơ bản
          RoadmapModule(
            id: 'basic_vocabulary',
            title: 'Module 2: Từ vựng cơ bản',
            description: 'Từ vựng thiết yếu trong TOEIC',
            topics: [
              RoadmapTopic(
                id: 'office_vocab',
                title: 'Từ vựng văn phòng',
                type: 'vocabulary',
                contentId: 'v001',
              ),
              RoadmapTopic(
                id: 'business_vocab',
                title: 'Từ vựng kinh doanh',
                type: 'vocabulary',
                contentId: 'v002',
              ),
              RoadmapTopic(
                id: 'travel_vocab',
                title: 'Từ vựng du lịch',
                type: 'vocabulary',
                contentId: 'v003',
              ),
            ],
          ),
        ],
      ),

      // ==================== ✅ INTERMEDIATE ====================
      RoadmapLevel(
        id: 'intermediate',
        title: 'Intermediate (600 → 700+)',
        description: 'Nâng cao kiến thức và kỹ năng làm bài',
        icon: '📚',
        color: '#2196F3',
        targetScoreMin: 600,
        targetScoreMax: 700,
        modules: [
          // ✅ MODULE 1: NGỮ PHÁP NÂNG CAO
          RoadmapModule(
            id: 'advanced_grammar',
            title: 'Module 1: Ngữ pháp nâng cao',
            description: 'Các cấu trúc phức tạp thường gặp',
            topics: [
              RoadmapTopic(
                id: 'conditionals',
                title: 'Câu điều kiện',
                type: 'grammar',
                contentId: 'g101',
              ),
              RoadmapTopic(
                id: 'passive_voice',
                title: 'Câu bị động',
                type: 'grammar',
                contentId: 'g102',
              ),
              RoadmapTopic(
                id: 'relative_clauses',
                title: 'Mệnh đề quan hệ',
                type: 'grammar',
                contentId: 'g103',
              ),
              RoadmapTopic(
                id: 'advanced_practice',
                title: 'Bài tập nâng cao',
                type: 'practice',
                contentId: 'g104',
              ),
            ],
          ),

          // ✅ MODULE 2: TỪ VỰNG NÂNG CAO (MỚI)
          RoadmapModule(
            id: 'advanced_vocabulary',
            title: 'Module 2: Từ vựng nâng cao',
            description: 'Từ vựng chuyên ngành',
            topics: [
              RoadmapTopic(
                id: 'finance_vocab',
                title: 'Từ vựng tài chính',
                type: 'vocabulary',
                contentId: 'v101',
              ),
              RoadmapTopic(
                id: 'marketing_vocab',
                title: 'Từ vựng marketing',
                type: 'vocabulary',
                contentId: 'v102',
              ),
              RoadmapTopic(
                id: 'hr_vocab',
                title: 'Từ vựng nhân sự',
                type: 'vocabulary',
                contentId: 'v103',
              ),
            ],
          ),
        ],
      ),
    ];
  }
}