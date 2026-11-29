import 'package:material_ui/material_ui.dart';

import '../../data/models/movie_model.dart';
import 'movie_card.dart';

/// Responsive column count for poster grids.
int movieGridColumns(double width, {double horizontalPadding = 40}) {
  final usable = width - horizontalPadding;
  return (usable / 168).floor().clamp(2, 6);
}

SliverGridDelegate movieGridDelegate(
  double width, {
  double horizontalPadding = 40,
  double crossAxisSpacing = 12,
  double mainAxisSpacing = 18,
}) {
  return SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: movieGridColumns(
      width,
      horizontalPadding: horizontalPadding,
    ),
    childAspectRatio: 0.54,
    crossAxisSpacing: crossAxisSpacing,
    mainAxisSpacing: mainAxisSpacing,
  );
}

/// Sliver poster grid for CustomScrollView based screens.
class MovieGridSliver extends StatelessWidget {
  final List<Movie> movies;
  final void Function(Movie movie) onTap;
  final EdgeInsets padding;
  final Widget Function(Movie movie)? badgeBuilder;

  const MovieGridSliver({
    super.key,
    required this.movies,
    required this.onTap,
    this.padding = const EdgeInsets.fromLTRB(20, 8, 20, 32),
    this.badgeBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return SliverPadding(
      padding: padding,
      sliver: SliverGrid(
        gridDelegate: movieGridDelegate(width),
        delegate: SliverChildBuilderDelegate((_, index) {
          final movie = movies[index];
          return MovieCard(
            movie: movie,
            width: double.infinity,
            onTap: () => onTap(movie),
            badge: badgeBuilder?.call(movie),
          );
        }, childCount: movies.length),
      ),
    );
  }
}

/// Non-sliver grid, useful inside SingleChildScrollView.
class MovieGrid extends StatelessWidget {
  final List<Movie> movies;
  final void Function(Movie movie) onTap;
  final EdgeInsets padding;
  final Widget Function(Movie movie)? badgeBuilder;

  const MovieGrid({
    super.key,
    required this.movies,
    required this.onTap,
    this.padding = EdgeInsets.zero,
    this.badgeBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: padding,
      gridDelegate: movieGridDelegate(width),
      itemCount: movies.length,
      itemBuilder: (_, index) {
        final movie = movies[index];
        return MovieCard(
          movie: movie,
          width: double.infinity,
          onTap: () => onTap(movie),
          badge: badgeBuilder?.call(movie),
        );
      },
    );
  }
}
