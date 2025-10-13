import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_service.dart';
import 'local_database_service.dart';
import 'package:sqflite/sqflite.dart';

/// Unified Data Service - Handles Firebase + SQLite synchronization
/// Firebase = Master, SQLite = Cache
class DataService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // =========================
  //    CONNECTIVITY
  // =========================

  /// Check if device is online
  static Future<bool> isOnline() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  // =========================
  //    SAVE TEST RESULT
  // =========================

  /// Save test result to both Firebase and SQLite
  static Future<void> saveTestResult({
    required String part,
    required int testId,
    required int score,
    required int total,
  }) async {
    final userId = FirebaseService.userId;
    if (userId == null) {
      print('❌ Cannot save: No user logged in');
      return;
    }

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final percentage = (score / total * 100);

    // ✅ 1. ALWAYS SAVE TO SQFLITE (instant, works offline)
    await _saveToSQLite(
      userId: userId,
      part: part,
      testId: testId,
      score: score,
      total: total,
      percentage: percentage,
      timestamp: timestamp,
    );

    // ✅ 2. TRY TO SAVE TO FIREBASE (if online)
    if (await isOnline()) {
      try {
        await _saveToFirebase(
          userId: userId,
          part: part,
          testId: testId,
          score: score,
          total: total,
          percentage: percentage,
          timestamp: timestamp,
        );

        // Mark as synced in SQLite
        await _markAsSynced(userId, part, testId, timestamp);
        
        print('✅ Result saved to Firebase & SQLite');
      } catch (e) {
        print('❌ Firebase save failed: $e');
        // Add to sync queue for later
        await _addToSyncQueue(userId, 'save_result', {
          'part': part,
          'testId': testId,
          'score': score,
          'total': total,
          'percentage': percentage,
          'timestamp': timestamp,
        });
      }
    } else {
      // Offline - add to sync queue
      await _addToSyncQueue(userId, 'save_result', {
        'part': part,
        'testId': testId,
        'score': score,
        'total': total,
        'percentage': percentage,
        'timestamp': timestamp,
      });
      print('📴 Offline - Saved to SQLite, will sync later');
    }
  }

  /// Save to SQLite
  static Future<void> _saveToSQLite({
    required String userId,
    required String part,
    required int testId,
    required int score,
    required int total,
    required double percentage,
    required int timestamp,
  }) async {
    final db = await LocalDatabaseService.database;

    // Save to progress table
    await db.insert(
      'progress',
      {
        'user_id': userId,
        'part': part,
        'test_id': testId,
        'score': score,
        'total': total,
        'percentage': percentage,
        'completed_at': timestamp,
        'synced': 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    // Update completed_tests table
    final existing = await db.query(
      'completed_tests',
      where: 'user_id = ? AND part = ? AND test_id = ?',
      whereArgs: [userId, part, testId],
    );

    if (existing.isEmpty) {
      // First attempt
      await db.insert('completed_tests', {
        'user_id': userId,
        'part': part,
        'test_id': testId,
        'best_score': score,
        'attempts': 1,
        'last_attempt': timestamp,
        'synced': 0,
      });
    } else {
      // Update existing
      final current = existing.first;
      final bestScore = score > (current['best_score'] as int) 
          ? score 
          : current['best_score'] as int;
      final attempts = (current['attempts'] as int) + 1;

      await db.update(
        'completed_tests',
        {
          'best_score': bestScore,
          'attempts': attempts,
          'last_attempt': timestamp,
          'synced': 0,
        },
        where: 'user_id = ? AND part = ? AND test_id = ?',
        whereArgs: [userId, part, testId],
      );
    }
  }

  /// Save to Firebase
  static Future<void> _saveToFirebase({
    required String userId,
    required String part,
    required int testId,
    required int score,
    required int total,
    required double percentage,
    required int timestamp,
  }) async {
    final progressRef = _firestore
        .collection('users')
        .doc(userId)
        .collection('progress')
        .doc(part);

    final doc = await progressRef.get();
    final data = doc.data() ?? {};

    // Update scores map
    final scores = Map<String, dynamic>.from(data['scores'] ?? {});
    scores['$testId'] = {
      'score': score,
      'total': total,
      'percentage': percentage.toStringAsFixed(1),
      'date': FieldValue.serverTimestamp(),
    };

    // Update completed tests list
    final completedTests = List<int>.from(data['completedTests'] ?? []);
    if (!completedTests.contains(testId)) {
      completedTests.add(testId);
    }

    // Calculate best score
    int bestScore = data['bestScore'] ?? 0;
    if (score > bestScore) {
      bestScore = score;
    }

    // Calculate average score
    double averageScore = 0;
    if (scores.isNotEmpty) {
      final totalScore = scores.values.fold<int>(
        0,
        (sum, item) => sum + (item['score'] as int),
      );
      averageScore = totalScore / scores.length;
    }

    // Save to Firestore
    await progressRef.set({
      'scores': scores,
      'completedTests': completedTests,
      'bestScore': bestScore,
      'averageScore': averageScore,
      'totalTests': completedTests.length,
      'lastAttempt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Mark progress as synced in SQLite
  static Future<void> _markAsSynced(
    String userId,
    String part,
    int testId,
    int timestamp,
  ) async {
    final db = await LocalDatabaseService.database;
    
    await db.update(
      'progress',
      {'synced': 1},
      where: 'user_id = ? AND part = ? AND test_id = ? AND completed_at = ?',
      whereArgs: [userId, part, testId, timestamp],
    );

    await db.update(
      'completed_tests',
      {'synced': 1},
      where: 'user_id = ? AND part = ? AND test_id = ?',
      whereArgs: [userId, part, testId],
    );
  }

  // =========================
  //    GET COMPLETED TESTS
  // =========================

  /// Get list of completed test IDs for a part
  static Future<List<int>> getCompletedTests(String part) async {
    final userId = FirebaseService.userId;
    if (userId == null) return [];

    // ✅ 1. TRY SQFLITE FIRST (fast)
    final db = await LocalDatabaseService.database;
    final results = await db.query(
      'completed_tests',
      where: 'user_id = ? AND part = ?',
      whereArgs: [userId, part],
    );

    if (results.isNotEmpty) {
      print('✅ Loaded completed tests from SQLite cache');
      return results.map((r) => r['test_id'] as int).toList();
    }

    // ✅ 2. FALLBACK TO FIREBASE (if online and cache empty)
    if (await isOnline()) {
      try {
        final doc = await _firestore
            .collection('users')
            .doc(userId)
            .collection('progress')
            .doc(part)
            .get();

        final data = doc.data();
        if (data != null) {
          final completedTests = List<int>.from(data['completedTests'] ?? []);

          // Cache to SQLite
          for (var testId in completedTests) {
            await db.insert(
              'completed_tests',
              {
                'user_id': userId,
                'part': part,
                'test_id': testId,
                'synced': 1,
              },
              conflictAlgorithm: ConflictAlgorithm.ignore,
            );
          }

          print('✅ Loaded completed tests from Firebase and cached');
          return completedTests;
        }
      } catch (e) {
        print('❌ Firebase load failed: $e');
      }
    }

    return [];
  }

  // =========================
  //    GET USER PROFILE
  // =========================

  /// Get user profile (SQLite cache → Firebase)
  static Future<Map<String, dynamic>?> getUserProfile() async {
    final userId = FirebaseService.userId;
    if (userId == null) return null;

    // ✅ 1. TRY SQFLITE FIRST
    final db = await LocalDatabaseService.database;
    final results = await db.query(
      'user_profile',
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );

    if (results.isNotEmpty) {
      print('✅ Profile from SQLite cache');
      return {
        'profile': {
          'name': results.first['name'],
          'email': results.first['email'],
          'photoUrl': results.first['photo_url'],
          'isGuest': results.first['is_guest'] == 1,
          'streak': results.first['streak'],
          'totalTests': results.first['total_tests'],
          'lastActive': results.first['last_active'],
        },
      };
    }

    // ✅ 2. FALLBACK TO FIREBASE
    if (await isOnline()) {
      try {
        final profile = await FirebaseService.getUserProfile();
        
        if (profile != null && profile['profile'] != null) {
          final p = profile['profile'];
          
          // Cache to SQLite
          await db.insert(
            'user_profile',
            {
              'user_id': userId,
              'name': p['name'],
              'email': p['email'],
              'photo_url': p['photoUrl'],
              'is_guest': p['isGuest'] == true ? 1 : 0,
              'streak': p['streak'] ?? 0,
              'total_tests': p['totalTests'] ?? 0,
              'last_active': (p['lastActive'] as Timestamp?)?.millisecondsSinceEpoch,
              'synced_at': DateTime.now().millisecondsSinceEpoch,
            },
            conflictAlgorithm: ConflictAlgorithm.replace,
          );

          print('✅ Profile from Firebase and cached');
          return profile;
        }
      } catch (e) {
        print('❌ Firebase profile load failed: $e');
      }
    }

    return null;
  }

  // =========================
  //    UPDATE STREAK
  // =========================

  /// Update user streak (called after completing a test)
  static Future<void> updateStreak() async {
    final userId = FirebaseService.userId;
    if (userId == null) return;

    if (await isOnline()) {
      try {
        final userRef = _firestore.collection('users').doc(userId);
        final doc = await userRef.get();
        final data = doc.data();

        if (data == null) return;

        final profile = Map<String, dynamic>.from(data['profile'] ?? {});
        final lastActivity = (profile['lastActivity'] as Timestamp?)?.toDate();
        final currentStreak = profile['streak'] ?? 0;

        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);

        int newStreak = currentStreak;

        if (lastActivity == null) {
          newStreak = 1;
        } else {
          final lastActivityDay = DateTime(
            lastActivity.year,
            lastActivity.month,
            lastActivity.day,
          );

          final daysDiff = today.difference(lastActivityDay).inDays;

          if (daysDiff == 0) {
            newStreak = currentStreak; // Same day
          } else if (daysDiff == 1) {
            newStreak = currentStreak + 1; // Next day
          } else {
            newStreak = 1; // Missed days - reset
          }
        }

        await userRef.update({
          'profile.streak': newStreak,
          'profile.lastActivity': FieldValue.serverTimestamp(),
        });

        // Update cache
        final db = await LocalDatabaseService.database;
        await db.update(
          'user_profile',
          {'streak': newStreak},
          where: 'user_id = ?',
          whereArgs: [userId],
        );

        print('✅ Streak updated: $newStreak');
      } catch (e) {
        print('❌ Streak update failed: $e');
      }
    }
  }

  // =========================
  //    SYNC QUEUE
  // =========================

  /// Add action to sync queue (for offline operations)
  static Future<void> _addToSyncQueue(
    String userId,
    String action,
    Map<String, dynamic> data,
  ) async {
    final db = await LocalDatabaseService.database;
    await db.insert('sync_queue', {
      'user_id': userId,
      'action': action,
      'data': jsonEncode(data),
      'created_at': DateTime.now().millisecondsSinceEpoch,
      'retry_count': 0,
    });
    
    print('📝 Added to sync queue: $action');
  }

  /// Sync all pending data (call when device comes online)
  static Future<void> syncPendingData() async {
    if (!await isOnline()) {
      print('📴 Offline - Cannot sync');
      return;
    }

    final userId = FirebaseService.userId;
    if (userId == null) return;

    final db = await LocalDatabaseService.database;

    // Get pending items from sync queue
    final queue = await db.query(
      'sync_queue',
      where: 'user_id = ? AND retry_count < 3',
      whereArgs: [userId],
      orderBy: 'created_at ASC',
    );

    if (queue.isEmpty) {
      print('✅ No pending data to sync');
      return;
    }

    print('🔄 Syncing ${queue.length} pending items...');

    for (var item in queue) {
      try {
        final action = item['action'] as String;
        final data = jsonDecode(item['data'] as String) as Map<String, dynamic>;

        if (action == 'save_result') {
          await _saveToFirebase(
            userId: userId,
            part: data['part'],
            testId: data['testId'],
            score: data['score'],
            total: data['total'],
            percentage: data['percentage'],
            timestamp: data['timestamp'],
          );

          await _markAsSynced(
            userId,
            data['part'],
            data['testId'],
            data['timestamp'],
          );

          // Remove from queue
          await db.delete('sync_queue', where: 'id = ?', whereArgs: [item['id']]);
          
          print('✅ Synced: ${data['part']} test ${data['testId']}');
        }
      } catch (e) {
        print('❌ Sync failed for item ${item['id']}: $e');

        // Increment retry count
        await db.update(
          'sync_queue',
          {
            'retry_count': (item['retry_count'] as int) + 1,
            'last_error': e.toString(),
          },
          where: 'id = ?',
          whereArgs: [item['id']],
        );
      }
    }

    print('✅ Sync complete');
  }

  // =========================
  //    PROGRESS STATS
  // =========================

  /// Get progress statistics for a part
  static Future<Map<String, dynamic>> getProgressStats(String part) async {
    final userId = FirebaseService.userId;
    if (userId == null) return {};

    final db = await LocalDatabaseService.database;
    
    final results = await db.query(
      'progress',
      where: 'user_id = ? AND part = ?',
      whereArgs: [userId, part],
    );

    if (results.isEmpty) return {};

    final scores = results.map((r) => r['score'] as int).toList();
    final totals = results.map((r) => r['total'] as int).toList();

    final bestScore = scores.reduce((a, b) => a > b ? a : b);
    final averageScore = scores.reduce((a, b) => a + b) / scores.length;
    final totalAttempts = results.length;

    return {
      'bestScore': bestScore,
      'averageScore': averageScore,
      'totalAttempts': totalAttempts,
      'completedTests': results.map((r) => r['test_id']).toSet().length,
    };
  }
}