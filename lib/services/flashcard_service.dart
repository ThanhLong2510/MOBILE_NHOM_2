import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/flashcard_model.dart';

class FlashCardService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static String? get _userId => _auth.currentUser?.uid;

  // ==================== FLASHCARD SETS ====================

  /// Tạo bộ flashcard mới
  static Future<String> createFlashCardSet({
    required String title,
    String? description,
  }) async {
    if (_userId == null) throw Exception('User not logged in');

    try {
      final docRef = await _firestore.collection('flashcard_sets').add({
        'userId': _userId,
        'title': title,
        'description': description,
        'cardCount': 0,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      print('✅ Created flashcard set: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('❌ Error creating flashcard set: $e');
      rethrow;
    }
  }

  /// Lấy tất cả bộ flashcard của user
  static Stream<List<FlashCardSet>> streamUserFlashCardSets() {
    if (_userId == null) return Stream.value([]);

    return _firestore
        .collection('flashcard_sets')
        .where('userId', isEqualTo: _userId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => FlashCardSet.fromFirestore(doc))
            .toList());
  }

  /// Xóa bộ flashcard
  static Future<void> deleteFlashCardSet(String setId) async {
    try {
      // Xóa tất cả cards trong set
      final cardsSnapshot = await _firestore
          .collection('flashcard_sets')
          .doc(setId)
          .collection('cards')
          .get();

      final batch = _firestore.batch();
      for (var doc in cardsSnapshot.docs) {
        batch.delete(doc.reference);
      }

      // Xóa set
      batch.delete(_firestore.collection('flashcard_sets').doc(setId));

      await batch.commit();
      print('✅ Deleted flashcard set: $setId');
    } catch (e) {
      print('❌ Error deleting flashcard set: $e');
      rethrow;
    }
  }

  /// Cập nhật thông tin bộ flashcard
  static Future<void> updateFlashCardSet({
    required String setId,
    String? title,
    String? description,
  }) async {
    try {
      final updates = <String, dynamic>{
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (title != null) updates['title'] = title;
      if (description != null) updates['description'] = description;

      await _firestore
          .collection('flashcard_sets')
          .doc(setId)
          .update(updates);

      print('✅ Updated flashcard set: $setId');
    } catch (e) {
      print('❌ Error updating flashcard set: $e');
      rethrow;
    }
  }

  // ==================== FLASHCARDS ====================

  /// Thêm card vào set
  static Future<void> addCard({
    required String setId,
    required String term,
    required String definition,
  }) async {
    try {
      await _firestore
          .collection('flashcard_sets')
          .doc(setId)
          .collection('cards')
          .add({
        'term': term,
        'definition': definition,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Update card count
      await _firestore.collection('flashcard_sets').doc(setId).update({
        'cardCount': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      print('✅ Added card to set: $setId');
    } catch (e) {
      print('❌ Error adding card: $e');
      rethrow;
    }
  }

  /// Lấy tất cả cards trong set
  static Stream<List<FlashCard>> streamCards(String setId) {
    return _firestore
        .collection('flashcard_sets')
        .doc(setId)
        .collection('cards')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => FlashCard.fromMap(doc.data(), doc.id))
            .toList());
  }

  /// Cập nhật card
  static Future<void> updateCard({
    required String setId,
    required String cardId,
    required String term,
    required String definition,
  }) async {
    try {
      // ✅ SỬA: Dùng update() thay vì set()
      await _firestore
          .collection('flashcard_sets')
          .doc(setId)
          .collection('cards')
          .doc(cardId)
          .update({  // ← Đổi từ set() sang update()
        'term': term,
        'definition': definition,
        'updatedAt': FieldValue.serverTimestamp(),  // ← Thêm timestamp
      });

      print('✅ Card updated: $cardId');
    } catch (e) {
      print('❌ Error updating card: $e');
      rethrow;
    }
  }

  /// Xóa card
  static Future<void> deleteCard({
    required String setId,
    required String cardId,
  }) async {
    try {
      await _firestore
          .collection('flashcard_sets')
          .doc(setId)
          .collection('cards')
          .doc(cardId)
          .delete();

      // Update card count
      await _firestore.collection('flashcard_sets').doc(setId).update({
        'cardCount': FieldValue.increment(-1),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      print('✅ Deleted card: $cardId');
    } catch (e) {
      print('❌ Error deleting card: $e');
      rethrow;
    }
  }
}