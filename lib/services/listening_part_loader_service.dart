import 'dart:convert';
import 'package:flutter/services.dart';

class ListeningPartLoaderService {
  /// Load Part 1 questions from JSON
  static Future<Map<String, dynamic>> loadPart1() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/data/listening_part1.json');
      return json.decode(jsonString);
    } catch (e) {
      print('Error loading Part 1: $e');
      return _getEmptyPartData(1);
    }
  }

  /// Load Part 2 questions from JSON
  static Future<Map<String, dynamic>> loadPart2() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/data/listening_part2.json');
      return json.decode(jsonString);
    } catch (e) {
      print('Error loading Part 2: $e');
      return _getEmptyPartData(2);
    }
  }

  /// Load Part 3 questions from JSON
  static Future<Map<String, dynamic>> loadPart3() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/data/listening_part3.json');
      return json.decode(jsonString);
    } catch (e) {
      print('Error loading Part 3: $e');
      return _getEmptyPartData(3);
    }
  }

  /// Load Part 4 questions from JSON
  static Future<Map<String, dynamic>> loadPart4() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/data/listening_part4.json');
      return json.decode(jsonString);
    } catch (e) {
      print('Error loading Part 4: $e');
      return _getEmptyPartData(4);
    }
  }

  /// Load specific part by number
  static Future<Map<String, dynamic>> loadPart(int partNumber) async {
    switch (partNumber) {
      case 1:
        return loadPart1();
      case 2:
        return loadPart2();
      case 3:
        return loadPart3();
      case 4:
        return loadPart4();
      default:
        return _getEmptyPartData(partNumber);
    }
  }

  /// Get part configuration
  static Map<String, dynamic> getPartConfig(int partNumber) {
    switch (partNumber) {
      case 1:
        return {
          'title': 'Part 1: Photographs',
          'description': 'Miêu tả tranh',
          'expectedQuestions': 6,
          'defaultTimeMinutes': 3,
          'hasImages': true,
          'optionsCount': 4,
          'color': 0xFF4CAF50,
        };
      case 2:
        return {
          'title': 'Part 2: Question-Response',
          'description': 'Hỏi đáp',
          'expectedQuestions': 25,
          'defaultTimeMinutes': 9,
          'hasImages': false,
          'optionsCount': 3,
          'color': 0xFFFF9800,
        };
      case 3:
        return {
          'title': 'Part 3: Conversations',
          'description': 'Hội thoại',
          'expectedQuestions': 39,
          'defaultTimeMinutes': 17,
          'hasImages': false,
          'optionsCount': 4,
          'questionsPerSet': 3,
          'color': 0xFF9C27B0,
        };
      case 4:
        return {
          'title': 'Part 4: Talks',
          'description': 'Bài nói',
          'expectedQuestions': 30,
          'defaultTimeMinutes': 16,
          'hasImages': false,
          'optionsCount': 4,
          'questionsPerSet': 3,
          'color': 0xFFF44336,
        };
      default:
        return {
          'title': 'Unknown Part',
          'description': '',
          'expectedQuestions': 0,
          'defaultTimeMinutes': 0,
          'hasImages': false,
          'optionsCount': 4,
          'color': 0xFF2196F3,
        };
    }
  }

  /// Get empty part data structure
  static Map<String, dynamic> _getEmptyPartData(int partNumber) {
    return {
      'part': partNumber,
      'questions': [],
      'total': 0,
    };
  }
}