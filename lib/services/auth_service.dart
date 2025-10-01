// auth_service.dart
import 'package:crypto/crypto.dart';
import 'package:sqflite/sqflite.dart';
import 'dart:convert';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'database_service.dart';

class AuthService {
  static const String _currentUserKey = 'current_user_id';
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _isGuestKey = 'is_guest';

  static User? _currentUser;
  static final StreamController<User?> _authStateController = StreamController<User?>.broadcast();

  // Auth state stream
  static Stream<User?> get authStateChanges => _authStateController.stream;
  static User? get currentUser => _currentUser;
  static bool get isLoggedIn => _currentUser != null;
  static bool get isGuest => _currentUser?.isGuest ?? false;

  // Initialize auth state on app startup
  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt(_currentUserKey);
    final isLoggedIn = prefs.getBool(_isLoggedInKey) ?? false;

    if (isLoggedIn && userId != null) {
      await _loadCurrentUser(userId);
    }
  }

  // Register new user
  static Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      // Validate input
      final validation = _validateInput(email: email, password: password, name: name);
      if (!validation.isSuccess) {
        return validation;
      }

      // Check if user already exists
      final existingUser = await DatabaseService.getUserByEmail(email);
      if (existingUser != null) {
        return AuthResult(
          isSuccess: false,
          message: 'Email này đã được sử dụng. Vui lòng chọn email khác.',
        );
      }

      // Hash password
      final passwordHash = _hashPassword(password);

      // Create user in database
      final userId = await DatabaseService.createUser(
        name: name,
        email: email,
        passwordHash: passwordHash,
        isGuest: false,
      );

      // Create user object
      _currentUser = User(
        id: userId,
        name: name,
        email: email,
        isGuest: false,
        createdAt: DateTime.now(),
        lastLogin: DateTime.now(),
      );

      // Save auth state
      await _saveAuthState(userId, false);

      // Initialize user progress
      await _initializeUserProgress(userId);

      // Notify listeners
      _authStateController.add(_currentUser);

      return AuthResult(
        isSuccess: true,
        message: 'Đăng ký thành công!',
        user: _currentUser,
      );
    } catch (e) {
      return AuthResult(
        isSuccess: false,
        message: 'Có lỗi xảy ra khi đăng ký: ${e.toString()}',
      );
    }
  }

  // Login with email and password
  static Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    try {
      // Validate input
      final validation = _validateInput(email: email, password: password);
      if (!validation.isSuccess) {
        return validation;
      }

      // Get user from database
      final userData = await DatabaseService.getUserByEmail(email);
      if (userData == null) {
        return AuthResult(
          isSuccess: false,
          message: 'Email không tồn tại trong hệ thống.',
        );
      }

      // Check password
      final passwordHash = _hashPassword(password);
      if (userData['password_hash'] != passwordHash) {
        return AuthResult(
          isSuccess: false,
          message: 'Mật khẩu không đúng.',
        );
      }

      // Create user object
      _currentUser = User.fromMap(userData);

      // Update last login
      await _updateLastLogin(_currentUser!.id);

      // Save auth state
      await _saveAuthState(_currentUser!.id, false);

      // Notify listeners
      _authStateController.add(_currentUser);

      return AuthResult(
        isSuccess: true,
        message: 'Đăng nhập thành công!',
        user: _currentUser,
      );
    } catch (e) {
      return AuthResult(
        isSuccess: false,
        message: 'Có lỗi xảy ra khi đăng nhập: ${e.toString()}',
      );
    }
  }

  // Continue as guest
  static Future<AuthResult> continueAsGuest() async {
    try {
      final guestName = 'Guest_${DateTime.now().millisecondsSinceEpoch}';
      final guestEmail = 'guest_${DateTime.now().millisecondsSinceEpoch}@temp.com';

      // Create guest user
      final userId = await DatabaseService.createUser(
        name: guestName,
        email: guestEmail,
        isGuest: true,
      );

      _currentUser = User(
        id: userId,
        name: 'Khách',
        email: guestEmail,
        isGuest: true,
        createdAt: DateTime.now(),
        lastLogin: DateTime.now(),
      );

      // Save auth state
      await _saveAuthState(userId, true);

      // Initialize user progress
      await _initializeUserProgress(userId);

      // Notify listeners
      _authStateController.add(_currentUser);

      return AuthResult(
        isSuccess: true,
        message: 'Tiếp tục với tài khoản khách',
        user: _currentUser,
      );
    } catch (e) {
      return AuthResult(
        isSuccess: false,
        message: 'Có lỗi xảy ra: ${e.toString()}',
      );
    }
  }

  // Logout
  static Future<void> logout() async {
    _currentUser = null;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
    await prefs.remove(_isLoggedInKey);
    await prefs.remove(_isGuestKey);

    _authStateController.add(null);
  }

  // Convert guest to regular account
  static Future<AuthResult> upgradeGuestAccount({
    required String name,
    required String email,
    required String password,
  }) async {
    if (_currentUser == null || !_currentUser!.isGuest) {
      return AuthResult(
        isSuccess: false,
        message: 'Không có tài khoản khách để nâng cấp',
      );
    }

    try {
      // Validate input
      final validation = _validateInput(email: email, password: password, name: name);
      if (!validation.isSuccess) {
        return validation;
      }

      // Check if email exists
      final existingUser = await DatabaseService.getUserByEmail(email);
      if (existingUser != null && existingUser['id'] != _currentUser!.id) {
        return AuthResult(
          isSuccess: false,
          message: 'Email này đã được sử dụng',
        );
      }

      // Update guest account to regular account
      final db = await DatabaseService.database;
      await db.update(
        'users',
        {
          'name': name,
          'email': email,
          'password_hash': _hashPassword(password),
          'is_guest': 0,
        },
        where: 'id = ?',
        whereArgs: [_currentUser!.id],
      );

      // Update current user
      _currentUser = _currentUser!.copyWith(
        name: name,
        email: email,
        isGuest: false,
      );

      // Update auth state
      await _saveAuthState(_currentUser!.id, false);

      // Notify listeners
      _authStateController.add(_currentUser);

      return AuthResult(
        isSuccess: true,
        message: 'Nâng cấp tài khoản thành công!',
        user: _currentUser,
      );
    } catch (e) {
      return AuthResult(
        isSuccess: false,
        message: 'Có lỗi xảy ra khi nâng cấp tài khoản: ${e.toString()}',
      );
    }
  }

  // Private helper methods
  static AuthResult _validateInput({
    required String email,
    required String password,
    String? name,
  }) {
    if (email.isEmpty) {
      return AuthResult(isSuccess: false, message: 'Vui lòng nhập email');
    }

    if (!_isValidEmail(email)) {
      return AuthResult(isSuccess: false, message: 'Email không đúng định dạng');
    }

    if (password.isEmpty) {
      return AuthResult(isSuccess: false, message: 'Vui lòng nhập mật khẩu');
    }

    if (password.length < 6) {
      return AuthResult(isSuccess: false, message: 'Mật khẩu phải có ít nhất 6 ký tự');
    }

    if (name != null && name.isEmpty) {
      return AuthResult(isSuccess: false, message: 'Vui lòng nhập tên');
    }

    return AuthResult(isSuccess: true, message: 'Validation passed');
  }

  static bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  static String _hashPassword(String password) {
    var bytes = utf8.encode(password + 'toeic_salt_2024'); // Add salt
    var digest = sha256.convert(bytes);
    return digest.toString();
  }

  static Future<void> _saveAuthState(int userId, bool isGuest) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_currentUserKey, userId);
    await prefs.setBool(_isLoggedInKey, true);
    await prefs.setBool(_isGuestKey, isGuest);
  }

  static Future<void> _loadCurrentUser(int userId) async {
    final db = await DatabaseService.database;
    final userData = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
      limit: 1,
    );

    if (userData.isNotEmpty) {
      _currentUser = User.fromMap(userData.first);
      _authStateController.add(_currentUser);
    }
  }

  static Future<void> _updateLastLogin(int userId) async {
    final db = await DatabaseService.database;
    await db.update(
      'users',
      {'last_login': DateTime.now().millisecondsSinceEpoch ~/ 1000},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  static Future<void> _initializeUserProgress(int userId) async {
    try {
      final db = await DatabaseService.database;
      
      // Initialize progress for each skill type
      final skillTypes = ['listening', 'reading', 'full_test'];
      
      for (String skillType in skillTypes) {
        await db.insert(
          'user_progress',
          {
            'user_id': userId,
            'skill_type': skillType,
            'total_questions_attempted': 0,
            'total_correct': 0,
            'best_score': 0,
            'average_score': 0.0,
            'current_streak': 0,
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }

      // Initialize progress for individual parts
      for (int part = 1; part <= 7; part++) {
        final skillType = part <= 4 ? 'listening' : 'reading';
        await db.insert(
          'user_progress',
          {
            'user_id': userId,
            'skill_type': skillType,
            'part_number': part,
            'total_questions_attempted': 0,
            'total_correct': 0,
            'best_score': 0,
            'average_score': 0.0,
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
    } catch (e) {
      print('Error initializing user progress: $e');
      // Don't throw error, just log it
    }
  }

  static Future<void> dispose() async {
    await _authStateController.close();
  }
}

// User model
class User {
  final int id;
  final String name;
  final String email;
  final bool isGuest;
  final String? avatarUrl;
  final DateTime createdAt;
  final DateTime lastLogin;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.isGuest = false,
    this.avatarUrl,
    required this.createdAt,
    required this.lastLogin,
  });

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      name: map['name'],
      email: map['email'],
      isGuest: map['is_guest'] == 1,
      avatarUrl: map['avatar_url'],
      createdAt: DateTime.fromMillisecondsSinceEpoch((map['created_at'] as int) * 1000),
      lastLogin: DateTime.fromMillisecondsSinceEpoch((map['last_login'] as int) * 1000),
    );
  }

  User copyWith({
    String? name,
    String? email,
    bool? isGuest,
    String? avatarUrl,
  }) {
    return User(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      isGuest: isGuest ?? this.isGuest,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt,
      lastLogin: lastLogin,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'is_guest': isGuest ? 1 : 0,
      'avatar_url': avatarUrl,
      'created_at': createdAt.millisecondsSinceEpoch ~/ 1000,
      'last_login': lastLogin.millisecondsSinceEpoch ~/ 1000,
    };
  }
}

// Auth result model
class AuthResult {
  final bool isSuccess;
  final String message;
  final User? user;

  AuthResult({
    required this.isSuccess,
    required this.message,
    this.user,
  });
}