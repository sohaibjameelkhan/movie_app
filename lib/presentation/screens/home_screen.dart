import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../widgets/bottom_navigation_bar.dart';
import 'dashboard_screen.dart';
import 'watch_screen.dart';

/// Main home screen with bottom navigation
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          DashboardScreen(),
          WatchScreen(),
          _MediaLibraryScreen(),
          _MoreScreen(),
        ],
      ),
      bottomNavigationBar: CustomBottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}

class _MediaLibraryScreen extends StatelessWidget {
  const _MediaLibraryScreen();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Media Library',
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 20,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

class _MoreScreen extends StatelessWidget {
  const _MoreScreen();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'More',
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 20,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
