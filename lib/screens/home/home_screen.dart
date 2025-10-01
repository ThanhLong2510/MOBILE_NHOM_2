// screens/home/home_screen.dart - Fixed version
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  User? currentUser;
  Map<String, dynamic> userStats = {};
  List<Map<String, dynamic>> availableTests = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeData();
    
    // Listen to auth state changes
    AuthService.authStateChanges.listen((user) {
      if (mounted && user != currentUser) {
        setState(() {
          currentUser = user;
        });
        _loadUserData();
      }
    });
  }

  Future<void> _initializeData() async {
    setState(() => isLoading = true);
    
    currentUser = AuthService.currentUser;
    await _loadUserData();
    await _loadAvailableTests();
    
    if (mounted) {
      setState(() => isLoading = false);
    }
  }

  Future<void> _loadUserData() async {
    if (currentUser != null) {
      try {
        userStats = await DatabaseService.getUserStats(currentUser!.id);
      } catch (e) {
        print('Error loading user stats: $e');
        userStats = _getDefaultStats();
      }
    } else {
      userStats = _getDefaultStats();
    }
  }

  Future<void> _loadAvailableTests() async {
    try {
      availableTests = await DatabaseService.getAvailableTests();
    } catch (e) {
      print('Error loading tests: $e');
      availableTests = [];
    }
  }

  Map<String, dynamic> _getDefaultStats() {
    return {
      'totalTestsTaken': 0,
      'bestScore': 0,
      'averageScore': 0,
      'currentStreak': 0,
      'totalTimeSpent': 0,
    };
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF4CAF50), Color(0xFF8BC34A)],
            ),
          ),
          child: Center(
            child: CircularProgressIndicator(color: Colors.white),
          ),
        ),
      );
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF4CAF50),
              Color(0xFF8BC34A),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              _buildHeroSection(),
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                  ),
                  child: Column(
                    children: [
                      _buildUserStats(),
                      Expanded(child: _buildTestList()),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TOEIC Practice',
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                if (currentUser != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Chào mừng, ${currentUser!.name}',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ],
            ),
          ),
          _buildUserButton(),
        ],
      ),
    );
  }

  Widget _buildUserButton() {
    if (currentUser == null) {
      return TextButton(
        onPressed: () => context.push('/login'),
        style: TextButton.styleFrom(
          backgroundColor: Colors.white.withOpacity(0.2),
          foregroundColor: Colors.white,
        ),
        child: Text(
          'Đăng nhập',
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
      );
    }

    return PopupMenuButton<String>(
      child: CircleAvatar(
        backgroundColor: Colors.white.withOpacity(0.2),
        child: Text(
          currentUser!.name.isNotEmpty ? currentUser!.name[0].toUpperCase() : 'U',
          style: GoogleFonts.inter(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'profile',
          child: Row(
            children: [
              Icon(Icons.person_outlined, color: Colors.grey[600]),
              SizedBox(width: 12),
              Text('Hồ sơ'),
            ],
          ),
        ),
        if (currentUser!.isGuest)
          PopupMenuItem(
            value: 'upgrade',
            child: Row(
              children: [
                Icon(Icons.upgrade_outlined, color: Colors.orange),
                SizedBox(width: 12),
                Text('Nâng cấp tài khoản'),
              ],
            ),
          ),
        PopupMenuItem(
          value: 'settings',
          child: Row(
            children: [
              Icon(Icons.settings_outlined, color: Colors.grey[600]),
              SizedBox(width: 12),
              Text('Cài đặt'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'logout',
          child: Row(
            children: [
              Icon(Icons.logout_outlined, color: Colors.red),
              SizedBox(width: 12),
              Text('Đăng xuất', style: TextStyle(color: Colors.red)),
            ],
          ),
        ),
      ],
      onSelected: (value) async {
        switch (value) {
          case 'profile':
            context.push('/profile');
            break;
          case 'upgrade':
            context.push('/upgrade-account');
            break;
          case 'settings':
            context.push('/settings');
            break;
          case 'logout':
            await AuthService.logout();
            if (mounted) context.go('/login');
            break;
        }
      },
    );
  }

  Widget _buildHeroSection() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Luyện thi TOEIC hiệu quả',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2E7D32),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'Chinh phục TOEIC với phương pháp khoa học',
              style: GoogleFonts.inter(
                fontSize: 13,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            _buildFeatureGrid(),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureGrid() {
    final features = [
      {
        'title': 'Thi thử',
        'description': 'Full test 200 câu',
        'icon': Icons.quiz_outlined,
        'color': const Color(0xFF4CAF50),
        'route': '/test-selection',
        'requiresAuth': false,
      },
      {
        'title': 'Luyện Nghe',
        'description': 'Parts 1-4',
        'icon': Icons.headphones_outlined,
        'color': const Color(0xFF2196F3),
        'route': '/listening-practice',
        'requiresAuth': true,
      },
      {
        'title': 'Luyện Đọc',
        'description': 'Parts 5-7',
        'icon': Icons.menu_book_outlined,
        'color': const Color(0xFFFF9800),
        'route': '/reading-practice',
        'requiresAuth': true,
      },
      {
        'title': 'Thống kê',
        'description': 'Phân tích chi tiết',
        'icon': Icons.analytics_outlined,
        'color': const Color(0xFF9C27B0),
        'route': '/analytics',
        'requiresAuth': true,
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.8,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: features.length,
      itemBuilder: (context, index) => _buildFeatureCard(features[index]),
    );
  }

  Widget _buildFeatureCard(Map<String, dynamic> feature) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _navigateToFeature(feature),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(12),
            color: feature['color'].withOpacity(0.05),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                feature['icon'],
                color: feature['color'],
                size: 24,
              ),
              const SizedBox(height: 8),
              Flexible(
                child: Text(
                  feature['title'],
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: feature['color'],
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 2),
              Flexible(
                child: Text(
                  feature['description'],
                  style: GoogleFonts.inter(
                    fontSize: 9,
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserStats() {
    if (currentUser == null) {
      return _buildLoginPrompt();
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: _buildStatItem(
                icon: Icons.quiz,
                title: "Tests đã làm",
                value: "${userStats['totalTestsTaken'] ?? 0}",
                color: const Color(0xFF2196F3),
              ),
            ),
            Container(width: 1, height: 40, color: Colors.grey[300]),
            Expanded(
              child: _buildStatItem(
                icon: Icons.trending_up,
                title: "Điểm cao nhất",
                value: "${userStats['bestScore'] ?? 0}",
                color: const Color(0xFF4CAF50),
              ),
            ),
            Container(width: 1, height: 40, color: Colors.grey[300]),
            Expanded(
              child: _buildStatItem(
                icon: Icons.local_fire_department,
                title: "Streak",
                value: "${userStats['currentStreak'] ?? 0}",
                color: const Color(0xFFFF9800),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginPrompt() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            Icons.person_outline,
            size: 48,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 12),
          Text(
            'Đăng nhập để lưu tiến độ',
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2E7D32),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Theo dõi kết quả, phân tích điểm mạnh/yếu',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => context.push('/login'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Đăng nhập ngay',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 4),
        Flexible(
          child: Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Flexible(
          child: Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 11,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildTestList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Text(
                'Đề thi có sẵn',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
              const Spacer(),
              if (availableTests.length > 3)
                TextButton(
                  onPressed: () => context.push('/test-selection'),
                  child: Text(
                    'Xem tất cả',
                    style: GoogleFonts.inter(
                      color: const Color(0xFF4CAF50),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: availableTests.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: availableTests.length > 3 ? 3 : availableTests.length,
                  itemBuilder: (context, index) {
                    return _buildTestCard(availableTests[index]);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.quiz_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Chưa có đề thi nào',
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Đề thi sẽ được cập nhật sớm',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTestCard(Map<String, dynamic> test) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _startTest(test),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _getTestTypeColor(test['type']).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.quiz,
                    color: _getTestTypeColor(test['type']),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        test['name'] ?? 'Test',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1A1A1A),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${test['total_questions'] ?? 200} câu • ${test['duration_minutes'] ?? 120} phút',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      if (test['description'] != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          test['description'],
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color: Colors.grey[500],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.grey[400],
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    if (currentUser == null) {
      return FloatingActionButton.extended(
        onPressed: () => context.push('/login'),
        backgroundColor: const Color(0xFF4CAF50),
        icon: const Icon(Icons.login, color: Colors.white),
        label: Text(
          'Đăng nhập',
          style: GoogleFonts.inter(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    return FloatingActionButton.extended(
      onPressed: () => context.push('/analytics'),
      backgroundColor: const Color(0xFF4CAF50),
      icon: const Icon(Icons.analytics, color: Colors.white),
      label: Text(
        'Thống kê',
        style: GoogleFonts.inter(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color _getTestTypeColor(String? type) {
    switch (type?.toLowerCase() ?? '') {
      case 'ets':
        return const Color(0xFF2196F3);
      case 'hackers':
        return const Color(0xFFFF9800);
      case 'ybm':
        return const Color(0xFF9C27B0);
      default:
        return const Color(0xFF4CAF50);
    }
  }

  void _navigateToFeature(Map<String, dynamic> feature) {
    final requiresAuth = feature['requiresAuth'] as bool;
    
    if (requiresAuth && currentUser == null) {
      _showLoginPromptDialog();
      return;
    }
    
    context.push(feature['route']);
  }

  void _startTest(Map<String, dynamic> test) {
    context.push('/test', extra: {
      'test': test,
      'mode': 'full_test',
    });
  }

  void _showLoginPromptDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Cần đăng nhập',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Vui lòng đăng nhập để sử dụng tính năng này và lưu tiến độ học tập.',
          style: GoogleFonts.inter(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.push('/login');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4CAF50),
            ),
            child: Text(
              'Đăng nhập',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

}