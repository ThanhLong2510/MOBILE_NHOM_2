import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/stats_model.dart';

class StatsService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Lấy thống kê tổng quan của user
  static Future<UserStats> getUserStats() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception('No user logged in');
      }

      print('📊 Fetching stats for user: ${user.uid}');

      // Lấy tất cả lịch sử luyện tập
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('practice_history')
          .orderBy('timestamp', descending: true)
          .get();

      if (snapshot.docs.isEmpty) {
        print('⚠️ No practice history found');
        return UserStats(
          totalTests: 0,
          averageAccuracy: 0,
          highestScore: 0,
          lastPracticeDate: null,
          currentStreak: 0,
          partStats: {},
        );
      }

      print('✅ Found ${snapshot.docs.length} practice records');

      // Tính toán thống kê
      int totalTests = snapshot.docs.length;
      int totalAccuracy = 0;
      int highestScore = 0;
      DateTime? lastPracticeDate;
      Map<String, List<TestRecord>> partRecords = {};

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final accuracy = data['accuracy'] as int? ?? 0;
        final score = data['score'] as int? ?? 0;
        final total = data['total'] as int? ?? 1;
        final partName = data['partName'] as String? ?? 'Unknown';
        final timestamp = (data['timestamp'] as Timestamp?)?.toDate();

        totalAccuracy += accuracy;

        if (accuracy > highestScore) {
          highestScore = accuracy;
        }

        if (lastPracticeDate == null && timestamp != null) {
          lastPracticeDate = timestamp;
        }

        // Nhóm theo part
        if (!partRecords.containsKey(partName)) {
          partRecords[partName] = [];
        }

        if (timestamp != null) {
          partRecords[partName]!.add(TestRecord(
            date: timestamp,
            accuracy: accuracy,
            score: score,
            total: total,
          ));
        }
      }

      // Tính average accuracy
      double averageAccuracy = totalTests > 0 ? totalAccuracy / totalTests : 0;

      // Tính streak
      int currentStreak = _calculateStreak(
        snapshot.docs.map((doc) {
          final data = doc.data();
          return (data['timestamp'] as Timestamp?)?.toDate();
        }).whereType<DateTime>().toList(),
      );

      // Tạo part stats
      Map<String, PartStats> partStats = {};
      partRecords.forEach((partName, records) {
        double partAvgAccuracy = records.isNotEmpty
            ? records.map((r) => r.accuracy).reduce((a, b) => a + b) / records.length
            : 0;

        partStats[partName] = PartStats(
          partName: partName,
          testsCount: records.length,
          averageAccuracy: partAvgAccuracy,
          recentTests: records.take(10).toList(), // 10 bài gần nhất
        );
      });

      print('✅ Stats calculated successfully');
      print('📊 Total tests: $totalTests');
      print('📊 Average accuracy: ${averageAccuracy.toStringAsFixed(1)}%');
      print('📊 Current streak: $currentStreak days');

      return UserStats(
        totalTests: totalTests,
        averageAccuracy: averageAccuracy,
        highestScore: highestScore,
        lastPracticeDate: lastPracticeDate,
        currentStreak: currentStreak,
        partStats: partStats,
      );
    } catch (e, stackTrace) {
      print('❌ Error fetching stats: $e');
      print('❌ StackTrace: $stackTrace');
      rethrow;
    }
  }

  /// Tính số ngày liên tiếp luyện tập
  static int _calculateStreak(List<DateTime> dates) {
    if (dates.isEmpty) return 0;

    // Sắp xếp dates giảm dần (mới nhất trước)
    dates.sort((a, b) => b.compareTo(a));

    int streak = 0;
    DateTime today = DateTime.now();
    DateTime checkDate = DateTime(today.year, today.month, today.day);

    for (var date in dates) {
      DateTime practiceDate = DateTime(date.year, date.month, date.day);

      // Nếu ngày luyện tập = ngày check → tăng streak
      if (practiceDate.isAtSameMomentAs(checkDate)) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      }
      // Nếu ngày luyện tập < ngày check - 1 → break (không liên tiếp)
      else if (practiceDate.isBefore(checkDate.subtract(const Duration(days: 1)))) {
        break;
      }
    }

    return streak;
  }

  /// Stream để lắng nghe thay đổi real-time
  static Stream<UserStats> streamUserStats() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return Stream.value(UserStats(
        totalTests: 0,
        averageAccuracy: 0,
        highestScore: 0,
        lastPracticeDate: null,
        currentStreak: 0,
        partStats: {},
      ));
    }

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('practice_history')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .asyncMap((_) => getUserStats());
  }
}