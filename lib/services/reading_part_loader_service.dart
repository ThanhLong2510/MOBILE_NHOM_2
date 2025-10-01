import 'dart:convert';
import 'package:flutter/services.dart';

class ReadingPartLoader {
  static Future<Map<String, dynamic>> loadPart5() async {
    final String jsonString = await rootBundle.loadString('assets/data/part5_questions.json');
    return json.decode(jsonString);
  }

  static Future<Map<String, dynamic>> loadPart6() async {
    final String jsonString = await rootBundle.loadString('assets/data/part6_questions.json');
    return json.decode(jsonString);
  }

  static Future<Map<String, dynamic>> loadPart7() async {
    final String jsonString = await rootBundle.loadString('assets/data/part7_questions.json');
    return json.decode(jsonString);
  }
}