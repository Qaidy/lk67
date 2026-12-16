import 'package:material_ui/material_ui.dart';

import '../../core/config/env_config.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/movie_model.dart';
import 'pressable.dart';
import 'rating_badge.dart';
import 'tmdb_image.dart';

class MovieCard extends StatelessWidget {
  final Movie movie;
  final VoidCallback onTap;
  final double width;
  final double aspectRatio;
  final double radius;
  final int maxTitleLines;
  final Widget? badge;
  final bool showRating;

  const MovieCard({
    super.key,
    required this.movie,
    required this.onTap,
    this.width = 136,
    this.aspectRatio = 2 / 3,
    this.radius = 14,
    this.maxTitleLines = 1,
    this.badge,
    this.showRating = true,
  });

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            AspectRatio(
              aspectRatio: aspectRatio,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(radius),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.08),
                        width: 0.7,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.35),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(radius),
                      child: TmdbImage(
                        imageUrl: EnvConfig.posterUrl(movie.posterPath),
                        fallbackUrl: EnvConfig.backdropUrl(movie.backdropPath),
                      ),
                    ),
                  ),
                  // Soft bottom vignette keeps badges readable on bright art.
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(radius),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.18),
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.30),
                            ],
                            stops: const [0, 0.35, 1],
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (showRating)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: RatingBadge(rating: movie.voteAverage),
                    ),
                  if (badge != null) Positioned(top: 8, left: 8, child: badge!),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              movie.title,
              maxLines: maxTitleLines,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.15,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              movie.releaseYear,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
