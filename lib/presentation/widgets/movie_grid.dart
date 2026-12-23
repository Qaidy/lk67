import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../data/models/movie_model.dart';
import 'poster_tile.dart';

/// Grid delegate that adapts column count and tile height to the viewport and
/// the user's text scale so tiles never clip their captions.
SliverGridDelegate movieGridDelegate(
  BuildContext context, {
  required double crossAxisExtent,
}) {
  const maxExtent = 160.0;
  const crossSpacing = 12.0;
  final columns = math.max(
    1,
    (crossAxisExtent / (maxExtent + crossSpacing)).ceil(),
  );
  final tileWidth =
      (crossAxisExtent - crossSpacing * (columns - 1)) / columns;
  final posterHeight = tileWidth * 1.5;
  final textScaler = MediaQuery.textScalerOf(context);
  final metaHeight =
      textScaler.scale(17.5) + textScaler.scale(17) + 14;

  return SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: columns,
    crossAxisSpacing: crossSpacing,
    mainAxisSpacing: 20,
    mainAxisExtent: posterHeight + metaHeight,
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
    this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 32),
    this.badgeBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: padding,
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) {
          return SliverGrid(
            gridDelegate: movieGridDelegate(
              context,
              crossAxisExtent: constraints.crossAxisExtent,
            ),
            delegate: SliverChildBuilderDelegate((_, index) {
              final movie = movies[index];
              return PosterTile(
                movie: movie,
                width: double.infinity,
                onTap: () => onTap(movie),
                badge: badgeBuilder?.call(movie),
              );
            }, childCount: movies.length),
          );
        },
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final contentWidth =
            constraints.maxWidth - padding.left - padding.right;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: padding,
          gridDelegate: movieGridDelegate(
            context,
            crossAxisExtent: math.max(120, contentWidth),
          ),
          itemCount: movies.length,
          itemBuilder: (_, index) {
            final movie = movies[index];
            return PosterTile(
              movie: movie,
              width: double.infinity,
              onTap: () => onTap(movie),
              badge: badgeBuilder?.call(movie),
            );
          },
        );
      },
    );
  }
}
