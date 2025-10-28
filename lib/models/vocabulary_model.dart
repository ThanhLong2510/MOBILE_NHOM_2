import 'package:cloud_firestore/cloud_firestore.dart';

class VocabularyWord {
  final String id;
  final String word;
  final String phonetic;
  final String type;
  final String meaning;
  final String example;
  final String exampleTranslation;
  final DateTime? createdAt;

  VocabularyWord({
    required this.id,
    required this.word,
    required this.phonetic,
    required this.type,
    required this.meaning,
    required this.example,
    required this.exampleTranslation,
    this.createdAt,
  });

  factory VocabularyWord.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    
    return VocabularyWord(
      id: doc.id,
      word: data['word'] ?? '',
      phonetic: data['phonetic'] ?? '',
      type: data['type'] ?? '',
      meaning: data['meaning'] ?? '',
      example: data['example'] ?? '',
      exampleTranslation: data['exampleTranslation'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'word': word,
      'phonetic': phonetic,
      'type': type,
      'meaning': meaning,
      'example': example,
      'exampleTranslation': exampleTranslation,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}