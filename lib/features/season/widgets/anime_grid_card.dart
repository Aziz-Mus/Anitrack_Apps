import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/anime_models.dart';

class AnimeGridCard extends StatelessWidget {
  final AnimeModels anime;
  final VoidCallback onAddTap;
  final bool isSaved;

  const AnimeGridCard({
    super.key,
    required this.anime,
    required this.onAddTap,
    this.isSaved = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // BAGIAN ATAS: Gambar Poster dan Score
          Stack(
            children: [
              // Image
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                child: AspectRatio(
                  aspectRatio: 3 / 4,
                  child: Image.network(
                    anime.imageUrl,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              // Badge score
              if (anime.score != null) 
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.background.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(8)
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          anime.score.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold
                          ),
                        )
                      ],
                    ),
                  ),
                )
            ],
          ),

          // BAGIAN BAWAH: judul, info, dan tombol +
          // Expanded agar teks mengisi sisa ruang yang ada di kartu
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Kolom kiri: Judul dan info episode
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Teks Judul (Maksimal 2 baris sisanya ...)
                        Text(
                          anime.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            height: 1.2,
                          ),
                        ),

                        Text(
                          '${anime.episode ?? '?'} Episodes',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        )
                      ],
                    ),
                  ),

                  // Tombol Kanan: Lingkaran "+" Coral
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: onAddTap,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isSaved ? AppColors.success : AppColors.primaryAccent,
                        shape: BoxShape.circle,
                        // border: isSaved ? Border.all(color: AppColors.success.withValues(alpha: 0.5)) : null
                      ),
                      child: Icon(
                        isSaved ? Icons.bookmark_added : Icons.add,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
