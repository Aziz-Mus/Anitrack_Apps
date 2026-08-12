import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/pill_chip.dart';
import '../widgets/watchlist_horizontal_card.dart';
import '../../../providers/watchlist_provider.dart';
import '../../../models/watchlist_item_model.dart';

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
  String _selectedStatus = "All";

  @override
  Widget build(BuildContext context) {
    // Aktifkan: Ambil UID pengguna saat ini
    final uid = FirebaseAuth.instance.currentUser?.uid;

    // Aktifkan: Dengarkan perubahan data langsung dari watchlistProvider
    final watchlistProvider = context.watch<WatchlistProvider>();
    final filteredList = watchlistProvider.filteredWathclist;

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
          SizedBox(
            height: 60,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: _statusOptions.length,
              itemBuilder: (context, index) {
                final status = _statusOptions[index];
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: PillChip(
                    label: status,
                    isSelected: status == _selectedStatus,
                    onTap: () {
                      setState(() {
                        _selectedStatus = status;
                      });
                      context.read<WatchlistProvider>().setStatusFilter(status);
                    },
                  ),
                );
              },
            ),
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
                      return Dismissible(
                        key: Key(item.malId.toString()),
                        direction: DismissDirection.endToStart,

                        // Background merah yang muncul saat di geser
                        background: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.redAccent,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 24),
                          child: const Icon(
                            Icons.delete_outline,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),

                        // Aksi yang terjadi saat kartu benar-benar terhapus
                        onDismissed: (direction) {
                          if (uid != null) {
                            final deleteItem = item;

                            context
                                .read<WatchlistProvider>()
                                .deleteFromWatchlist(uid, item.malId);

                            ScaffoldMessenger.of(context).clearSnackBars();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  '${deleteItem.title} has deleted',
                                  style: const TextStyle(
                                    color: AppColors.primaryAccent,
                                  ),
                                ),
                                backgroundColor: AppColors.surface,
                                duration: const Duration(seconds: 4),
                                action: SnackBarAction(
                                  label: "UNDO",
                                  textColor: AppColors.primaryAccent,
                                  onPressed: () {
                                    context
                                        .read<WatchlistProvider>()
                                        .restoreToWatch(uid, deleteItem);
                                  },
                                ),
                              ),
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
                              if (item.status == WatchStatus.completed && newCount < item.totalEpisodes) {
                                context.read<WatchlistProvider>().updateStatus(uid, item.malId, 'Watching');
                              }
                            }
                          },
                          onStatusChange: (newStatus) {
                            if (uid != null) {
                              // AKTIFKAN: ubah status anime
                              context.read<WatchlistProvider>().updateStatus(
                                uid,
                                item.malId,
                                newStatus,
                              );
                            }
                          },
                          onDelete: () {
                            if (uid != null) {
                              // AKTIFKAN: Hapus lewat menu titip tiga
                              context
                                  .read<WatchlistProvider>()
                                  .deleteFromWatchlist(uid, item.malId);
                            }
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
