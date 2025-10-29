import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/note_model.dart';

class NoteService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'notes';

  // Lấy tất cả ghi chú của user
  Stream<List<NoteModel>> getUserNotes(String userId) {
    return _firestore
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => NoteModel.fromFirestore(doc)).toList());
  }

  // Thêm ghi chú mới
  Future<void> addNote(NoteModel note) async {
    await _firestore.collection(_collection).add(note.toFirestore());
  }

  // Cập nhật ghi chú
  Future<void> updateNote(NoteModel note) async {
    await _firestore
        .collection(_collection)
        .doc(note.id)
        .update(note.toFirestore());
  }

  // Xóa ghi chú
  Future<void> deleteNote(String noteId) async {
    await _firestore.collection(_collection).doc(noteId).delete();
  }

  // Toggle đánh dấu quan trọng
  Future<void> toggleImportant(String noteId, bool isImportant) async {
    await _firestore.collection(_collection).doc(noteId).update({
      'isImportant': isImportant,
      'updatedAt': Timestamp.now(),
    });
  }

  // Lấy ghi chú quan trọng
  Stream<List<NoteModel>> getImportantNotes(String userId) {
    return _firestore
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .where('isImportant', isEqualTo: true)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => NoteModel.fromFirestore(doc)).toList());
  }

  // Tìm kiếm ghi chú
  Future<List<NoteModel>> searchNotes(String userId, String query) async {
    final snapshot = await _firestore
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .get();
    
    return snapshot.docs
        .map((doc) => NoteModel.fromFirestore(doc))
        .where((note) =>
            note.title.toLowerCase().contains(query.toLowerCase()) ||
            note.content.toLowerCase().contains(query.toLowerCase()) ||
            note.tags.any((tag) => tag.toLowerCase().contains(query.toLowerCase())))
        .toList();
  }

  // Lọc theo tag
  Future<List<NoteModel>> filterByTag(String userId, String tag) async {
    final snapshot = await _firestore
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .get();
    
    return snapshot.docs
        .map((doc) => NoteModel.fromFirestore(doc))
        .where((note) => note.tags.contains(tag))
        .toList();
  }
}