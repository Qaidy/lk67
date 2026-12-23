import 'package:material_ui/material_ui.dart';

import '../../core/config/env_config.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/movie_model.dart';
import 'pressable.dart';
import 'rating_mark.dart';
import 'tmdb_image.dart';

/// Flat programme row: two-digit index, optional poster thumbnail, title,
/// factual meta line, optional trailing action, and a hairline divider.
class ProgrammeRow extends StatelessWidget {
  final int index;
  final Movie movie;
  final VoidCallback onTap;
  final Widget? trailing;
  final bool showPoster;
  final bool showRating;
  final bool ratingInMeta;
  final bool showVotes;
  final EdgeInsetsGeometry? padding;

  const ProgrammeRow({
    super.key,
    required this.index,
    required this.movie,
    required this.onTap,
    this.trailing,
    this.showPoster = true,
    this.showRating = true,
    this.ratingInMeta = true,
    this.showVotes = false,
    this.padding,
  });

  String _meta() {
    final parts = <String>[movie.releaseYear];
    if (showRating && ratingInMeta && movie.voteAverage > 0) {
      parts.add('TMDB ${movie.voteAverage.toStringAsFixed(1)}');
    }
    if (showVotes && movie.voteCount > 0) {
      parts.add('${_compactCount(movie.voteCount)} votes');
    }
    return parts.join('  ·  ');
  }

  String _semantics() {
    final rating = showRating && movie.voteAverage > 0
        ? ', TMDB rating ${movie.voteAverage.toStringAsFixed(1)}'
        : '';
    return '${movie.title}, ${movie.releaseYear}$rating';
  }

  @override
  Widget build(BuildContext context) {
    final gutter = MediaQuery.sizeOf(context).width >= 1200
        ? AppSpacing.gutterWide
        : AppSpacing.gutter;
    final resolvedPadding =
        padding ?? EdgeInsets.symmetric(horizontal: gutter, vertical: 12);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: resolvedPadding,
          child: Row(
            children: [
              Expanded(
                child: Pressable(
                  onTap: onTap,
                  semanticLabel: _semantics(),
                  focusRadius: BorderRadius.circular(AppRadii.md),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 32,
                        child: Text(
                          (index + 1).toString().padLeft(2, '0'),
                          style: AppType.index,
                        ),
                      ),
                      if (showPoster) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadii.md),
                          child: TmdbImage(
                            imageUrl: EnvConfig.posterUrl(
                              movie.posterPath,
                              size: 'w185',
                            ),
                            fallbackUrl: EnvConfig.backdropUrl(
                              movie.backdropPath,
                            ),
                            width: 52,
                            height: 78,
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              movie.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppType.label.copyWith(
                                fontSize: 15,
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _meta(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppType.meta,
                            ),
                          ],
                        ),
                      ),
                      if (!showPoster && showRating) ...[
                        const SizedBox(width: 12),
                        RatingMark(rating: movie.voteAverage, overlay: false),
                      ],
                    ],
                  ),
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                trailing!,
              ],
            ],
          ),
        ),
        const Divider(height: 1, thickness: 1, color: AppColors.hairlineSoft),
      ],
    );
  }
}

String _compactCount(int value) {
  if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
  if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}K';
  return '$value';
}
