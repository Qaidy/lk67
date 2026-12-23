import 'package:material_ui/material_ui.dart';

import '../../core/config/env_config.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/movie_model.dart';
import 'pressable.dart';
import 'rating_mark.dart';
import 'tmdb_image.dart';

/// Poster tile for grids, rails and the home artwork band. Flat artwork with
/// 8px corners, no border and no shadow.
class PosterTile extends StatelessWidget {
  final Movie movie;
  final VoidCallback onTap;
  final double width;
  final double aspectRatio;
  final int maxTitleLines;
  final Widget? badge;
  final bool showRating;
  final bool showMeta;

  const PosterTile({
    super.key,
    required this.movie,
    required this.onTap,
    this.width = 136,
    this.aspectRatio = 2 / 3,
    this.maxTitleLines = 1,
    this.badge,
    this.showRating = true,
    this.showMeta = true,
  });

  @override
  Widget build(BuildContext context) {
    final artwork = AspectRatio(
      aspectRatio: aspectRatio,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.md),
            child: TmdbImage(
              imageUrl: EnvConfig.posterUrl(movie.posterPath),
              fallbackUrl: EnvConfig.backdropUrl(movie.backdropPath),
            ),
          ),
          if (showRating && movie.voteAverage > 0)
            Positioned(
              top: 6,
              right: 6,
              child: RatingMark(rating: movie.voteAverage),
            ),
          if (badge != null) Positioned(top: 6, left: 6, child: badge!),
        ],
      ),
    );

    return Pressable(
      onTap: onTap,
      semanticLabel: showMeta
          ? '${movie.title}, ${movie.releaseYear}'
          : 'Open ${movie.title}',
      focusRadius: BorderRadius.circular(AppRadii.md),
      child: SizedBox(
        width: width,
        child: showMeta
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  artwork,
                  const SizedBox(height: 8),
                  Text(
                    movie.title,
                    maxLines: maxTitleLines,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.label.copyWith(fontSize: 14, height: 1.25),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    movie.releaseYear,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.meta.copyWith(fontSize: 13),
                  ),
                ],
              )
            : artwork,
      ),
    );
  }
}
