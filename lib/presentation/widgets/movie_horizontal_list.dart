import 'package:material_ui/material_ui.dart';

import '../../data/models/movie_model.dart';
import 'movie_card.dart';
import 'section_header.dart';

class MovieHorizontalList extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Movie> movies;
  final void Function(Movie movie) onMovieTap;
  final Widget? trailing;
  final double cardWidth;

  const MovieHorizontalList({
    super.key,
    required this.title,
    this.subtitle,
    required this.movies,
    required this.onMovieTap,
    this.trailing,
    this.cardWidth = 136,
  });

  @override
  Widget build(BuildContext context) {
    if (movies.isEmpty) return const SizedBox.shrink();

    // Scale the metadata block height with user font scaling to avoid overflow.
    final textScaler = MediaQuery.textScalerOf(context);
    final metaHeight = textScaler.scale(42) + 16;
    final railHeight = cardWidth * 1.5 + metaHeight;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: title, subtitle: subtitle, trailing: trailing),
        const SizedBox(height: 16),
        SizedBox(
          height: railHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            physics: const BouncingScrollPhysics(),
            itemCount: movies.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final movie = movies[index];
              return MovieCard(
                movie: movie,
                width: cardWidth,
                onTap: () => onMovieTap(movie),
              );
            },
          ),
        ),
      ],
    );
  }
}
