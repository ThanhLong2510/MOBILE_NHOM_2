class UserModel {
  final int id;
  final String name;
  final String email;
  final String? avatarUrl;
  final DateTime createdAt;
  final DateTime? lastLogin;
  final bool isGuest;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.avatarUrl,
    required this.createdAt,
    this.lastLogin,
    this.isGuest = false,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as int,
      name: map['name'] as String,
      email: map['email'] as String,
      avatarUrl: map['avatar_url'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (map['created_at'] as int) * 1000,
      ),
      lastLogin: map['last_login'] != null
          ? DateTime.fromMillisecondsSinceEpoch(
              (map['last_login'] as int) * 1000,
            )
          : null,
      isGuest: (map['is_guest'] as int) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'avatar_url': avatarUrl,
      'created_at': createdAt.millisecondsSinceEpoch ~/ 1000,
      'last_login': lastLogin?.millisecondsSinceEpoch ?? 0 ~/ 1000,
      'is_guest': isGuest ? 1 : 0,
    };
  }

  // Get initials for avatar
  String get initials {
    final names = name.split(' ');
    if (names.length >= 2) {
      return '${names[0][0]}${names[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : 'U';
  }

  // Get display name
  String get displayName => name.isEmpty ? 'User' : name;
}