import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/listening_item.dart';

class ListeningRepo {
  static Future<List<ListeningItem>> loadPart1Cloze() async {
    final raw = await rootBundle.loadString('assets/data/listening_part1_cloze.json');
    return (jsonDecode(raw) as List).map((e) => ListeningItem.fromJson(e)).toList();
  }
  static Future<List<ListeningItem>> loadDictation(int part) async {
    final raw = await rootBundle.loadString('assets/data/listening_dictation_p$part.json');
    return (jsonDecode(raw) as List).map((e) => ListeningItem.fromJson(e)).toList();
  }
}
