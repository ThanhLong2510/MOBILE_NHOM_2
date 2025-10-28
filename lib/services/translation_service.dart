import 'package:translator/translator.dart';

class TranslationService {
  static final GoogleTranslator _translator = GoogleTranslator();

  /// Dịch từ tiếng Anh sang tiếng Việt
  static Future<String> translateToVietnamese(String text) async {
    try {
      if (text.trim().isEmpty) return '';

      final translation = await _translator.translate(
        text,
        from: 'en',
        to: 'vi',
      );

      print("🌐 Dịch: '$text' → '${translation.text}'");
      return translation.text;
    } catch (e) {
      print("❌ Lỗi dịch: $e");
      return '';
    }
  }

  /// Kiểm tra xem có phải tiếng Anh không
  static bool isEnglish(String text) {
    // Regex đơn giản: chỉ chứa chữ cái Latin, số, khoảng trắng
    final englishRegex = RegExp(r"^[a-zA-Z0-9\s.,!?\'-]+$");
    return englishRegex.hasMatch(text);
  }
}

