import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'database_service.dart';

class AuthService {
  static const String _keyCurrentUserId = 'current_user_id';
  static UserModel? _currentUser;

  // Get current logged in user
  static UserModel? get currentUser => _currentUser;

  // Check if user is logged in
  static bool get isLoggedIn => _currentUser != null;

  // Initialize - check if user is logged in
  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt(_keyCurrentUserId);

    if (userId != null) {
      final userData = await DatabaseService.getUserById(userId);
      if (userData != null) {
        _currentUser = UserModel.fromMap(userData);
        
        // Update last login
        await DatabaseService.updateUserLastLogin(userId);
      }
    }
  }

  // Register new user
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      // Check if email already exists
      final existingUser = await DatabaseService.getUserByEmail(email);
      if (existingUser != null) {
        return {
          'success': false,
          'message': 'Email đã được sử dụng',
        };
      }

      // Hash password
      final passwordHash = _hashPassword(password);

      // Create user
      final userId = await DatabaseService.createUser(
        name: name,
        email: email,
        passwordHash: passwordHash,
      );

      // Get created user
      final userData = await DatabaseService.getUserById(userId);
      if (userData == null) {
        return {
          'success': false,
          'message': 'Lỗi tạo tài khoản',
        };
      }

      // Set current user
      _currentUser = UserModel.fromMap(userData);

      // Save to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_keyCurrentUserId, userId);

      return {
        'success': true,
        'message': 'Đăng ký thành công',
        'user': _currentUser,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Lỗi: $e',
      };
    }
  }

  // Login
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      // Get user by email
      final userData = await DatabaseService.getUserByEmail(email);
      if (userData == null) {
        return {
          'success': false,
          'message': 'Email không tồn tại',
        };
      }

      // Check password
      final passwordHash = _hashPassword(password);
      if (userData['password_hash'] != passwordHash) {
        return {
          'success': false,
          'message': 'Mật khẩu không đúng',
        };
      }

      // Set current user
      _currentUser = UserModel.fromMap(userData);

      // Save to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_keyCurrentUserId, _currentUser!.id);

      // Update last login
      await DatabaseService.updateUserLastLogin(_currentUser!.id);

      return {
        'success': true,
        'message': 'Đăng nhập thành công',
        'user': _currentUser,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Lỗi: $e',
      };
    }
  }

  // Logout
  static Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyCurrentUserId);
  }

  // Update user profile
  static Future<bool> updateProfile({
    String? name,
    String? avatarUrl,
  }) async {
    if (_currentUser == null) return false;

    try {
      await DatabaseService.updateUser(
        userId: _currentUser!.id,
        name: name,
        avatarUrl: avatarUrl,
      );

      // Reload user
      final userData = await DatabaseService.getUserById(_currentUser!.id);
      if (userData != null) {
        _currentUser = UserModel.fromMap(userData);
      }

      return true;
    } catch (e) {
      return false;
    }
  }

  // Delete account
  static Future<bool> deleteAccount() async {
    if (_currentUser == null) return false;

    try {
      await DatabaseService.deleteUser(_currentUser!.id);
      await logout();
      return true;
    } catch (e) {
      return false;
    }
  }

  // Hash password
  static String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final hash = sha256.convert(bytes);
    return hash.toString();
  }

  // Guest login
  static Future<Map<String, dynamic>> loginAsGuest() async {
    try {
      final guestName = 'Guest_${DateTime.now().millisecondsSinceEpoch}';
      final guestEmail = 'guest_${DateTime.now().millisecondsSinceEpoch}@toeic.app';

      final userId = await DatabaseService.createUser(
        name: guestName,
        email: guestEmail,
        isGuest: true,
      );

      final userData = await DatabaseService.getUserById(userId);
      if (userData == null) {
        return {
          'success': false,
          'message': 'Lỗi tạo tài khoản khách',
        };
      }

      _currentUser = UserModel.fromMap(userData);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_keyCurrentUserId, userId);

      return {
        'success': true,
        'message': 'Đăng nhập với tài khoản khách',
        'user': _currentUser,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Lỗi: $e',
      };
    }
  }
}