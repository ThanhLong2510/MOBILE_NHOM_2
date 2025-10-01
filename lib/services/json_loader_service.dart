import 'dart:convert';
import 'package:flutter/services.dart';
import 'database_service.dart';

class JsonLoaderService {
  static Future<void> loadJsonDataToDatabase() async {
    try {
      // Load listening questions
      await _loadListeningQuestions();
      
      // Load reading questions
      await _loadReadingQuestions();
      
      print('Successfully loaded all JSON data to database');
    } catch (e) {
      print('Error loading JSON data: $e');
      rethrow;
    }
  }

  static Future<void> _loadListeningQuestions() async {
    try {
      // Load JSON file
      final String jsonString = await rootBundle.loadString('assets/data/listening_questions.json');
      final Map<String, dynamic> jsonData = json.decode(jsonString);
      
      // Extract test info and questions
      final testInfo = jsonData['test_info'] as Map<String, dynamic>;
      final questions = jsonData['questions'] as List<dynamic>;
      
      // Insert test info
      await DatabaseService.insertTest({
        'id': testInfo['id'],
        'name': testInfo['name'],
        'description': testInfo['description'],
        'type': 'listening_practice',
        'source': 'json_import',
        'total_questions': testInfo['total_questions'],
        'duration_minutes': testInfo['duration_minutes'],
      });
      
      // Insert questions
      for (var questionData in questions) {
        await DatabaseService.insertQuestion({
          'test_id': testInfo['id'],
          'part': questionData['part'],
          'question_number': questionData['question_number'],
          'question_text': questionData['question_text'] ?? '',
          'passage_text': questionData['passage_text'],
          'choices': json.encode(questionData['choices']),
          'correct_answer_index': questionData['correct_answer'],
          'explanation': questionData['explanation'],
          'transcript': questionData['transcript'],
          'audio_path': questionData['audio_path'],
          'image_path': questionData['image_path'],
          'skill_focus': questionData['skill_focus'],
          'difficulty': _getDifficultyLevel(questionData['part']),
        });
      }
      
      print('Loaded ${questions.length} listening questions');
    } catch (e) {
      print('Error loading listening questions: $e');
      rethrow;
    }
  }

  static Future<void> _loadReadingQuestions() async {
    try {
      // Load JSON file
      final String jsonString = await rootBundle.loadString('assets/data/reading_questions.json');
      final Map<String, dynamic> jsonData = json.decode(jsonString);
      
      // Extract test info and questions
      final testInfo = jsonData['test_info'] as Map<String, dynamic>;
      final questions = jsonData['questions'] as List<dynamic>;
      
      // Insert test info
      await DatabaseService.insertTest({
        'id': testInfo['id'],
        'name': testInfo['name'],
        'description': testInfo['description'],
        'type': 'reading_practice',
        'source': 'json_import',
        'total_questions': testInfo['total_questions'],
        'duration_minutes': testInfo['duration_minutes'],
      });
      
      // Insert questions
      for (var questionData in questions) {
        await DatabaseService.insertQuestion({
          'test_id': testInfo['id'],
          'part': questionData['part'],
          'question_number': questionData['question_number'],
          'question_text': questionData['question_text'] ?? '',
          'passage_text': questionData['passage_text'],
          'choices': json.encode(questionData['choices']),
          'correct_answer_index': questionData['correct_answer'],
          'explanation': questionData['explanation'],
          'transcript': questionData['transcript'],
          'audio_path': questionData['audio_path'],
          'image_path': questionData['image_path'],
          'skill_focus': questionData['skill_focus'],
          'difficulty': _getDifficultyLevel(questionData['part']),
        });
      }
      
      print('Loaded ${questions.length} reading questions');
    } catch (e) {
      print('Error loading reading questions: $e');
      rethrow;
    }
  }

  static int _getDifficultyLevel(int part) {
    switch (part) {
      case 1:
      case 2:
      case 5:
        return 1; // Easy
      case 3:
      case 6:
        return 2; // Medium
      case 4:
      case 7:
        return 3; // Hard
      default:
        return 2;
    }
  }

  // Method to check if JSON data is already loaded
  static Future<bool> isJsonDataLoaded() async {
    try {
      final tests = await DatabaseService.getAvailableTests();
      return tests.any((test) => 
        test['id'] == 'listening_practice_1' || 
        test['id'] == 'reading_practice_1'
      );
    } catch (e) {
      return false;
    }
  }

  // Method to force reload JSON data (for development)
  static Future<void> reloadJsonData() async {
    try {
      // Delete existing JSON-imported tests
      final db = await DatabaseService.database;
      await db.delete('questions', where: 'test_id IN (?, ?)', 
        whereArgs: ['listening_practice_1', 'reading_practice_1']);
      await db.delete('tests', where: 'id IN (?, ?)', 
        whereArgs: ['listening_practice_1', 'reading_practice_1']);
      
      // Reload JSON data
      await loadJsonDataToDatabase();
    } catch (e) {
      print('Error reloading JSON data: $e');
      rethrow;
    }
  }
}