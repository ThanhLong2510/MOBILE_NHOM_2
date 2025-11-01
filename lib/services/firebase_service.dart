import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Firebase Authentication & User Management Service
class FirebaseService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final GoogleSignIn _googleSignIn = GoogleSignIn(); // ✅ Khai báo này

  // =========================
  //    AUTH STATE
  // =========================
  
  /// Current logged-in user
  static User? get currentUser => _auth.currentUser;
  
  /// Current user ID
  static String? get userId => currentUser?.uid;
  
  /// Check if user is logged in
  static bool get isLoggedIn => currentUser != null;
  
  /// Stream of auth state changes
  static Stream<User?> get authStateChanges => _auth.authStateChanges();

  // =========================
  //    AUTHENTICATION
  // =========================
    // ✅ GOOGLE SIGN IN
  static Future<UserCredential> signInWithGoogle() async {
    try {
      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        // User canceled the sign-in
        throw Exception('Google sign-in was cancelled');
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the Google credential
      return await _auth.signInWithCredential(credential);
    } catch (e) {
      throw Exception('Google sign-in failed: $e');
    }
  }

  // ✅ SIGN OUT (cập nhật để logout cả Google)
  static Future<void> signOut() async {
    await _googleSignIn.signOut(); // Sign out from Google
    await _auth.signOut(); // Sign out from Firebase
  }

  /// Sign in with email and password
  static Future<UserCredential> signInWithEmail(
    String email,
    String password,
  ) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      print('✅ Signed in: ${credential.user?.email}');
      return credential;
    } on FirebaseAuthException catch (e) {
      print('❌ Sign in failed: ${e.code}');
      throw _handleAuthException(e);
    }
  }

  /// Sign up with email and password
  static Future<UserCredential> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      // Create user
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update display name
      await credential.user?.updateDisplayName(name);

      // Create user profile in Firestore
      await _createUserProfile(
        userId: credential.user!.uid,
        name: name,
        email: email,
      );

      print('✅ User created: ${credential.user?.email}');
      return credential;
    } on FirebaseAuthException catch (e) {
      print('❌ Sign up failed: ${e.code}');
      throw _handleAuthException(e);
    }
  }

  /// Sign in anonymously (Guest mode)
  static Future<UserCredential> signInAnonymously() async {
    try {
      final credential = await _auth.signInAnonymously();
      
      // Create guest profile
      await _createUserProfile(
        userId: credential.user!.uid,
        name: 'Guest User',
        email: 'guest@toeicapp.com',
        isGuest: true,
      );
      
      print('✅ Signed in anonymously');
      return credential;
    } catch (e) {
      print('❌ Anonymous sign in failed: $e');
      rethrow;
    }
  }

  /// Reset password
  static Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      print('✅ Password reset email sent');
    } on FirebaseAuthException catch (e) {
      print('❌ Reset password failed: ${e.code}');
      throw _handleAuthException(e);
    }
  }

  /// Change password
  static Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final user = currentUser;
      if (user == null || user.email == null) {
        throw Exception('No user logged in');
      }

      // Re-authenticate first
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);

      // Change password
      await user.updatePassword(newPassword);
      print('✅ Password changed');
    } on FirebaseAuthException catch (e) {
      print('❌ Change password failed: ${e.code}');
      throw _handleAuthException(e);
    }
  }

  // =========================
  //    USER PROFILE
  // =========================
  
  /// Create user profile in Firestore
  static Future<void> _createUserProfile({
    required String userId,
    required String name,
    required String email,
    bool isGuest = false,
  }) async {
    await _firestore.collection('users').doc(userId).set({
      'profile': {
        'name': name,
        'email': email,
        'isGuest': isGuest,
        'createdAt': FieldValue.serverTimestamp(),
        'streak': 0,
        'totalTests': 0,
        'lastActive': FieldValue.serverTimestamp(),
      },
      'settings': {
        'soundEnabled': true,
        'notificationsEnabled': true,
        'preferredSpeed': 1.0,
        'theme': 'light',
      },
    });
  }

  /// Get user profile
  static Future<Map<String, dynamic>?> getUserProfile() async {
    if (userId == null) return null;

    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      return doc.data();
    } catch (e) {
      print('❌ Get profile failed: $e');
      return null;
    }
  }

  /// Update user profile
  static Future<void> updateProfile({
    String? name,
    String? email,
    String? photoUrl,
  }) async {
    if (userId == null) return;

    try {
      final updates = <String, dynamic>{};
      
      if (name != null) {
        updates['profile.name'] = name;
        await currentUser?.updateDisplayName(name);
      }
      
      if (email != null) {
        updates['profile.email'] = email;
        await currentUser?.verifyBeforeUpdateEmail(email);
      }
      
      if (photoUrl != null) {
        updates['profile.photoUrl'] = photoUrl;
        await currentUser?.updatePhotoURL(photoUrl);
      }

      if (updates.isNotEmpty) {
        await _firestore.collection('users').doc(userId).update(updates);
        print('✅ Profile updated');
      }
    } catch (e) {
      print('❌ Update profile failed: $e');
      rethrow;
    }
  }

  /// Update user settings
  static Future<void> updateSettings(Map<String, dynamic> settings) async {
    if (userId == null) return;

    try {
      final updates = <String, dynamic>{};
      settings.forEach((key, value) {
        updates['settings.$key'] = value;
      });

      await _firestore.collection('users').doc(userId).update(updates);
      print('✅ Settings updated');
    } catch (e) {
      print('❌ Update settings failed: $e');
      rethrow;
    }
  }

  /// Update last active timestamp
  static Future<void> updateLastActive() async {
    if (userId == null) return;

    try {
      await _firestore.collection('users').doc(userId).update({
        'profile.lastActive': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('❌ Update last active failed: $e');
    }
  }

  // =========================
  //    ERROR HANDLING
  // =========================
  
  static String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email';
      case 'wrong-password':
        return 'Wrong password';
      case 'email-already-in-use':
        return 'Email already in use';
      case 'invalid-email':
        return 'Invalid email address';
      case 'weak-password':
        return 'Password is too weak';
      case 'operation-not-allowed':
        return 'Operation not allowed';
      case 'user-disabled':
        return 'User account has been disabled';
      case 'too-many-requests':
        return 'Too many requests. Try again later';
      case 'network-request-failed':
        return 'Network error. Check your connection';
      default:
        return 'Authentication error: ${e.message}';
    }
  }
}