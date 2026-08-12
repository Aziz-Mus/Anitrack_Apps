import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../features/season/screens/season_screen.dart';
import '../features/watchlist/screens/watchlist_screen.dart';
import '../features/profile/screens/profile_screen.dart';

import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../providers/watchlist_provider.dart';
import '../providers/profile_provider.dart';

class MainNavWrapper extends StatefulWidget {
  const MainNavWrapper({super.key});

  @override
  State<MainNavWrapper> createState() => _MainNavWrapperState();
}

class _MainNavWrapperState extends State<MainNavWrapper> {
  // Menyimpan index tab yang sedang aktif (0 = Season, 1 = Watchlist, 2 = Profile)
  int _selectedIndex = 0;

  // Daftar layar yang akan ditampilkan (harus beurutan)
  final List<Widget> _screens = const [
    SeasonScreen(),
    WatchlistScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        context.read<WatchlistProvider>().listenToWatchlist(uid);
        context.read<ProfileProvider>().fetchUserProfile(uid);
      }
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      // IndexedStack menumpuk semua layar, tapi hanya menampilkan index yang dipilih
      body: IndexedStack(index: _selectedIndex, children: _screens),

      // Custom bottom Navigation Bar Bergaya Pill
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.background,
          border: Border(
            top: BorderSide(
              color: AppColors.surface,
              width: 1.5,
            ), // Garis batas atas
          ),
        ),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
                _buildNavItem(icon: Icons.movie_filter_outlined, label: "Season", index: 0),
                _buildNavItem(icon: Icons.bookmark_outline, label: "Watchlist", index: 1),
                _buildNavItem(icon: Icons.person_outline, label: "Profile", index: 2)
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
  }) {
    final isSelected = _selectedIndex == index;

    return GestureDetector(
        onTap: () => _onItemTapped(index),
        child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
                // Jika terpilih, munculkan background bentuk pill warna Coral
                color: isSelected ? AppColors.primaryAccent.withValues(alpha: 0.15) : Colors.transparent,
                borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                    Icon(
                        icon,
                        color: isSelected ? AppColors.primaryAccent : AppColors.textSecondary,
                        size: 24,
                    ),
                    // Jika terpilih, munculkan teks labelnya
                    if (isSelected) ...[
                        const SizedBox(width: 8),
                        Text(
                            label,
                            style: const TextStyle(
                                color: AppColors.primaryAccent,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                            ),
                        )
                    ]
                ],
            ),
        ), 
    );
  }
}
