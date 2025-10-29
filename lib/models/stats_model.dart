class UserStats {
  final int totalTests;
  final double averageAccuracy;
  final int highestScore;
  final DateTime? lastPracticeDate;
  final int currentStreak;
  final Map<String, PartStats> partStats;

  UserStats({
    required this.totalTests,
    required this.averageAccuracy,
    required this.highestScore,
    this.lastPracticeDate,
    required this.currentStreak,
    required this.partStats,
  });
}

class PartStats {
  final String partName;
  final int testsCount;
  final double averageAccuracy;
  final List<TestRecord> recentTests;

  PartStats({
    required this.partName,
    required this.testsCount,
    required this.averageAccuracy,
    required this.recentTests,
  });
}

class TestRecord {
  final DateTime date;
  final int accuracy;
  final int score;
  final int total;

  TestRecord({
    required this.date,
    required this.accuracy,
    required this.score,
    required this.total,
  });
}