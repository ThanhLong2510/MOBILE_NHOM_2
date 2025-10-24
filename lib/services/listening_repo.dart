import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/listening_passage.dart';

class ListeningRepo {
  static Future<List<ListeningPassage>> loadTestPassages(
      int partNumber, String testId) async {
    try {
      final String response =
          await rootBundle.loadString('assets/data/listening_tests.json');
      final List<dynamic> data = json.decode(response);

      List<ListeningPassage> allPassages = [];
      for (var itemJson in data) {
        // Nếu object có key "questions", đó là cấu trúc Passage (Part 3, 4, cloze)
        if (itemJson['questions'] != null) {
          allPassages.add(ListeningPassage.fromJson(itemJson));
        } 
        // Nếu không, đó là cấu trúc Item cũ (Part 1, 2)
        else {
          allPassages.add(ListeningPassage.fromSingleItemJson(itemJson));
        }
      }

      return allPassages
          .where((p) => p.part == partNumber && p.testId == testId)
          .toList();
    } catch (e) {
      print('Lỗi load test passages: $e');
      return [];
    }
  }
  
  static Future<List<Map<String, String>>> getAvailableTests(
      int partNumber, String? selectedMode) async {
    try {
      final String response =
          await rootBundle.loadString('assets/data/listening_tests.json');
      final List<dynamic> data = json.decode(response);

      var itemsOfPart = data.where((item) => item['part'] == partNumber);

      Iterable<dynamic> filteredByMode;
      if (selectedMode == 'test') {
        filteredByMode = itemsOfPart.where((p) => (p['testId'] as String).contains('_test_'));
      } else if (selectedMode == 'cloze') {
        filteredByMode = itemsOfPart.where((p) => (p['testId'] as String).contains('_cloze_'));
      } else if (selectedMode == 'dictation') {
        filteredByMode = itemsOfPart.where((p) => (p['testId'] as String).contains('_dictation_'));
      }
      else {
        filteredByMode = [];
      }

      var uniqueTestIds =
          filteredByMode.map((p) => p['testId'] as String).toSet().toList();

      List<Map<String, String>> tests = [];
      for (int i = 0; i < uniqueTestIds.length; i++) {
        tests.add({
          'id': uniqueTestIds[i],
          'name': 'Đề luyện tập số ${i + 1}',
        });
      }
      return tests;
    } catch (e) {
      print('Lỗi get available tests: $e');
      return [];
    }
  }
}