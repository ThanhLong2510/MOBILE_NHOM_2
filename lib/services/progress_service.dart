import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProgressService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Lấy user progress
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
  
  // Đánh dấu topic đã hoàn thành
  static Future<void> markTopicComplete(String topicId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    
    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('progress')
        .doc('roadmap')
        .set({
      topicId: {
        'completed': true,
        'completedAt': FieldValue.serverTimestamp(),
      }
    }, SetOptions(merge: true));
  }
  
  // Kiểm tra topic đã hoàn thành chưa
  static Future<bool> isTopicCompleted(String topicId) async {
    final progress = await getUserProgress();
    return progress[topicId]?['completed'] ?? false;
  }
  
  // Lấy số lượng topic đã hoàn thành trong module
  static Future<int> getModuleCompletedCount(List<String> topicIds) async {
    final progress = await getUserProgress();
    int count = 0;
    
    for (var topicId in topicIds) {
      if (progress[topicId]?['completed'] == true) {
        count++;
      }
    }
    
    return count;
  }
}