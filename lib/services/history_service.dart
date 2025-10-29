import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HistoryService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Lưu lịch sử luyện tập (CÓ DATA ĐỂ XEM LẠI)
  static Future<String?> savePracticeHistory({
    required String title,
    required int score,
    required int total,
    String? partName,
    Map<String, dynamic>? detailData, // ✅ THÊM PARAMETER MỚI
  }) async {
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) {
        print('⚠️ User not logged in');
        return null;
      }

      final docRef = await _firestore
          .collection('users')
          .doc(userId)
          .collection('practice_history')
          .add({
        'title': title,
        'score': score,
        'total': total,
        'accuracy': total > 0 ? ((score / total) * 100).round() : 0,
        'partName': partName,
        'timestamp': FieldValue.serverTimestamp(),
        'createdAt': DateTime.now().toIso8601String(),
        // ✅ LƯU DATA CHI TIẾT
        if (detailData != null) 'detailData': detailData,
      });

      print('✅ Practice history saved: ${docRef.id}');
      return docRef.id; // Return ID để dùng sau
    } catch (e) {
      print('❌ Error saving practice history: $e');
      return null;
    }
  }

  /// Lấy lịch sử luyện tập (Stream)
  static Stream<List<Map<String, dynamic>>> streamPracticeHistory() {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      return Stream.value([]);
    }

    return _firestore
        .collection('users')
        .doc(userId)
        .collection('practice_history')
        .orderBy('timestamp', descending: true)
        .limit(100)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          'title': data['title'] ?? 'Practice',
          'score': data['score'] ?? 0,
          'total': data['total'] ?? 0,
          'accuracy': data['accuracy'] ?? 0,
          'partName': data['partName'],
          'timestamp': (data['timestamp'] as Timestamp?)?.toDate() ?? 
                       DateTime.parse(data['createdAt'] ?? DateTime.now().toIso8601String()),
          'detailData': data['detailData'], // ✅ LẤY DATA CHI TIẾT
        };
      }).toList();
    });
  }

  /// Lấy chi tiết một bản ghi history
  static Future<Map<String, dynamic>?> getHistoryDetail(String historyId) async {
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) return null;

      final doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('practice_history')
          .doc(historyId)
          .get();

      if (!doc.exists) return null;

      final data = doc.data()!;
      return {
        'id': doc.id,
        ...data,
        'timestamp': (data['timestamp'] as Timestamp?)?.toDate(),
      };
    } catch (e) {
      print('❌ Error getting history detail: $e');
      return null;
    }
  }

  /// Xóa một bản ghi
  static Future<void> deleteHistory(String historyId) async {
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) return;

      await _firestore
          .collection('users')
          .doc(userId)
          .collection('practice_history')
          .doc(historyId)
          .delete();

      print('✅ History deleted');
    } catch (e) {
      print('❌ Error deleting history: $e');
    }
  }

  /// Xóa toàn bộ lịch sử
  static Future<void> clearAllHistory() async {
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) return;

      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('practice_history')
          .get();

      final batch = _firestore.batch();
      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
      print('✅ All history cleared');
    } catch (e) {
      print('❌ Error clearing history: $e');
    }
  }
}