class ListeningItem {
  final String? id;
  final int? part;
  final String? testId;
  final String? transcript; // Dùng cho Part 3, 4
  final List<String>? transcripts; // Dùng cho Part 1, 2
  final String? imageUrl;
  final String? audioUrl;
  final String? correctAnswer;
  final String? explanation;

  ListeningItem({
    this.id,
    this.part,
    this.testId,
    this.transcript,
    this.transcripts,
    this.imageUrl,
    this.audioUrl,
    this.correctAnswer,
    this.explanation,
  });

  factory ListeningItem.fromJson(Map<String, dynamic> json) {
    return ListeningItem(
      id: json['id'] as String?,
      part: json['part'] as int?,
      testId: json['testId'] as String?,
      transcript: json['transcript'] as String?,
      // Chuyển đổi mảng JSON thành List<String>
      transcripts: json['transcripts'] != null
          ? List<String>.from(json['transcripts'])
          : null,
      imageUrl: json['imageUrl'] as String?,
      audioUrl: json['audioUrl'] as String?,
      correctAnswer: json['correctAnswer'] as String?,
      explanation: json['explanation'] as String?,
    );
  }
}