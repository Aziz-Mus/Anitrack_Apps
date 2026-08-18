import 'package:anitrack/core/widgets/app_confirm_dialog.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/constants/app_colors.dart';
import '../widgets/watchlist_horizontal_card.dart';
import '../../../providers/watchlist_provider.dart';
import '../../../models/watchlist_item_model.dart';
import '../widgets/status_filter_bar.dart';
import '../../../core/widgets/app_snackbar.dart';

class WatchlistScreen extends StatefulWidget {
  const WatchlistScreen({super.key});

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  // Opsi status filter
  final List<String> _statusOptions = [
    "All",
    "Watching",
    "Plan to Watch",
    "Completed",
    "Dropped",
  ];

  @override
  Widget build(BuildContext context) {
    // Aktifkan: Ambil UID pengguna saat ini
    final uid = FirebaseAuth.instance.currentUser?.uid;

    // Aktifkan: Dengarkan perubahan data langsung dari watchlistProvider
    final watchlistProvider = context.watch<WatchlistProvider>();
    final filteredList = watchlistProvider.filteredWathclist;
    final selectedStatus = watchlistProvider.selectedStatusFilter;

    return Scaffold(
      backgroundColor: AppColors.background,

      // App Bar
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text(
          'My Watchlist',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      // Body
      body: Column(
        children: [
          // Status filter bar (Horizontal Scroll)
          StatusFilterBar(
            statusOptions: _statusOptions,
            selectedStatus: selectedStatus,
            onStatusSelected: (status) =>
                context.read<WatchlistProvider>().setStatusFilter(status),
          ),

          // Konten List View
          Expanded(
            child: filteredList.isEmpty
                // Jika data kosong
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.folder_open_rounded,
                          size: 80,
                          color: AppColors.textSecondary.withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "There are no anime here yet",
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  )
                // Jika ada data
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    itemCount: filteredList.length,
                    itemBuilder: (context, index) {
                      final item = filteredList[index];

                      // DISMISSIBLE: Komponen pembungkus untuk fitur Swipe-to-Delete
                      // Trick: Gunakan Stack eksternal agar background merah bisa benar-benar
                      // di-borderRadius tanpa terikat oleh rendering internal Dismissible.
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Stack(
                          children: [
                            // LAYER 1 (Bawah): Panel merah yang sudah membulat, selalu visible di belakang card
                            Positioned.fill(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Container(
                                  color: Colors.redAccent,
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 24),
                                  child: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.white,
                                    size: 32,
                                  ),
                                ),
                              ),
                            ),

                            // LAYER 2 (Atas): Dismissible yang menggeser card
                            Dismissible(
                              key: Key(item.malId.toString()),
                              direction: DismissDirection.endToStart,

                              // Background transparan — visual sudah ditangani Stack di bawah
                              background: const SizedBox.shrink(),

                              // Aksi yang terjadi saat kartu benar-benar terhapus
                              onDismissed: (direction) {
                                if (uid != null) {
                                  final deleteItem = item;
                                  context
                                      .read<WatchlistProvider>()
                                      .deleteFromWatchlist(uid, item.malId);
                                  AppSnackBar.show(
                                    context,
                                    message:
                                        '${deleteItem.title} has been deleted',
                                    type: SnackBarType.info,
                                    actionLabel: 'UNDO',
                                    onAction: () {
                                      context
                                          .read<WatchlistProvider>()
                                          .restoreToWatch(uid, deleteItem);
                                    },
                                  );
                                }
                              },

                              child: WatchlistHorizontalCard(
                                item: item,
                                onAddProgress: () {
                                  if (uid != null) {
                                    // AKTIFKAN: Tambah +1 episode tontonan
                                    final newCount = item.watchedEpisodes + 1;

                                    if (item.totalEpisodes > 0 &&
                                        newCount > item.totalEpisodes) {
                                      return;
                                    }

                                    context
                                        .read<WatchlistProvider>()
                                        .updateEpisodeProgress(
                                          uid,
                                          item.malId,
                                          newCount,
                                        );
                                  }
                                },
                                onRemoveProgress: () {
                                  if (uid != null) {
                                    // AKTIFKAN: Kurangi -1 episode tontonan
                                    if (item.watchedEpisodes <= 0) return;

                                    final newCount = item.watchedEpisodes - 1;

                                    context
                                        .read<WatchlistProvider>()
                                        .updateEpisodeProgress(
                                          uid,
                                          item.malId,
                                          newCount,
                                        );

                                    // Jika sebelumnya sudah 'completed', kembalikan status ke 'watching'
                                    if (item.status == WatchStatus.completed &&
                                        newCount < item.totalEpisodes) {
                                      context
                                          .read<WatchlistProvider>()
                                          .updateStatus(
                                            uid,
                                            item.malId,
                                            'Watching',
                                          );
                                    }
                                  }
                                },
                                onStatusChange: (newStatus) {
                                  if (uid != null) {
                                    // AKTIFKAN: ubah status anime
                                    context
                                        .read<WatchlistProvider>()
                                        .updateStatus(
                                          uid,
                                          item.malId,
                                          newStatus,
                                        );
                                  }
                                },
                                onDelete: () {
                                  if (uid != null) {
                                    // AKTIFKAN: Hapus lewat menu titip tiga
                                    final deleteItem = item;
                                    AppConfirmDialog.show(
                                      context: context,
                                      title: "Delete Anime",
                                      message:
                                          'Are yoru sure delete this anime?\n"${item.title}"',
                                      confirmLabel: "Delete",
                                      onConfirm: () {
                                        context
                                            .read<WatchlistProvider>()
                                            .deleteFromWatchlist(
                                              uid,
                                              item.malId,
                                            );

                                        AppSnackBar.show(
                                          context,
                                          message:
                                              '${deleteItem.title} has been deleted',
                                          type: SnackBarType.info,
                                        );
                                      },
                                    );
                                  }
                                },
                              ), // closes WatchlistHorizontalCard
                            ), // closes Dismissible
                          ],
                        ), // closes Stack
                      ); // closes Padding
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
