import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/coral_progress_bar.dart';
import '../../../models/watchlist_item_model.dart';

class WatchlistHorizontalCard extends StatelessWidget {
  final WatchlistItemModel item; // Data anime
  final VoidCallback onAddProgress; // Action +
  final VoidCallback onRemoveProgress; // Action -
  final Function(String) onStatusChange; // Action new status
  final VoidCallback onDelete; // Action Delete

  const WatchlistHorizontalCard({
    super.key,
    required this.item,
    required this.onAddProgress,
    required this.onRemoveProgress,
    required this.onStatusChange,
    required this.onDelete,
  });

  Color _getStatusColor(WatchStatus status) {
    switch (status) {
      case WatchStatus.watching:
        return Colors.blueAccent;
      case WatchStatus.completed:
        return AppColors.success;
      case WatchStatus.planToWatch:
        return Colors.orangeAccent;
      case WatchStatus.dropped:
        return Colors.redAccent;
    }
  }

  String _getStatusText(WatchStatus status) {
    switch (status) {
      case WatchStatus.watching:
        return 'Watching';
      case WatchStatus.completed:
        return 'Completed';
      case WatchStatus.planToWatch:
        return 'Plan to Watch';
      case WatchStatus.dropped:
        return 'Dropped';
    }
  }

  @override
  Widget build(BuildContext context) {
    // 1. Matematika progress bar (cegah pembagian dengan nol)
    double progress = 0.0;
    if (item.totalEpisodes > 0) {
      progress = item.watchedEpisodes / item.totalEpisodes;
      if (progress > 1.0) progress = 1.0;
    }

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Stack(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // KIRI: Gambar poster (Lingkaran)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  item.imageUrl,
                  width: 70,
                  height: 90,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 16),

              // TENGAH: Info Anime
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 180,
                      child: Text(
                        item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),
                    CoralProgressBar(progress: progress),
                    const SizedBox(height: 10),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Teks Counter Episode
                        Text(
                          'Ep ${item.watchedEpisodes} / ${item.totalEpisodes > 0 ? item.totalEpisodes : '?'}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        // Tombol - dan + selalu tampil, blur jika tidak bisa diklik
                        Row(
                          children: [
                            // Tombol Kurang: aktif jika watchedEpisodes > 0
                            Opacity(
                              opacity:
                                  (item.watchedEpisodes > 0 &&
                                      item.status != WatchStatus.dropped)
                                  ? 1.0
                                  : 0.35,
                              child: GestureDetector(
                                onTap:
                                    (item.watchedEpisodes > 0 &&
                                        item.status != WatchStatus.dropped)
                                    ? onRemoveProgress
                                    : null,
                                child: const Icon(
                                  Icons.remove_circle_outline,
                                  color: AppColors.textSecondary,
                                  size: 20,
                                ),
                              ),
                            ),
                            const SizedBox(width: 20),
                            // Tombol Tambah: aktif jika bukan completed/dropped
                            Opacity(
                              opacity:
                                  (item.status != WatchStatus.completed &&
                                      item.status != WatchStatus.dropped)
                                  ? 1.0
                                  : 0.35,
                              child: GestureDetector(
                                onTap:
                                    (item.status != WatchStatus.completed &&
                                        item.status != WatchStatus.dropped)
                                    ? onAddProgress
                                    : null,
                                child: const Icon(
                                  Icons.add_circle_outline,
                                  color: AppColors.primaryAccent,
                                  size: 20,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // KANAN: Action Button (Hanya Menu)
              Padding(
                padding: const EdgeInsets.only(
                  top: 16.0,
                ), // Beri ruang agar tidak tumpang tindih dengan badge
                child: PopupMenuButton<String>(
                  icon: const Icon(
                    Icons.more_vert,
                    color: AppColors.textSecondary,
                  ),
                  color: AppColors.background,
                  // Saat user memilih salah satu menu
                  onSelected: (String value) {
                    if (value == 'Hapus') {
                      onDelete();
                    } else {
                      onStatusChange(value);
                    }
                  },

                  // Daftar item di dalam menu
                  itemBuilder: (BuildContext context) => [
                    const PopupMenuItem(
                      value: 'Watching',
                      child: Text(
                        'Set to Watching',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'Completed',
                      child: Text(
                        'Set to Completed',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'Plan to Watch',
                      child: Text(
                        'Set to Plan to Watch',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'Dropped',
                      child: Text(
                        'Set to Dropped',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                    const PopupMenuDivider(),
                    const PopupMenuItem(
                      value: 'Hapus',
                      child: Text(
                        'Delete',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Badge di pojok kanan atas
        Positioned(
          top: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _getStatusColor(item.status),
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(16),
                bottomLeft: Radius.circular(16),
              ),
            ),
            child: Text(
              _getStatusText(item.status),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
      ),   // closes Stack
    );     // closes Material
  }
}
