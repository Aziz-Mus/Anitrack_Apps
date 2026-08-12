import 'dart:async';
import 'package:flutter/material.dart';
import '../models/anime_models.dart';
import '../models/watchlist_item_model.dart';
import '../services/firestore_service.dart';

class WatchlistProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  // 1. Buku catatan manajer
  List<WatchlistItemModel> _fullWatchlist = [];
  String _selectedStatusFilter = 'All'; // Default semua

  // 2. Radio Walkie-Talkie CCTV
  StreamSubscription<List<WatchlistItemModel>>? _watchlistSubscription;

  // 3. Jendela Kaca
  String get selectedStatusFilter => _selectedStatusFilter;
  List<WatchlistItemModel> get fullWatchlist => _fullWatchlist;

  // JENDELA KACA PINTAR (FILTER WATCHLIST)
  List<WatchlistItemModel> get filteredWathclist {
    if (_selectedStatusFilter == 'All') {
      return _fullWatchlist;
    }

    // Ubah string filter dari UI menjadi enum WatchStatus
    WatchStatus targetStatus;
    switch (_selectedStatusFilter) {
      case 'Watching':
        targetStatus = WatchStatus.watching;
        break;
      case 'Plan to Watch':
        targetStatus = WatchStatus.planToWatch;
        break;
      case 'Completed':
        targetStatus = WatchStatus.completed;
        break;
      case 'Dropped':
        targetStatus = WatchStatus.dropped;
        break;
      default:
        targetStatus = WatchStatus.watching;
    }

    // Saring hanya anime yang statusnya cocok dengan filter
    return _fullWatchlist.where((item) {
      return item.status == targetStatus;
    }).toList();
  }

  // FUNGSI 1: Menyalakan Radio CCTV dari Firestore
  void listenToWatchlist(String uid) {
    // Matikan radio lama (jika ada) sebelum menyetel saluran baru
    _watchlistSubscription?.cancel();

    // Mulai dengarkan Stream dari Pustakawan
    _watchlistSubscription = _firestoreService.streamWatchList(uid).listen((
      dataTerbaru,
    ) {
      // Setiap kali ada perubahan di Firestore, blok kode ini otomatis berjalan
      _fullWatchlist = dataTerbaru;
      notifyListeners();
    });
  }

  // FUNGSI 2: Ubah Filter
  void setStatusFilter(String status) {
    _selectedStatusFilter = status;
    notifyListeners();
  }

  // FUNGSI 3: Penerjemah Brosur ke Kartu Kecil (ADD)
  Future<void> addAnimeToWatchlist(
    String uid,
    AnimeModels anime,
    WatchStatus initialStatus,
  ) async {
    // Terjemahkan tipe data AnimeModels -> WatchlistItemModels
    WatchlistItemModel newItem = WatchlistItemModel(
      malId: anime.malId,
      title: anime.title,
      imageUrl: anime.imageUrl,
      totalEpisodes: anime.episode ?? 0, // Jika null, anggap 0
      watchedEpisodes: 0, // Awal ditambah pasti 0 episode ditonton
      status: initialStatus,
      addedAt: DateTime.now(),
    );
    await _firestoreService.addToWatchlist(uid, newItem);
  }

  // FUNGSI 4: Update Progress Pintar (Auto-Complete)
  Future<void> updateEpisodeProgress(
    String uid,
    int malId,
    int newCount,
  ) async {
    // Cari data anime ini di butu catatan (untuk melihat total episodenya)
    final animeItem = _fullWatchlist.firstWhere((item) => item.malId == malId);

    // 1. Update jumlah episodenya
    await _firestoreService.updateWatchListProgress(uid, malId, newCount);

    // 2. Logika Cerdas: Cek Apakah sudah tamat
    // Syarat: totalEpisode lebih dari 0 (bukan anime yang sedang tayang/belum jelas jumlahnya)
    // DAN jumlah tontonan (newCount) sama dengan totalEpisodes.
    if (animeItem.totalEpisodes > 0 && newCount == animeItem.totalEpisodes) {
      await _firestoreService.updateWatchListStatus(uid, malId, 'completed');
    }
  }

  // FUNGSI 5: Hapus Anime dari Watchlist (DELETE)
  Future<void> deleteFromWatchlist(String uid, int malId) async {
    await _firestoreService.deleteFromWatchlist(uid, malId);
  }

  // FUNGSI 6: Update Status Manual
  Future<void> updateStatus(String uid, int malId, String newStatus) async {
    String firestoreStatus;
    switch (newStatus) {
      case 'Watching':
        firestoreStatus = 'watching';
        break;
      case 'Completed':
        firestoreStatus = 'completed';
        break;
      case 'Plan to Watch':
        firestoreStatus = 'planToWatch';
        break;
      case 'Dropped':
        firestoreStatus = 'dropped';
        break;
      default:
        firestoreStatus = 'watching';
    }
    await _firestoreService.updateWatchListStatus(uid, malId, firestoreStatus);
  }

  // FUNGSI 7: UNDO
  Future<void> restoreToWatch(String uid, WatchlistItemModel item) async {
    await _firestoreService.addToWatchlist(uid, item);
  }

  // Siklus Hidup: Mencegah Kebocoran Memori
  @override
  void dispose() {
    // Saat provider ini dibuang(misal user keluar aplikasi/logout), matikan radio
    _watchlistSubscription?.cancel();
    super.dispose();
  }
}
