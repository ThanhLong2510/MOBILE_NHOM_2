// lib/screens/main_screen.dart
import 'package:flutter/material.dart';
import 'package:convex_bottom_bar/convex_bottom_bar.dart';
import 'package:firebase_auth/firebase_auth.dart'; // dùng nếu bạn chưa có FirebaseService
import '../config/colors.dart';

// Screens
import 'home/home_screen.dart';
import 'practice/practice_screen.dart';
import 'statistics/statistics_screen.dart';
import 'history/history_screen.dart';
import 'auth/profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with WidgetsBindingObserver {
  int _selectedIndex = 0;

  // Duy trì danh sách màn hình 1 lần (tránh rebuild mỗi frame)
  late final List<Widget> _screens = const [
    HomeScreen(),
    PracticeScreen(),
    StatisticsScreen(),
    HistoryScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Nếu đã có FirebaseService.authStateChanges thì dùng cái đó.
    // Nếu chưa, dùng trực tiếp FirebaseAuth:
    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (!mounted) return;
      setState(() {
        // cập nhật UI theo trạng thái đăng nhập (nếu cần)
      });
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      setState(() {}); // refresh nhẹ khi quay lại app
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _selectedIndex,
          children: _screens,
        ),
      ),
      bottomNavigationBar: ConvexAppBar(
        style: TabStyle.reactCircle,
        backgroundColor: AppColors.primary, // đảm bảo AppColors.primary tồn tại
        activeColor: Colors.white,
        color: Colors.white70,
        height: 60,
        elevation: 8,
        items: const [
          TabItem(icon: Icons.home_rounded, title: 'Home'),
          TabItem(icon: Icons.school_rounded, title: 'Practice'),
          TabItem(icon: Icons.bar_chart_rounded, title: 'Stats'),
          TabItem(icon: Icons.history_rounded, title: 'History'),
          TabItem(icon: Icons.person_rounded, title: 'Profile'),
        ],
        initialActiveIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
      ),
    );
  }
}
