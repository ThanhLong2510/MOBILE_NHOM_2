import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProgressService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Khởi tạo progress cho user mới
  static Future<void> initializeUserProgress(String userId) async {
    final doc = await _firestore
        .collection('users')
        .doc(userId)
        .collection('progress')
        .doc('roadmap')
        .get();
    
    if (!doc.exists) {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('progress')
          .doc('roadmap')
          .set({
        'initialized': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }
  
  // Lấy toàn bộ progress của user
  static Future<Map<String, dynamic>> getUserProgress() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return {};
    
    final doc = await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('progress')
        .doc('roadmap')
        .get();
    
    return doc.data() ?? {};
  }
  
  // ✅ Tạo key với dấu chấm: roadmapId.moduleId.topicId
  static String _createKey(String roadmapId, String moduleId, String topicId) {
    return '$roadmapId.$moduleId.$topicId';
  }
  
  // Đánh dấu topic đã hoàn thành
  static Future<void> markTopicComplete({
    required String topicId,
    required String roadmapId,
    required String moduleId,
    int? score,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    
    // ✅ Dùng dấu chấm
    final key = _createKey(roadmapId, moduleId, topicId);
    
    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('progress')
        .doc('roadmap')
        .set({
      key: {
        'completed': true,
        'completedAt': FieldValue.serverTimestamp(),
        if (score != null) 'score': score,
      }
    }, SetOptions(merge: true));
  }
  
  // Kiểm tra topic đã hoàn thành chưa
  static Future<bool> isTopicCompleted({
    required String topicId,
    required String roadmapId,
    required String moduleId,
  }) async {
    final progress = await getUserProgress();
    final key = _createKey(roadmapId, moduleId, topicId);
    
    final topicData = progress[key] as Map<String, dynamic>?;
    return topicData?['completed'] == true;
  }
  
  // Lấy số lượng topic đã hoàn thành trong module
  static Future<int> getModuleCompletedCount({
    required String roadmapId,
    required String moduleId,
    required List<String> topicIds,
  }) async {
    final progress = await getUserProgress();
    int count = 0;
    
    for (var topicId in topicIds) {
      final key = _createKey(roadmapId, moduleId, topicId);
      final topicData = progress[key] as Map<String, dynamic>?;
      if (topicData?['completed'] == true) {
        count++;
      }
    }
    
    return count;
  }
  
  // Lấy điểm số của topic
  static Future<int?> getTopicScore({
    required String topicId,
    required String roadmapId,
    required String moduleId,
  }) async {
    final progress = await getUserProgress();
    final key = _createKey(roadmapId, moduleId, topicId);
    
    final topicData = progress[key] as Map<String, dynamic>?;
    return topicData?['score'] as int?;
  }
  
  // Stream để theo dõi progress realtime
  static Stream<Map<String, dynamic>> watchUserProgress() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return Stream.value({});
    
    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('progress')
        .doc('roadmap')
        .snapshots()
        .map((doc) => doc.data() ?? {});
  }
}