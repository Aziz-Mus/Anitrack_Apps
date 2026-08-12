class AnimeModels {
  // Definisikan loker-loker (setiap bagian dari satu buah judul anime)
  final int malId;
  final String title;
  final String imageUrl;
  final double? score; // Boleh kosong (nullable)
  final int? episode; // Boleh kosong
  final String? synopsis; // Boleh kosong
  final List<String> genres;

  // Constructor utama
  AnimeModels({
    required this.malId,
    required this.title,
    required this.imageUrl,
    this.score,
    this.episode,
    this.synopsis,
    required this.genres,
  });

  // Mesin Sortir (Factory Constructor)
  factory AnimeModels.fromJson(Map<String, dynamic> json) {
    return AnimeModels(
      // Ambil ID jika tidak ada isi 0
      malId: json['mal_id'] ?? 0,
      title: json['title'] ?? 'Judul Tidak Diketahui',
      // Ambil data bersarang (Nested JSON)
      imageUrl: json['images']['jpg']['image_url'] ?? '',
      score: json['score']?.toDouble(),
      episode: json['episodes'],
      synopsis: json['synopsis'],
      // Sorting genre dari List of Object ke List String Biasa
      genres: (json['genres'] as List).map((genre) => genre['name'] as String).toList()
    );
  }
}
