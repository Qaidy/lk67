import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/movie_model.dart';
import 'poster_tile.dart';
import 'section_heading.dart';

/// Horizontal poster rail under a section heading.
class MovieRail extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Movie> movies;
  final void Function(Movie movie) onMovieTap;
  final Widget? trailing;
  final double cardWidth;
  final int titleLines;

  const MovieRail({
    super.key,
    required this.title,
    this.subtitle,
    required this.movies,
    required this.onMovieTap,
    this.trailing,
    this.cardWidth = 140,
    this.titleLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    if (movies.isEmpty) return const SizedBox.shrink();

    final wide = MediaQuery.sizeOf(context).width >= 1200;
    final gutter = wide ? AppSpacing.gutterWide : AppSpacing.gutter;
    final textScaler = MediaQuery.textScalerOf(context);
    final titleLineHeight = textScaler.scale(14 * 1.25);
    final metaLineHeight = textScaler.scale(13 * 20 / 14);
    final captionHeight =
        8 + titleLineHeight * titleLines + 3 + metaLineHeight + 2;
    final railHeight = cardWidth * 1.5 + captionHeight;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeading(
          title: title,
          subtitle: subtitle,
          trailing: trailing,
          padding: EdgeInsets.symmetric(horizontal: gutter),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: railHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: gutter),
            physics: const BouncingScrollPhysics(),
            itemCount: movies.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final movie = movies[index];
              return PosterTile(
                movie: movie,
                width: cardWidth,
                maxTitleLines: titleLines,
                onTap: () => onMovieTap(movie),
              );
            },
          ),
        ),
      ],
    );
  }
}
