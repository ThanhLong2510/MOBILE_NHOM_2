class ListeningItem {
  final String id, title, audioUrl, transcript;
  final String? imageUrl;
  final String? fullTranscript; // ← THÊM FIELD NÀY

  ListeningItem({
    required this.id,
    required this.title,
    required this.audioUrl,
    required this.transcript,
    this.imageUrl,
    this.fullTranscript, // ← THÊM
  });

  factory ListeningItem.fromJson(Map<String, dynamic> j) => ListeningItem(
    id: j['id'].toString(),
    title: j['title'],
    audioUrl: j['audioUrl'],
    transcript: j['transcript'],
    imageUrl: j['imageUrl'],
    fullTranscript: j['fullTranscript'], // ← THÊM
  );

  // ✅ HÀM PARSE CHỖ TRỐNG
  List<String> getGaps() {
    final regex = RegExp(r'\{\{(.+?)\}\}');
    return regex
        .allMatches(transcript)
        .map((m) => m.group(1)!)
        .toList();
  }

  // ✅ HÀM TẠO TEXT VỚI CHỖ TRỐNG
  String getTextWithBlanks() {
    return transcript.replaceAll(RegExp(r'\{\{.+?\}\}'), '___');
  }
}