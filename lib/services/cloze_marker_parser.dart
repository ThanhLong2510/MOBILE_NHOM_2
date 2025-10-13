class ClozePiece {
  final String text; // nội dung
  final bool isBlank; // true nếu là từ bị ẩn cần điền
  ClozePiece(this.text, this.isBlank);
}

/// Parse transcript có đánh dấu {{word}} -> danh sách ClozePiece
/// Ví dụ: "A man is {{sitting}} on a {{bench}} reading a {{newspaper}}."
List<ClozePiece> parseClozeWithMarkers(String s) {
  final r = RegExp(r'\{\{([^}]+)\}\}'); // <-- đổi [[...]] thành {{...}}
  final out = <ClozePiece>[];
  int i = 0;
  for (final m in r.allMatches(s)) {
    if (m.start > i) out.add(ClozePiece(s.substring(i, m.start), false));
    out.add(ClozePiece(m.group(1)!, true));
    i = m.end;
  }
  if (i < s.length) out.add(ClozePiece(s.substring(i), false));
  return out;
}

/// Chuẩn hóa text để so sánh (không phân biệt hoa/thường, bỏ dấu câu)
String normalize(String s) {
  return s
      .toLowerCase()
      .replaceAll(RegExp(r"[^\w\'\-]+"), ' ') // <- dùng ngoặc kép để tránh lỗi escape
      .trim();
}
