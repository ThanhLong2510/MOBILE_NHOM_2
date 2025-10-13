import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class JsonLoaderService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Load tất cả JSON vào Firestore
  static Future<void> loadJsonDataToFirestore() async {
    try {
      await _loadListeningQuestions();
      await _loadReadingQuestions();
      print('✅ Đã import toàn bộ JSON vào Firestore thành công');
    } catch (e) {
      print('❌ Lỗi khi load JSON vào Firestore: $e');
      rethrow;
    }
  }

  /// Load Listening JSON
  static Future<void> _loadListeningQuestions() async {
    try {
      final jsonString = await rootBundle.loadString('assets/data/listening_questions.json');
      final Map<String, dynamic> jsonData = json.decode(jsonString);

      final testInfo = jsonData['test_info'] as Map<String, dynamic>;
      final questions = jsonData['questions'] as List<dynamic>;

      // ⚙️ Thêm test document
      final testRef = _firestore.collection('tests').doc(testInfo['id']);
      await testRef.set({
        'id': testInfo['id'],
        'name': testInfo['name'],
        'description': testInfo['description'],
        'type': 'listening_practice',
        'source': 'json_import',
        'total_questions': testInfo['total_questions'],
        'duration_minutes': testInfo['duration_minutes'],
        'created_at': FieldValue.serverTimestamp(),
      });

      // ⚙️ Thêm questions
      final batch = _firestore.batch();
      for (var q in questions) {
        final qRef = _firestore.collection('questions').doc('${testInfo['id']}_${q['question_number']}');
        batch.set(qRef, {
          'test_id': testInfo['id'],
          'part': q['part'],
          'question_number': q['question_number'],
          'question_text': q['question_text'] ?? '',
          'passage_text': q['passage_text'],
          'choices': q['choices'],
          'correct_answer_index': q['correct_answer'],
          'explanation': q['explanation'],
          'transcript': q['transcript'],
          'audio_path': q['audio_path'],
          'image_path': q['image_path'],
          'skill_focus': q['skill_focus'],
          'difficulty': _getDifficultyLevel(q['part']),
          'created_at': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();

      print('✅ Loaded ${questions.length} listening questions lên Firestore');
    } catch (e) {
      print('❌ Error loading listening questions: $e');
      rethrow;
    }
  }

  /// Load Reading JSON
  static Future<void> _loadReadingQuestions() async {
    try {
      final jsonString = await rootBundle.loadString('assets/data/reading_questions.json');
      final Map<String, dynamic> jsonData = json.decode(jsonString);

      final testInfo = jsonData['test_info'] as Map<String, dynamic>;
      final questions = jsonData['questions'] as List<dynamic>;

      // ⚙️ Thêm test document
      final testRef = _firestore.collection('tests').doc(testInfo['id']);
      await testRef.set({
        'id': testInfo['id'],
        'name': testInfo['name'],
        'description': testInfo['description'],
        'type': 'reading_practice',
        'source': 'json_import',
        'total_questions': testInfo['total_questions'],
        'duration_minutes': testInfo['duration_minutes'],
        'created_at': FieldValue.serverTimestamp(),
      });

      // ⚙️ Thêm questions
      final batch = _firestore.batch();
      for (var q in questions) {
        final qRef = _firestore.collection('questions').doc('${testInfo['id']}_${q['question_number']}');
        batch.set(qRef, {
          'test_id': testInfo['id'],
          'part': q['part'],
          'question_number': q['question_number'],
          'question_text': q['question_text'] ?? '',
          'passage_text': q['passage_text'],
          'choices': q['choices'],
          'correct_answer_index': q['correct_answer'],
          'explanation': q['explanation'],
          'transcript': q['transcript'],
          'audio_path': q['audio_path'],
          'image_path': q['image_path'],
          'skill_focus': q['skill_focus'],
          'difficulty': _getDifficultyLevel(q['part']),
          'created_at': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();

      print('✅ Loaded ${questions.length} reading questions lên Firestore');
    } catch (e) {
      print('❌ Error loading reading questions: $e');
      rethrow;
    }
  }

  /// Tính độ khó dựa theo part
  static int _getDifficultyLevel(int part) {
    switch (part) {
      case 1:
      case 2:
      case 5:
        return 1; // Easy
      case 3:
      case 6:
        return 2; // Medium
      case 4:
      case 7:
        return 3; // Hard
      default:
        return 2;
    }
  }

  /// Kiểm tra xem Firestore đã có dữ liệu JSON chưa
  static Future<bool> isJsonDataLoaded() async {
    try {
      final snapshot = await _firestore.collection('tests').get();
      return snapshot.docs.any((doc) =>
          doc.id == 'listening_practice_1' || doc.id == 'reading_practice_1');
    } catch (e) {
      print('⚠️ Error checking existing Firestore data: $e');
      return false;
    }
  }

  /// Reload JSON data (xoá và load lại)
  static Future<void> reloadJsonData() async {
    try {
      // Xoá tests cũ
      final testIds = ['listening_practice_1', 'reading_practice_1'];
      for (var id in testIds) {
        final qSnap = await _firestore
            .collection('questions')
            .where('test_id', isEqualTo: id)
            .get();
        for (var d in qSnap.docs) {
          await d.reference.delete();
        }
        await _firestore.collection('tests').doc(id).delete();
      }

      // Load lại JSON
      await loadJsonDataToFirestore();
    } catch (e) {
      print('❌ Error reloading Firestore data: $e');
      rethrow;
    }
  }

  static Future<void> loadJsonDataToDatabase() async {}
}
