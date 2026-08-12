import 'package:flutter/material.dart';
import '../models/user_profile_model.dart';
import '../models/watchlist_item_model.dart';
import '../services/firestore_service.dart';

class ProfileProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  // 1. State utama
  UserProfileModel? _userProfile; // Menyimpan data nama, email, dan uid

  // Ini adalah "salinan" buku catatandari WatchlistProvider
  List<WatchlistItemModel> _watchlist = [];

  bool _isLoading = false;
  String? _errorMessage;

  // Jendela kaca biasa
  UserProfileModel? get userProfile => _userProfile;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Statistik Terhitung (Kalkulator otomatis)
  // Total semua anime di watchlist
  int get totalAnime => _watchlist.length;

  // Hitung yang statusnya 'Completed
  int get completedCount {
    return _watchlist
        .where(
          (item) => item.status.toString().toLowerCase().contains('completed'),
        )
        .length;
  }

  // Hitung yang statusmya 'Watching'
  int get watchingCount {
    return _watchlist
        .where(
          (item) => item.status.toString().toLowerCase().contains('watching'),
        )
        .length;
  }

  // hitung yang statusnya 'Plan to watch
  int get planToWatchCount {
    return _watchlist
        .where(
          (item) =>
              item.status.toString().toLowerCase().contains('plantowatch') ||
              item.status.toString().toLowerCase().contains('plan to watch'),
        )
        .length;
  }

  // hitung yang statusnya 'Dropped'
  int get droppedCount {
    return _watchlist
        .where(
          (item) => item.status.toString().toLowerCase().contains('dropped'),
        )
        .length;
  }

  // Persentase tatamt (0.0 sampai 1.0) -> cegah pembagian dengan nol!
  double get completionPercentage {
    if (totalAnime == 0) return 0.0;
    return completedCount / totalAnime;
  }

  // Total semua episode yang sudah ditonton dari semua anime
  int get totalEpisodeWatched {
    // .fold adalah fungsi bawaan Dart untuk menjumlahkan isi list
    // Mulai dari 0, lalu tambahkan watchEps dari setiap item
    return _watchlist.fold(0, (sum, item) => sum + item.watchedEpisodes);
  }

  // FUNGSI 1: Ambil data profile (Nama dan Email) dari Firestore
  Future<void> fetchUserProfile(String uid) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _userProfile = await _firestoreService.getUserProfile(uid);
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // FUNGSI 2: Jembatan ProxyProvider (Menerima Buku Catatan)
  // Fungsi ini tidak memanggil Firestore. Dia hanya disuapi data dari watchlistProvider oleh ProxyProvider nanti
  void updateWatchlistUpdate(List<WatchlistItemModel> newWatchlist) {
    _watchlist = newWatchlist;
    notifyListeners(); // Teriak : "Data statistik baru sudah dihitung"
  }
}
