// models.dart - Updated for database
import 'dart:convert';
class Question {
  final int id;
  final String testId;
  final int part;
  final int questionNumber;
  final String? questionText;
  final String? passageText;
  final List<String> choices;
  final int correctAnswerIndex;
  final String? explanation;
  final String? transcript;
  final String? audioPath;
  final String? imagePath;
  final String? skillFocus;
  final int difficulty;

  Question({
    required this.id,
    required this.testId,
    required this.part,
    required this.questionNumber,
    this.questionText,
    this.passageText,
    required this.choices,
    required this.correctAnswerIndex,
    this.explanation,
    this.transcript,
    this.audioPath,
    this.imagePath,
    this.skillFocus,
    this.difficulty = 1,
  });

  factory Question.fromMap(Map<String, dynamic> map) {
    return Question(
      id: map['id'],
      testId: map['test_id'],
      part: map['part'],
      questionNumber: map['question_number'],
      questionText: map['question_text'],
      passageText: map['passage_text'],
      choices: List<String>.from(json.decode(map['choices'])),
      correctAnswerIndex: map['correct_answer_index'],
      explanation: map['explanation'],
      transcript: map['transcript'],
      audioPath: map['audio_path'],
      imagePath: map['image_path'],
      skillFocus: map['skill_focus'],
      difficulty: map['difficulty'] ?? 1,
    );
  }
}

class TestItem {
  final String id;
  final String name;
  final String? description;
  final String type;
  final int totalQuestions;
  final int durationMinutes;
  final String difficulty;
  final String? audioPath;

  TestItem({
    required this.id,
    required this.name,
    this.description,
    required this.type,
    this.totalQuestions = 200,
    this.durationMinutes = 120,
    this.difficulty = 'medium',
    this.audioPath,
  });

  factory TestItem.fromMap(Map<String, dynamic> map) {
    return TestItem(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      type: map['type'],
      totalQuestions: map['total_questions'] ?? 200,
      durationMinutes: map['duration_minutes'] ?? 120,
      difficulty: map['difficulty'] ?? 'medium',
      audioPath: map['audio_path'],
    );
  }
}