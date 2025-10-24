// lib/models/reading_passage.dart

class ReadingQuestion {
  final String id;
  final String questionText;
  final List<String> options;
  final int correctAnswerIndex;
  final String? explanation;

  ReadingQuestion({
    required this.id,
    required this.questionText,
    required this.options,
    required this.correctAnswerIndex,
    this.explanation,
  });

  factory ReadingQuestion.fromJson(Map<String, dynamic> json) {
    return ReadingQuestion(
      id: json['id'] ?? '',
      questionText: json['questionText'] ?? '',
      options: List<String>.from(json['options'] ?? []),
      correctAnswerIndex: json['correctAnswerIndex'] ?? -1,
      explanation: json['explanation'] as String?,
    );
  }
}

// ✨ THÊM LẠI PHẦN BỊ THIẾU NÀY ✨
class ReadingPassage {
  final String id;
  final int part;
  final String testId;
  final String? passageText; // Đoạn văn
  final List<ReadingQuestion> questions;

  ReadingPassage({
    required this.id,
    required this.part,
    required this.testId,
    this.passageText,
    required this.questions,
  });

  factory ReadingPassage.fromJson(Map<String, dynamic> json) {
    var questionsList = json['questions'] as List? ?? [];
    List<ReadingQuestion> parsedQuestions =
        questionsList.map((q) => ReadingQuestion.fromJson(q)).toList();

    return ReadingPassage(
      id: json['id'] ?? '',
      part: json['part'] ?? 0,
      testId: json['testId'] ?? '',
      passageText: json['passageText'] as String?,
      questions: parsedQuestions,
    );
  }
}