import 'package:flutter/material.dart';
import '../../../core/widgets/pill_chip.dart';

class GenreFilterBar extends StatelessWidget {
  final List<String> genres;
  final String selectedGenre;
  final Function(String) onGenreSelected;

  const GenreFilterBar({
    super.key,
    required this.genres,
    required this.selectedGenre,
    required this.onGenreSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        itemCount: genres.length,
        itemBuilder: (context, index) {
          final genre = genres[index];
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: PillChip(
              label: genre,
              isSelected: genre == selectedGenre,
              onTap: () => onGenreSelected(genre),
            ),
          );
        },
      ),
    );
  }
}
