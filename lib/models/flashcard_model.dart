import 'package:cloud_firestore/cloud_firestore.dart';

// ✅ THÊM ENUM
enum CardStatus {
  unknown,  // Chưa đánh dấu
  known,    // ✅ Biết rồi
  learning  // ❌ Đang học
}

/// Model cho 1 thẻ flashcard
class FlashCard {
  final String id;
  final String term;
  final String definition;
  final DateTime createdAt;
  
  // ✅ THÊM FIELD MỚI (không lưu vào Firebase, chỉ dùng trong session)
  CardStatus status;

  FlashCard({
    required this.id,
    required this.term,
    required this.definition,
    required this.createdAt,
    this.status = CardStatus.unknown,  // ✅ Default: chưa đánh dấu
  });

  factory FlashCard.fromMap(Map<String, dynamic> map, String id) {
    return FlashCard(
      id: id,
      term: map['term'] ?? '',
      definition: map['definition'] ?? '',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      status: CardStatus.unknown,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'term': term,
      'definition': definition,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
  
  // ✅ THÊM METHOD COPY
  FlashCard copyWith({CardStatus? status}) {
    return FlashCard(
      id: id,
      term: term,
      definition: definition,
      createdAt: createdAt,
      status: status ?? this.status,
    );
  }
}

/// Model cho 1 bộ flashcard
class FlashCardSet {
  final String id;
  final String userId;
  final String title;
  final String? description;
  final int cardCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  FlashCardSet({
    required this.id,
    required this.userId,
    required this.title,
    this.description,
    required this.cardCount,
    required this.createdAt,
    required this.updatedAt,
  });

  factory FlashCardSet.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    
    return FlashCardSet(
      id: doc.id,
      userId: data['userId'] ?? '',
      title: data['title'] ?? 'Untitled',
      description: data['description'],
      cardCount: data['cardCount'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'title': title,
      'description': description,
      'cardCount': cardCount,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}