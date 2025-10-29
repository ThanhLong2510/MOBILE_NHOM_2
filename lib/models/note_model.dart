import 'package:cloud_firestore/cloud_firestore.dart';

class NoteModel {
  final String id;
  final String userId;
  final String title;
  final String content;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isImportant;
  final String? linkedContent;
  final String? linkedType;

  NoteModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.content,
    this.tags = const [],
    required this.createdAt,
    required this.updatedAt,
    this.isImportant = false,
    this.linkedContent,
    this.linkedType,
  });

  factory NoteModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return NoteModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      title: data['title'] ?? '',
      content: data['content'] ?? '',
      tags: List<String>.from(data['tags'] ?? []),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      isImportant: data['isImportant'] ?? false,
      linkedContent: data['linkedContent'],
      linkedType: data['linkedType'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'title': title,
      'content': content,
      'tags': tags,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'isImportant': isImportant,
      'linkedContent': linkedContent,
      'linkedType': linkedType,
    };
  }

  NoteModel copyWith({
    String? title,
    String? content,
    List<String>? tags,
    bool? isImportant,
    String? linkedContent,
    String? linkedType,
  }) {
    return NoteModel(
      id: id,
      userId: userId,
      title: title ?? this.title,
      content: content ?? this.content,
      tags: tags ?? this.tags,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
      isImportant: isImportant ?? this.isImportant,
      linkedContent: linkedContent ?? this.linkedContent,
      linkedType: linkedType ?? this.linkedType,
    );
  }
}