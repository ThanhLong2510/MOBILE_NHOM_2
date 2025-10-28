import 'package:flutter_tts/flutter_tts.dart';
import '../data/vocabulary_data.dart';

class VocabularyService {
  static final FlutterTts _flutterTts = FlutterTts();

  // ==================== TTS ====================
  static Future<void> initTTS() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);
  }

  static Future<void> speak(String word) async {
    try {
      await initTTS();
      await _flutterTts.speak(word);
      print('🔊 Phát âm: $word');
    } catch (e) {
      print('❌ Lỗi khi phát âm: $e');
    }
  }

  static Future<void> stop() async {
    await _flutterTts.stop();
  }

  // ==================== LẤY TỪ VỰNG ====================
  static List<VocabularyWordLocal> getVocabularyByTopic(String topicId) {
    final allTopics = VocabularyData.getAllTopics();
    final words = allTopics[topicId] ?? [];
    
    return words.map((data) => VocabularyWordLocal.fromMap(data)).toList();
  }

  static int getWordCount(String topicId) {
    final allTopics = VocabularyData.getAllTopics();
    return (allTopics[topicId] ?? []).length;
  }

  static Map<String, int> getAllTopicCounts() {
    return {
      'office': getWordCount('office'),
      'business': getWordCount('business'),
      'travel': getWordCount('travel'),
      'finance': getWordCount('finance'),
      'marketing': getWordCount('marketing'),
      'hr': getWordCount('hr'),
    };
  }
}

// ==================== MODEL ====================
class VocabularyWordLocal {
  final String word;
  final String phonetic;
  final String type;
  final String meaning;
  final String example;
  final String exampleTranslation;

  VocabularyWordLocal({
    required this.word,
    required this.phonetic,
    required this.type,
    required this.meaning,
    required this.example,
    required this.exampleTranslation,
  });

  factory VocabularyWordLocal.fromMap(Map<String, dynamic> map) {
    return VocabularyWordLocal(
      word: map['word'] ?? '',
      phonetic: map['phonetic'] ?? '',
      type: map['type'] ?? '',
      meaning: map['meaning'] ?? '',
      example: map['example'] ?? '',
      exampleTranslation: map['exampleTranslation'] ?? '',
    );
  }
}