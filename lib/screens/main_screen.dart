import 'package:flutter/material.dart';
import 'package:convex_bottom_bar/convex_bottom_bar.dart';
import '../config/colors.dart';
import '../services/auth_service.dart';
import 'home/home_screen.dart';
import 'practice/practice_screen.dart';
import 'statistics/statistics_screen.dart';
import 'history/history_screen.dart';
import 'profile/profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with WidgetsBindingObserver {
  int _selectedIndex = 0;
  
  // Keys để force rebuild screens
  
  final GlobalKey<ProfileScreenState> _profileKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Refresh khi app quay lại foreground
      setState(() {});
    }
  }

  // Rebuild screens khi cần
  void _refreshScreens() {
    setState(() {});
  }

  List<Widget> get _screens => [
    const HomeScreen(),
    const PracticeScreen(),
    const StatisticsScreen(),
    const HistoryScreen(),
    ProfileScreen(
      key: _profileKey,
      onLoginSuccess: _refreshScreens, // ← Callback để refresh
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: ConvexAppBar(
        style: TabStyle.reactCircle,
        backgroundColor: AppColors.primary,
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
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }
}