import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/reading_passage.dart';

class ReadingRepo {
  static Future<List<Map<String, String>>> getAvailableTests(int partNumber) async {
    try {
      final String response = await rootBundle.loadString('assets/data/reading_tests.json');
      final List<dynamic> data = json.decode(response);
      var itemsOfPart = data.where((item) => item['part'] == partNumber);
      var uniqueTestIds = itemsOfPart.map((p) => p['testId'] as String).toSet().toList();

      List<Map<String, String>> tests = [];
      for (int i = 0; i < uniqueTestIds.length; i++) {
        tests.add({'id': uniqueTestIds[i], 'name': 'Đề luyện tập số ${i + 1}'});
      }
      return tests;
    } catch (e) {
      print('Lỗi get available reading tests: $e');
      return [];
    }
  }

  static Future<List<ReadingPassage>> loadTestPassages(int partNumber, String testId) async {
    try {
      final String response = await rootBundle.loadString('assets/data/reading_tests.json');
      final List<dynamic> data = json.decode(response);
      List<ReadingPassage> allPassages = data.map((json) => ReadingPassage.fromJson(json)).toList();
      return allPassages.where((p) => p.part == partNumber && p.testId == testId).toList();
    } catch (e) {
      print('Lỗi load reading test passages: $e');
      return [];
    }
  }
}