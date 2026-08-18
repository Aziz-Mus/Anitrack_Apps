import 'package:anitrack/models/watchlist_item_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/app_error_view.dart';
import '../widgets/anime_grid_card.dart';
import '../../../models/anime_models.dart';
import '../../../providers/season_provider.dart';
import '../../../providers/watchlist_provider.dart';
import '../widgets/genre_filter_bar.dart';
import '../../../core/widgets/anime_grid_shimmer.dart';

class SeasonScreen extends StatefulWidget {
  const SeasonScreen({super.key});

  @override
  State<SeasonScreen> createState() => _SeasonScreenState();
}

class _SeasonScreenState extends State<SeasonScreen> {
  // Data Dummy Sementara (Genre)
  final List<String> _Genres = [
    "All Shows",
    "Action",
    "Adventure",
    "Sports",
    "Comedy",
    "Romance",
    "Racing",
    "Mystery",
    "Drama",
    "Slice of Life",
    "Sci-Fi",
  ];
  // String _selectedGenre = "All Shows";

  @override
  void initState() {
    super.initState();
    // Fetch on Mount (Ambil data Jikan API saat layar pertama dibuka)
    Future.microtask(() {
      context.read<SeasonProvider>().fetchSeasonalAnime();
    });
  }

  String _getCurrentSeasonTitle() {
    final now = DateTime.now();
    final year = now.year;
    String season;

    switch (now.month) {
      case 12:
      case 1:
      case 2:
        season = "Winter";
        break;
      case 3:
      case 4:
      case 5:
        season = "Spring";
        break;
      case 6:
      case 7:
      case 8:
        season = "Summer";
        break;
      default:
        season = "Fall";
    }
    return 'Anime Season - $season $year';
  }

  @override
  Widget build(BuildContext context) {
    // Pantau genre yang sedang dipilih langsung dari Provider
    final selectedGenre = context.watch<SeasonProvider>().selectedGenreFilter;
    final watchlist = context.watch<WatchlistProvider>().fullWatchlist;
    return Scaffold(
      backgroundColor: AppColors.background,

      // App Bar
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text(
          _getCurrentSeasonTitle(),
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: AppColors.textPrimary),
            onPressed: () {
              final animeList = context
                  .read<SeasonProvider>()
                  .filteredAnimeList;
              showSearch(
                context: context,
                delegate: AnimeSearchDelegate(animeList: animeList),
              );
            },
          ),
        ],
      ),

      // BODY
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. GENRE FILTER BAR (Sticky di bawah AppBar)
          GenreFilterBar(
            genres: _Genres,
            selectedGenre: selectedGenre,
            onGenreSelected: (genre) =>
                context.read<SeasonProvider>().setGenreFilter(genre),
          ),

          // 2. Konten Utama
          Expanded(
            child: RefreshIndicator(
              color: AppColors.primaryAccent,
              backgroundColor: AppColors.surface,
              onRefresh: () async {
                await context.read<SeasonProvider>().fetchSeasonalAnime();
              },

              child: Consumer<SeasonProvider>(
                builder: (context, season, child) {
                  // A. Kondisi Loading: Tampilkan Spinner
                  if (season.isLoading && season.filteredAnimeList.isEmpty) {
                    return GridView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 16,
                            crossAxisSpacing: 16,
                            childAspectRatio: 0.55,
                          ),
                      itemCount: 6,
                      itemBuilder: (context, index) {
                        return const AnimeGridShimmer();
                      },
                    );
                  }

                  // B. Kondisi Error
                  if (season.errorMessage != null &&
                      season.filteredAnimeList.isEmpty) {
                    return AppErrorView(
                      message: season.errorMessage!,
                      onRetry: () {
                        season.fetchSeasonalAnime();
                      },
                    );
                  }

                  // C. Kondisi Kosong: Tidak ada anime di genre terpilih
                  final animeList = season.filteredAnimeList;
                  if (animeList.isEmpty) {
                    return const Center(
                      child: Text(
                        "There are no anime in this category",
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    );
                  }

                  // D. Kondisi Sukses
                  return GridView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 0.55,
                        ),
                    itemCount: animeList.length,
                    itemBuilder: (context, index) {
                      final anime = animeList[index];
                      final isAlreadySaved = watchlist.any(
                        (item) => item.malId == anime.malId,
                      );
                      return AnimeGridCard(
                        anime: anime,
                        isSaved: isAlreadySaved,
                        onAddTap: () {
                          if (isAlreadySaved) {
                            AppSnackBar.show(
                              context,
                              message:
                                  'This anime is already in your Watchlist',
                              type: SnackBarType.info,
                            );
                            return;
                          }

                          final uid = FirebaseAuth.instance.currentUser?.uid;
                          if (uid != null) {
                            try {
                              context
                                  .read<WatchlistProvider>()
                                  .addAnimeToWatchlist(
                                    uid,
                                    anime,
                                    WatchStatus.planToWatch,
                                  );
                              // Peringatan visual kecil (SnackBar) bahwa anime berhasil disimpan
                              AppSnackBar.show(
                                context,
                                message: '${anime.title} added to watchlist',
                                type: SnackBarType.success,
                              );
                            } catch (e) {
                              // Jika Gagal simpan ke Firebase
                              if (context.mounted) {
                                AppSnackBar.show(
                                  context,
                                  message: 'Failed to add anime: $e',
                                  type: SnackBarType.error,
                                );
                              }
                            }
                          } else {
                            // Jika User belum login
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Error: You must be logged in to add to watchlist',
                                  style: TextStyle(color: Colors.white),
                                ),
                                backgroundColor: Colors.redAccent,
                                duration: Duration(seconds: 3),
                              ),
                            );
                          }
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// DELEGATE PENCARIAN ANIME
class AnimeSearchDelegate extends SearchDelegate {
  final List<AnimeModels> animeList;

  AnimeSearchDelegate({required this.animeList});

  // Tema gelap
  @override
  ThemeData appBarTheme(BuildContext context) {
    return Theme.of(context).copyWith(
      appBarTheme: const AppBarTheme(backgroundColor: AppColors.surface),
      inputDecorationTheme: const InputDecorationTheme(
        hintStyle: TextStyle(color: AppColors.textSecondary),
        border: InputBorder.none,
      ),
    );
  }

  // Tombol hapus teks di pojok kanan kolom search (icon X)
  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear, color: AppColors.textPrimary),
          onPressed: () {
            query = '';
          },
        ),
    ];
  }

  // Tombol kembali di pojok kiri kolom search (icon panah back)
  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
      onPressed: () => close(context, null),
    );
  }

  // Hasil saat user menekan Enter
  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchGrid(context);
  }

  // Hasil reaktif yang muncul saat user mengetik per huruf
  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildSearchGrid(context);
  }

  // Grid pembantu untuk menampilkan hasil pencarian
  Widget _buildSearchGrid(BuildContext context) {
    // Filter anime berdasarkan teks yang diketik di 'query'
    final results = animeList.where((anime) {
      return anime.title.toLowerCase().contains(query.toLowerCase());
    }).toList();

    if (results.isEmpty) {
      return Container(
        color: AppColors.background,
        child: const Center(
          child: Text(
            'No anime found',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
          ),
        ),
      );
    }

    return Container(
      color: AppColors.background,
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 0.55,
        ),
        itemCount: results.length,
        itemBuilder: (context, index) {
          final anime = results[index];
          return AnimeGridCard(
            anime: anime,
            onAddTap: () {
              final uid = FirebaseAuth.instance.currentUser?.uid;
              if (uid != null) {
                context.read<WatchlistProvider>().addAnimeToWatchlist(
                  uid,
                  anime,
                  WatchStatus.planToWatch,
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${anime.title} added to watchlist!'),
                    backgroundColor: AppColors.surface,
                  ),
                );
              }
            },
          );
        },
      ),
    );
  }
}
