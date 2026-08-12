import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../widgets/completion_ring.dart';
import '../widgets/episode_breakdown_bar.dart';

import '../../../providers/auth_provider.dart';
import '../../../providers/profile_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Dengarkan provider secara realtime
    final authProvider = context.watch<AuthProvider>();
    final profile = context.watch<ProfileProvider>();
    final user = authProvider.currentUser;

    // menentukan nama & email (fallback jika data null)
    // Gunakan profile.userProfile?.username dari Firestore, karena user?.displayName seringkali null jika mendaftar dengan email/password
    final displayName = profile.userProfile?.username ?? user?.displayName ?? 'Anime Watcher';
    final email = user?.email ?? 'user@anitrack.com';

    // DEBUG: Jika masih loading, tampilkan loading indicator
    if (profile.isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // DEBUG: Jika ada error saat fetch, tampilkan errornya
    if (profile.errorMessage != null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Text(
              'Error fetch profile:\n${profile.errorMessage}',
              style: const TextStyle(color: Colors.redAccent),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }


    return Scaffold(
      backgroundColor: AppColors.background,

      // APP BAR
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text(
          'My Profile',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.logout_rounded,
              color: AppColors.textPrimary,
            ),
            tooltip: 'Logout',
            onPressed: () async {
              // Panggil fungsi logout dari AuthProvider
              await context.read<AuthProvider>().logout();
            },
          ),
        ],
      ),

      // BODY
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Header Profil
            Row(
              children: [
                const CircleAvatar(
                  radius: 35,
                  backgroundColor: AppColors.surface,
                  backgroundImage: NetworkImage(
                    'https://api.dicebear.com/7.x/avataaars/png?seed=Felix',
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        style: TextStyle(
                          color: AppColors.textSecondary.withValues(alpha: 0.8),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),
            // Kotak Ringkasan (Stat Summary Box)
            Row(
              children: [
                _buildStatBox('Total Anime', profile.totalAnime.toString()),
                const SizedBox(width: 16),
                _buildStatBox('Total Episode', profile.totalEpisodeWatched.toString()),
              ],
            ),
            const SizedBox(height: 40),

            // Lingkaran Tamat
            const Text(
              'Watch Status',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),

            // Memanggil lego 4.9 (Misal: 25 completed dari 45 total = ~55%)
            CompletionRing(percentage: profile.completionPercentage),
            const SizedBox(height: 32),

            // Rincian Episode - lego 4.10
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  EpisodeBreakdownBar(
                    label: 'Watched',
                    value: profile.watchingCount,
                    maxValue: profile.totalAnime > 0 ? profile.totalAnime : 1,
                    barColor: Colors.blueAccent,
                  ),
                  Divider(color: Colors.white12, height: 24),
                  EpisodeBreakdownBar(
                    label: 'Completed',
                    value: profile.completedCount,
                    maxValue: profile.totalAnime > 0 ? profile.totalAnime : 1,
                    barColor: AppColors.success,
                  ),
                  Divider(color: Colors.white12, height: 24),
                  EpisodeBreakdownBar(
                    label: 'Plan to Watch',
                    value: profile.planToWatchCount,
                    maxValue: profile.totalAnime > 0 ? profile.totalAnime : 1,
                    barColor: Colors.orangeAccent,
                  ),
                  Divider(color: Colors.white12, height: 24),
                  EpisodeBreakdownBar(
                    label: 'Dropped',
                    value: profile.droppedCount,
                    maxValue: profile.totalAnime > 0 ? profile.totalAnime : 1,
                    barColor: Colors.redAccent,
                  )
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

Widget _buildStatBox(String title, String value) {
  return Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: AppColors.primaryAccent,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}
