import 'package:flutter/material.dart';
import '../models/anime_models.dart';
import '../services/jikan_api_service.dart';

class SeasonProvider extends ChangeNotifier {
  // 1. Panggil Sang Kurir
  final JikanApiService _apiService = JikanApiService();

  // 2. Buku Catatan Manajer (State)
  List<AnimeModels> _animeList = []; // Array kosong sebagai nilai awal
  bool _isLoading = false;
  String? _errorMessage;
  String _selectedGenreFilter = "All Shows"; // Default tampilkan semua

  // 3. Jendela kaca biasa
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get selectedGenreFilter => _selectedGenreFilter;

  // --- Jendela Kaca Pintar (filtered getter)
  List<AnimeModels> get filteredAnimeList {
    // Jika filternya "All Shows", langsung kasih semua data tanpa disortir
    if (_selectedGenreFilter == "All Shows") {
      return _animeList;
    }

    // Jika ada filter spesifik (misal: "Action"), saring datanya!
    return _animeList.where((anime) {
      return anime.genres.contains(_selectedGenreFilter);
    }).toList();
  }

  // FUNGSI 1: Menyuruh Kurir Mengambil Data
  Future<void> fetchSeasonalAnime() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _animeList = await _apiService.getCurrentSeasonAnime();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // FUNGSI 2: Mengubah Filter Pilihan User
  void setGenreFilter(String genre) {
    _selectedGenreFilter = genre;
    notifyListeners();
  }
}
