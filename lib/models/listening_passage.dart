class ListeningItem {
  final String id;
  final String questionText;
  final List<String> options;
  final String correctAnswer;

  ListeningItem({
    required this.id,
    required this.questionText,
    required this.options,
    required this.correctAnswer,
  });

  factory ListeningItem.fromJson(Map<String, dynamic> json) {
    return ListeningItem(
      id: json['id'] as String? ?? '',
      questionText: json['questionText'] as String? ?? '',
      options: json['options'] != null ? List<String>.from(json['options']) : [],
      correctAnswer: json['correctAnswer'] as String? ?? '',
    );
  }
}

class ListeningPassage {
  final String id;
  final int part;
  final String testId;
  final String audioUrl;
  final String? imageUrl;
  final String? transcript;
  final List<String>? transcripts;
  final List<ListeningItem> questions;

  ListeningPassage({
    required this.id,
    required this.part,
    required this.testId,
    required this.audioUrl,
    this.imageUrl,
    this.transcript,
    this.transcripts,
    required this.questions,
  });

  // Factory cho Part 3, 4 (cấu trúc mới)
  factory ListeningPassage.fromJson(Map<String, dynamic> json) {
    var questionsList = json['questions'] as List? ?? [];
    List<ListeningItem> parsedQuestions =
        questionsList.map((q) => ListeningItem.fromJson(q)).toList();

    return ListeningPassage(
      id: json['id'] as String? ?? '',
      part: json['part'] as int? ?? 0,
      testId: json['testId'] as String? ?? '',
      audioUrl: json['audioUrl'] as String? ?? '',
      imageUrl: json['imageUrl'] as String?,
      transcript: json['transcript'] as String?,
      transcripts: json['transcripts'] != null ? List<String>.from(json['transcripts']) : null,
      questions: parsedQuestions,
    );
  }

  // Factory cho Part 1, 2 (cấu trúc cũ)
  factory ListeningPassage.fromSingleItemJson(Map<String, dynamic> json) {
    int part = json['part'] as int? ?? 0;
    List<String> options;
    if (part == 2) {
      options = ["(A)", "(B)", "(C)"];
    } else {
      options = ["(A)", "(B)", "(C)", "(D)"];
    }

    return ListeningPassage(
      id: json['id'] as String? ?? '',
      part: part,
      testId: json['testId'] as String? ?? '',
      audioUrl: json['audioUrl'] as String? ?? '',
      imageUrl: json['imageUrl'] as String?,
      transcript: json['transcript'] as String?,
      transcripts: json['transcripts'] != null ? List<String>.from(json['transcripts']) : null,
      questions: [
        ListeningItem(
          id: json['id'] as String? ?? '',
          questionText: part == 1
              ? "Select the statement that best describes what you see in the picture."
              : "Select the best response to the question or statement.",
          options: options,
          correctAnswer: json['correctAnswer'] as String? ?? '',
        )
      ],
    );
  }
}