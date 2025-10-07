// database_service.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:convert';  

class DatabaseService {
  static Database? _database;
  static const String dbName = 'toeic_practice.db';
  static const int dbVersion = 1;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), dbName);
    
    return await openDatabase(
      path,
      version: dbVersion,
      onCreate: _onCreate,
      onOpen: (db) => _seedInitialData(db),
    );
  }

  static Future<void> _onCreate(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT UNIQUE,
        name TEXT NOT NULL,
        password_hash TEXT,
        avatar_url TEXT,
        created_at INTEGER DEFAULT (strftime('%s','now')),
        last_login INTEGER DEFAULT (strftime('%s','now')),
        is_guest INTEGER DEFAULT 0
      )
    ''');

    // Tests table - metadata about test sets
    await db.execute('''
      CREATE TABLE tests (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT,
        type TEXT NOT NULL, -- 'ets', 'hackers', 'ybm'
        source TEXT, -- 'ets_2024', 'hackers_vol2'
        total_questions INTEGER DEFAULT 200,
        duration_minutes INTEGER DEFAULT 120,
        difficulty TEXT DEFAULT 'medium',
        audio_path TEXT, -- Full test audio file
        is_active INTEGER DEFAULT 1,
        created_at INTEGER DEFAULT (strftime('%s','now'))
      )
    ''');

    // Questions table
    await db.execute('''
      CREATE TABLE questions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        test_id TEXT NOT NULL,
        part INTEGER NOT NULL, -- 1-7
        question_number INTEGER NOT NULL, -- 1-200
        question_text TEXT, -- Empty for listening parts 1-4
        passage_text TEXT, -- For reading parts with passages
        choices TEXT NOT NULL, -- JSON: ["A","B","C","D"]
        correct_answer_index INTEGER NOT NULL, -- 0,1,2,3
        explanation TEXT,
        transcript TEXT, -- For listening questions
        audio_path TEXT, -- Individual question audio
        image_path TEXT, -- For Part 1
        skill_focus TEXT, -- grammar, vocabulary, inference
        difficulty INTEGER DEFAULT 1, -- 1=easy, 2=medium, 3=hard
        time_limit_seconds INTEGER, -- Optional time limit per question
        FOREIGN KEY (test_id) REFERENCES tests (id),
        UNIQUE(test_id, question_number)
      )
    ''');

    // Test sessions table
    await db.execute('''
      CREATE TABLE test_sessions (
        id TEXT PRIMARY KEY,
        user_id INTEGER NOT NULL,
        test_id TEXT NOT NULL,
        session_type TEXT NOT NULL, -- 'full_test', 'practice_listening', 'practice_reading', 'dictation'
        start_time INTEGER NOT NULL,
        end_time INTEGER,
        total_score INTEGER,
        listening_score INTEGER,
        reading_score INTEGER,
        correct_answers INTEGER DEFAULT 0,
        total_questions INTEGER DEFAULT 200,
        time_spent_seconds INTEGER,
        is_completed INTEGER DEFAULT 0,
        FOREIGN KEY (user_id) REFERENCES users (id),
        FOREIGN KEY (test_id) REFERENCES tests (id)
      )
    ''');

    // User answers table
    await db.execute('''
      CREATE TABLE user_answers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        session_id TEXT NOT NULL,
        question_id INTEGER NOT NULL,
        selected_answer_index INTEGER, -- User's choice: 0,1,2,3 or null if skipped
        is_correct INTEGER,
        time_spent_seconds INTEGER,
        is_flagged INTEGER DEFAULT 0, -- User marked for review
        created_at INTEGER DEFAULT (strftime('%s','now')),
        FOREIGN KEY (session_id) REFERENCES test_sessions (id),
        FOREIGN KEY (question_id) REFERENCES questions (id),
        UNIQUE(session_id, question_id)
      )
    ''');

    // User progress table
    await db.execute('''
      CREATE TABLE user_progress (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        skill_type TEXT NOT NULL, -- 'listening', 'reading', 'full_test'
        part_number INTEGER, -- Specific part (1-7) or null for overall
        total_questions_attempted INTEGER DEFAULT 0,
        total_correct INTEGER DEFAULT 0,
        best_score INTEGER DEFAULT 0,
        average_score REAL DEFAULT 0.0,
        total_time_spent INTEGER DEFAULT 0,
        current_streak INTEGER DEFAULT 0,
        last_practice_date INTEGER,
        FOREIGN KEY (user_id) REFERENCES users (id),
        UNIQUE(user_id, skill_type, part_number)
      )
    ''');

    // Performance indexes
    await db.execute('CREATE INDEX idx_questions_test_part ON questions(test_id, part)');
    await db.execute('CREATE INDEX idx_questions_number ON questions(test_id, question_number)');
    await db.execute('CREATE INDEX idx_user_answers_session ON user_answers(session_id)');
    await db.execute('CREATE INDEX idx_test_sessions_user ON test_sessions(user_id)');
    await db.execute('CREATE INDEX idx_user_progress ON user_progress(user_id, skill_type)');
  }

  static Future<void> _seedInitialData(Database db) async {
    // Check if already seeded
    final testCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM tests')
    );
    
    if (testCount! > 0) return;

    // Insert ETS test only
    await db.insert('tests', {
      'id': 'ets_2024_test1',
      'name': 'ETS 2024 Test 1',
      'description': 'Official ETS TOEIC Test 2024 - Test 1',
      'type': 'ets',
      'source': 'ets_2024_official',
      'audio_path': 'assets/audio/full_tests/ets2024_test1/ets2024_t1_full.mp3',
    });

    // Insert sample questions
    await _seedSampleQuestions(db);
  }


  static Future<void> _seedSampleQuestions(Database db) async {
    final sampleQuestions = [
      // ETS 2024 Test 1 - Part 1 Sample
      {
        'test_id': 'ets_2024_test1',
        'part': 1,
        'question_number': 1,
        'question_text': '',
        'choices': json.encode(['(A)', '(B)', '(C)', '(D)']),
        'correct_answer_index': 0,
        'explanation': 'The woman is reading a book in the library.',
        'transcript': 'The woman is reading a book in the library.',
        'audio_path': 'assets/audio/practice/ets2024_test1/part1/ets2024_t1_p1_q001.mp3',
        'image_path': 'assets/images/ets2024_test1/ets2024_t1_p1_q001.jpg',
        'skill_focus': 'photo_description',
        'difficulty': 1,
      },
      // ETS 2024 Test 1 - Part 2 Sample
      {
        'test_id': 'ets_2024_test1',
        'part': 2,
        'question_number': 7,
        'question_text': '',
        'choices': json.encode(['(A)', '(B)', '(C)']),
        'correct_answer_index': 1,
        'explanation': 'Response B correctly answers the yes/no question.',
        'transcript': 'Question: Are you going to the meeting? Response A: Yes, at 3 PM. Response B: Yes, I am. Response C: It\'s in the conference room.',
        'audio_path': 'assets/audio/practice/ets2024_test1/part2/ets2024_t1_p2_q007.mp3',
        'skill_focus': 'question_response',
        'difficulty': 1,
      },
      // ETS 2024 Test 1 - Part 3 Sample
      {
        'test_id': 'ets_2024_test1',
        'part': 3,
        'question_number': 32,
        'question_text': 'What is the woman looking for?',
        'choices': json.encode(['(A) A parking space', '(B) A restaurant', '(C) A hotel', '(D) A gas station']),
        'correct_answer_index': 0,
        'explanation': 'The woman mentions she cannot find a place to park.',
        'transcript': 'M: Are you having trouble? W: Yes, I\'ve been driving around for 20 minutes looking for a parking space. M: There\'s usually space available on the next street.',
        'audio_path': 'assets/audio/practice/ets2024_test1/part3/ets2024_t1_p3_q032.mp3',
        'skill_focus': 'conversation_detail',
        'difficulty': 2,
      },
      // ETS 2024 Test 1 - Part 4 Sample
      {
        'test_id': 'ets_2024_test1',
        'part': 4,
        'question_number': 71,
        'question_text': 'What is the main purpose of this announcement?',
        'choices': json.encode(['(A) To announce a schedule change', '(B) To introduce new staff', '(C) To promote a new service', '(D) To apologize for an inconvenience']),
        'correct_answer_index': 0,
        'explanation': 'The announcement informs passengers about flight schedule changes.',
        'transcript': 'Attention passengers. Flight 245 to Chicago, originally scheduled to depart at 3:30, will now depart at 4:15 due to weather conditions. We apologize for any inconvenience.',
        'audio_path': 'assets/audio/practice/ets2024_test1/part4/ets2024_t1_p4_q071.mp3',
        'skill_focus': 'announcement_purpose',
        'difficulty': 2,
      },
      // ETS 2024 Test 1 - Part 5 Sample
      {
        'test_id': 'ets_2024_test1',
        'part': 5,
        'question_number': 101,
        'question_text': 'The meeting will be held _____ the conference room.',
        'choices': json.encode(['(A) in', '(B) on', '(C) at', '(D) by']),
        'correct_answer_index': 0,
        'explanation': 'Use "in" for enclosed spaces like rooms.',
        'skill_focus': 'grammar_prepositions',
        'difficulty': 1,
      },
      // ETS 2024 Test 1 - Part 6 Sample
      {
        'test_id': 'ets_2024_test1',
        'part': 6,
        'question_number': 131,
        'question_text': 'Dear Ms. Johnson, Thank you for your interest in our company. _____, we would like to schedule an interview with you next week.',
        'passage_text': 'Dear Ms. Johnson, Thank you for your interest in our company. We were impressed by your qualifications and experience. _____, we would like to schedule an interview with you next week. Please let us know your availability. Sincerely, HR Department',
        'choices': json.encode(['(A) However', '(B) Therefore', '(C) Meanwhile', '(D) Otherwise']),
        'correct_answer_index': 1,
        'explanation': '"Therefore" shows the logical result of being impressed by qualifications.',
        'skill_focus': 'text_coherence',
        'difficulty': 2,
      },
      // ETS 2024 Test 1 - Part 7 Sample
      {
        'test_id': 'ets_2024_test1',
        'part': 7,
        'question_number': 147,
        'question_text': 'What is the purpose of this email?',
        'passage_text': 'Subject: Office Renovation Update\n\nDear Team,\n\nI am writing to inform you that the office renovation project will begin on Monday, March 15th. During this time, we will be relocating to temporary workspaces on the second floor. Please pack your personal items and essential documents by Friday. IT support will help transfer computer equipment over the weekend.\n\nThe renovation is expected to take three weeks. We appreciate your patience during this transition.\n\nBest regards,\nOffice Manager',
        'choices': json.encode(['(A) To announce a new policy', '(B) To inform about office changes', '(C) To request overtime work', '(D) To schedule a team meeting']),
        'correct_answer_index': 1,
        'explanation': 'The email informs the team about office renovation and temporary relocation.',
        'skill_focus': 'email_purpose',
        'difficulty': 2,
      },
    ];

    for (var question in sampleQuestions) {
      await db.insert('questions', question);
    }
  }

  // User Management
  static Future<int> createUser({
    required String name,
    required String email,
    String? passwordHash,
    bool isGuest = false,
  }) async {
    final db = await database;
    return await db.insert('users', {
      'name': name,
      'email': email,
      'password_hash': passwordHash,
      'is_guest': isGuest ? 1 : 0,
    });
  }

  static Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );
    return result.isNotEmpty ? result.first : null;
  }

  // Test Management
  static Future<List<Map<String, dynamic>>> getAvailableTests() async {
    final db = await database;
    return await db.query(
      'tests',
      where: 'is_active = ?',
      whereArgs: [1],
      orderBy: 'created_at DESC',
    );
  }

  static Future<Map<String, dynamic>?> getTestById(String testId) async {
    final db = await database;
    final result = await db.query(
      'tests',
      where: 'id = ?',
      whereArgs: [testId],
      limit: 1,
    );
    return result.isNotEmpty ? result.first : null;
  }

  static Future<int> insertTest(Map<String, dynamic> testData) async {
    final db = await database;
    return await db.insert(
      'tests',
      testData,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Question Management
  static Future<Map<String, dynamic>?> getQuestion({
    required String testId,
    required int questionNumber,
  }) async {
    final db = await database;
    final result = await db.query(
      'questions',
      where: 'test_id = ? AND question_number = ?',
      whereArgs: [testId, questionNumber],
      limit: 1,
    );
    return result.isNotEmpty ? result.first : null;
  }

  static Future<List<Map<String, dynamic>>> getQuestionsByPart({
    required String testId,
    required int part,
    int? limit,
    int? offset,
  }) async {
    final db = await database;
    return await db.query(
      'questions',
      where: 'test_id = ? AND part = ?',
      whereArgs: [testId, part],
      orderBy: 'question_number ASC',
      limit: limit,
      offset: offset,
    );
  }

  static Future<int> getTotalQuestions(String testId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM questions WHERE test_id = ?',
      [testId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  static Future<int> insertQuestion(Map<String, dynamic> questionData) async {
    final db = await database;
    return await db.insert(
      'questions',
      questionData,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Session Management
  static Future<String> createTestSession({
    required int userId,
    required String testId,
    required String sessionType,
  }) async {
    final db = await database;
    final sessionId = 'session_${DateTime.now().millisecondsSinceEpoch}';
    
    await db.insert('test_sessions', {
      'id': sessionId,
      'user_id': userId,
      'test_id': testId,
      'session_type': sessionType,
      'start_time': DateTime.now().millisecondsSinceEpoch ~/ 1000,
    });
    
    return sessionId;
  }

  static Future<void> saveUserAnswer({
    required String sessionId,
    required int questionId,
    required int selectedAnswerIndex,
    required bool isCorrect,
    int? timeSpentSeconds,
    bool isFlagged = false,
  }) async {
    final db = await database;
    await db.insert(
      'user_answers',
      {
        'session_id': sessionId,
        'question_id': questionId,
        'selected_answer_index': selectedAnswerIndex,
        'is_correct': isCorrect ? 1 : 0,
        'time_spent_seconds': timeSpentSeconds,
        'is_flagged': isFlagged ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<void> completeTestSession({
    required String sessionId,
    required int totalScore,
    int? listeningScore,
    int? readingScore,
    required int correctAnswers,
    required int timeSpentSeconds,
  }) async {
    final db = await database;
    await db.update(
      'test_sessions',
      {
        'end_time': DateTime.now().millisecondsSinceEpoch ~/ 1000,
        'total_score': totalScore,
        'listening_score': listeningScore,
        'reading_score': readingScore,
        'correct_answers': correctAnswers,
        'time_spent_seconds': timeSpentSeconds,
        'is_completed': 1,
      },
      where: 'id = ?',
      whereArgs: [sessionId],
    );
  }

  // User Progress & Stats
  static Future<Map<String, dynamic>> getUserStats(int userId) async {
    final db = await database;
    
    // Get completed sessions
    final sessions = await db.query(
      'test_sessions',
      where: 'user_id = ? AND is_completed = ?',
      whereArgs: [userId, 1],
      orderBy: 'end_time DESC',
    );
    
    if (sessions.isEmpty) {
      return {
        'totalTestsTaken': 0,
        'bestScore': 0,
        'averageScore': 0,
        'currentStreak': 0,
        'totalTimeSpent': 0,
      };
    }
    
    final bestScore = sessions.map((s) => s['total_score'] as int).reduce((a, b) => a > b ? a : b);
    final averageScore = sessions.map((s) => s['total_score'] as int).reduce((a, b) => a + b) / sessions.length;
    final totalTimeSpent = sessions.map((s) => (s['time_spent_seconds'] as int?) ?? 0).reduce((a, b) => a + b);
    
    return {
      'totalTestsTaken': sessions.length,
      'bestScore': bestScore,
      'averageScore': averageScore.round(),
      'currentStreak': await _calculateStreak(db, userId),
      'totalTimeSpent': totalTimeSpent,
    };
  }

  static Future<int> _calculateStreak(Database db, int userId) async {
    // Simple streak calculation - consecutive days with completed sessions
    final recentSessions = await db.query(
      'test_sessions',
      where: 'user_id = ? AND is_completed = ?',
      whereArgs: [userId, 1],
      orderBy: 'end_time DESC',
      limit: 30,
    );
    
    if (recentSessions.isEmpty) return 0;
    
    final now = DateTime.now();
    var streak = 0;
    var lastDate = DateTime.fromMillisecondsSinceEpoch((recentSessions.first['end_time'] as int) * 1000);
    
    for (var session in recentSessions) {
      final sessionDate = DateTime.fromMillisecondsSinceEpoch((session['end_time'] as int) * 1000);
      final daysDiff = now.difference(sessionDate).inDays;
      
      if (daysDiff <= streak + 1) {
        streak++;
      } else {
        break;
      }
    }
    
    return streak;
  }

  // Utility methods
  static Future<void> clearAllData() async {
    final db = await database;
    await db.delete('user_answers');
    await db.delete('test_sessions');
    await db.delete('user_progress');
    await db.delete('users');
  }

  static Future<void> resetDatabase() async {
    final db = await database;
    await db.delete('questions');
    await db.delete('tests');
    await _seedInitialData(db);
  }


  static Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }

  static Future<Map<String, dynamic>?> getUserById(int userId) async {
  final db = await database;
  final result = await db.query(
    'users',
    where: 'id = ?',
    whereArgs: [userId],
    limit: 1,
  );
  return result.isNotEmpty ? result.first : null;
}

static Future<void> updateUserLastLogin(int userId) async {
  final db = await database;
  await db.update(
    'users',
    {'last_login': DateTime.now().millisecondsSinceEpoch ~/ 1000},
    where: 'id = ?',
    whereArgs: [userId],
  );
}

static Future<void> updateUser({
  required int userId,
  String? name,
  String? avatarUrl,
}) async {
  final db = await database;
  final Map<String, dynamic> updates = {};
  
  if (name != null) updates['name'] = name;
  if (avatarUrl != null) updates['avatar_url'] = avatarUrl;
  
  if (updates.isNotEmpty) {
    await db.update(
      'users',
      updates,
      where: 'id = ?',
      whereArgs: [userId],
    );
  }
}

static Future<void> deleteUser(int userId) async {
  final db = await database;
  
  // Delete user data
  await db.delete('user_answers', where: 'session_id IN (SELECT id FROM test_sessions WHERE user_id = ?)', whereArgs: [userId]);
  await db.delete('test_sessions', where: 'user_id = ?', whereArgs: [userId]);
  await db.delete('user_progress', where: 'user_id = ?', whereArgs: [userId]);
  await db.delete('users', where: 'id = ?', whereArgs: [userId]);
}

static Future<void> updateUserPassword(int userId, String newPasswordHash) async {
  final db = await database;
  await db.update(
    'users',
    {'password_hash': newPasswordHash},
    where: 'id = ?',
    whereArgs: [userId],
  );
}
}