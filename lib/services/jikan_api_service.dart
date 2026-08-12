import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/anime_models.dart';

class JikanApiService {
  // Alamat pusat server Jikan
  final String baseUrl = 'https://api.jikan.moe/v4';

  Future<List<AnimeModels>> getCurrentSeasonAnime() async {
    try {
      // 1. Kurir pergi ke alamat tujuan
      final respone = await http.get(Uri.parse('$baseUrl/seasons/now'));
      // 2. Cek apakah statusnya 200
      if (respone.statusCode == 200) {
        // 3. Buka kardusnya (Teks -> Map/JSON)
        final Map<String, dynamic> jsonRespone = jsonDecode(respone.body);
        // 4. Ambil tumpukan datanya (Jikan menyimpan arraynya dalam kunci 'data')
        final List<dynamic> dataList = jsonRespone['data'];
        // 5. Mengolah data mentah ke dalam AnimeModel lalu hilangkan duplikat
        final Set<int> seenIds = {};
        final List<AnimeModels> uniqueAnimes = [];

        for (var json in dataList) {
          final anime = AnimeModels.fromJson(json);
          if (!seenIds.contains(anime.malId)) {
            seenIds.add(anime.malId);
            uniqueAnimes.add(anime);
          }
        }
        return uniqueAnimes;
      } else {
        throw Exception('Gagal mengambil data. Status: ${respone.statusCode}');
      }
    } catch (e) {
      throw Exception('Terjadi kesalahan koneksi: $e');
    }
  }

  Future<List<AnimeModels>> searchAnime(String query) async {
    try {
      final respone = await http.get(Uri.parse('$baseUrl/anime?q=$query'));
      if (respone.statusCode == 200) {
        final Map<String, dynamic> jsonRespone = jsonDecode(respone.body);
        final List<dynamic> dataList = jsonRespone['data'];
        
        final Set<int> seenIds = {};
        final List<AnimeModels> uniqueAnimes = [];

        for (var json in dataList) {
          final anime = AnimeModels.fromJson(json);
          if (!seenIds.contains(anime.malId)) {
            seenIds.add(anime.malId);
            uniqueAnimes.add(anime);
          }
        }
        return uniqueAnimes;
      } else {
        throw Exception('Gagal Mencari data. Status: ${respone.statusCode}');
      }
    } catch (e) {
      throw Exception('Terjadi kesalahan koneksi: $e');
    }
  }
}
