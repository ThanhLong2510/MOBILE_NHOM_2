import '../models/roadmap_model.dart';

class RoadmapData {
  static List<RoadmapLevel> getAllRoadmaps() {
    return [
      // Roadmap 0-600
      RoadmapLevel(
        id: 'beginner',
        title: 'Beginner (0 → 600)',
        description: 'Dành cho người mới bắt đầu, xây dựng nền tảng cơ bản',
        targetScoreMin: 0,
        targetScoreMax: 600,
        color: '#4CAF50',
        icon: '🌱',
        modules: [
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
              RoadmapTopic(
                id: 'basic_practice',
                title: 'Bài tập tổng hợp', // ✅ Bài cuối Module 1
                type: 'practice',
                contentId: 'p001',
              ),
            ],
          ),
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
          RoadmapModule(
            id: 'part5_basic',
            title: 'Module 3: Part 5 - Cơ bản',
            description: 'Làm quen với Part 5',
            topics: [
              RoadmapTopic(
                id: 'part5_intro',
                title: 'Giới thiệu Part 5',
                type: 'grammar',
                contentId: 'g005',
              ),
              RoadmapTopic(
                id: 'part5_verbs',
                title: 'Các dạng động từ',
                type: 'grammar',
                contentId: 'g006',
              ),
              RoadmapTopic(
                id: 'part5_practice_1',
                title: 'Luyện tập Part 5 - Set 1', // ✅ Bài cuối Module 3
                type: 'practice',
                contentId: 'p5_test_1',
              ),
            ],
          ),
        ],
      ),

      // Roadmap 600-700+ (giữ nguyên)
      RoadmapLevel(
        id: 'intermediate',
        title: 'Intermediate (600 → 700+)',
        description: 'Nâng cao kiến thức và kỹ năng làm bài',
        targetScoreMin: 600,
        targetScoreMax: 700,
        color: '#2196F3',
        icon: '📚',
        modules: [
          RoadmapModule(
            id: 'advanced_grammar',
            title: 'Module 1: Ngữ pháp nâng cao',
            description: 'Các cấu trúc phức tạp thường gặp',
            topics: [
              RoadmapTopic(
                id: 'conditionals',
                title: 'Câu điều kiện',
                type: 'grammar',
                contentId: 'g007',
              ),
              RoadmapTopic(
                id: 'passive_voice',
                title: 'Câu bị động',
                type: 'grammar',
                contentId: 'g008',
              ),
              RoadmapTopic(
                id: 'relative_clauses',
                title: 'Mệnh đề quan hệ',
                type: 'grammar',
                contentId: 'g009',
              ),
              RoadmapTopic(
                id: 'advanced_practice',
                title: 'Bài tập nâng cao',
                type: 'practice',
                contentId: 'p002',
              ),
            ],
          ),
          RoadmapModule(
            id: 'advanced_vocabulary',
            title: 'Module 2: Từ vựng nâng cao',
            description: 'Từ vựng chuyên ngành',
            topics: [
              RoadmapTopic(
                id: 'finance_vocab',
                title: 'Từ vựng tài chính',
                type: 'vocabulary',
                contentId: 'v004',
              ),
              RoadmapTopic(
                id: 'marketing_vocab',
                title: 'Từ vựng marketing',
                type: 'vocabulary',
                contentId: 'v005',
              ),
              RoadmapTopic(
                id: 'hr_vocab',
                title: 'Từ vựng nhân sự',
                type: 'vocabulary',
                contentId: 'v006',
              ),
            ],
          ),
          RoadmapModule(
            id: 'part6_7',
            title: 'Module 3: Part 6 & 7 - Chiến lược',
            description: 'Kỹ năng đọc hiểu nâng cao',
            topics: [
              RoadmapTopic(
                id: 'part6_strategy',
                title: 'Chiến lược Part 6',
                type: 'grammar',
                contentId: 'g010',
              ),
              RoadmapTopic(
                id: 'part7_strategy',
                title: 'Chiến lược Part 7',
                type: 'grammar',
                contentId: 'g011',
              ),
              RoadmapTopic(
                id: 'part6_practice',
                title: 'Luyện tập Part 6',
                type: 'practice',
                contentId: 'p6_test_1',
              ),
              RoadmapTopic(
                id: 'part7_practice',
                title: 'Luyện tập Part 7',
                type: 'practice',
                contentId: 'p7_test_1',
              ),
            ],
          ),
        ],
      ),

      // Roadmap 700+ (giữ nguyên)
      RoadmapLevel(
        id: 'advanced',
        title: 'Advanced (700+)',
        description: 'Hoàn thiện kỹ năng, hướng tới 900+',
        targetScoreMin: 700,
        targetScoreMax: 990,
        color: '#FF9800',
        icon: '🏆',
        modules: [
          RoadmapModule(
            id: 'mastery_grammar',
            title: 'Module 1: Ngữ pháp chuyên sâu',
            description: 'Các điểm ngữ pháp khó',
            topics: [
              RoadmapTopic(
                id: 'advanced_conditionals',
                title: 'Câu điều kiện phức tạp',
                type: 'grammar',
                contentId: 'g012',
              ),
              RoadmapTopic(
                id: 'inversion',
                title: 'Đảo ngữ',
                type: 'grammar',
                contentId: 'g013',
              ),
              RoadmapTopic(
                id: 'subjunctive',
                title: 'Câu giả định',
                type: 'grammar',
                contentId: 'g014',
              ),
            ],
          ),
          RoadmapModule(
            id: 'speed_accuracy',
            title: 'Module 2: Tốc độ & Độ chính xác',
            description: 'Luyện tập thời gian thực',
            topics: [
              RoadmapTopic(
                id: 'speed_reading',
                title: 'Đọc nhanh',
                type: 'practice',
                contentId: 'p003',
              ),
              RoadmapTopic(
                id: 'full_test_1',
                title: 'Full Test 1',
                type: 'practice',
                contentId: 'full_01',
              ),
              RoadmapTopic(
                id: 'full_test_2',
                title: 'Full Test 2',
                type: 'practice',
                contentId: 'full_02',
              ),
            ],
          ),
        ],
      ),
    ];
  }
}