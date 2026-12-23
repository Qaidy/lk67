import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/movie_model.dart';
import '../blocs/watchlist/watchlist_cubit.dart';
import '../widgets/empty_state.dart';
import '../widgets/icon_action.dart';
import '../widgets/programme_row.dart';
import '../widgets/section_heading.dart';
import 'movie_detail_screen.dart';

class WatchlistScreen extends StatelessWidget {
  final VoidCallback? onExplore;

  const WatchlistScreen({super.key, this.onExplore});

  void _openMovie(BuildContext context, Movie movie) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MovieDetailScreen(
          movieId: movie.id,
          initialTitle: movie.title,
          initialPosterPath: movie.posterPath,
          initialBackdropPath: movie.backdropPath,
        ),
      ),
    );
  }

  void _remove(BuildContext context, Movie movie) {
    final cubit = context.read<WatchlistCubit>();
    cubit.removeMovie(movie.id);
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Removed “${movie.title}” from your watchlist'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => cubit.toggleMovie(movie),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<WatchlistCubit, List<Movie>>(
          builder: (context, movies) {
            final wide = MediaQuery.sizeOf(context).width >= 1200;
            final gutter = wide ? AppSpacing.gutterWide : AppSpacing.gutter;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSizes.maxContentWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(gutter, 20, gutter, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Watchlist', style: AppType.h1),
                          const SizedBox(height: 4),
                          Text(
                            'Films you saved to watch later.',
                            style: AppType.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Expanded(
                      child: movies.isEmpty
                          ? EmptyState(
                              icon: Icons.bookmark_border_rounded,
                              title: 'Your Watchlist is Empty',
                              message:
                                  'Save a film from Home, Discover or Search and it will wait for you here.',
                              actionLabel: 'Browse films',
                              onAction: onExplore,
                            )
                          : CustomScrollView(
                              physics: const BouncingScrollPhysics(),
                              slivers: [
                                SliverToBoxAdapter(
                                  child: _QueueSummary(
                                    movies: movies,
                                    gutter: gutter,
                                  ),
                                ),
                                const SliverToBoxAdapter(
                                  child: SizedBox(height: 24),
                                ),
                                SliverToBoxAdapter(
                                  child: SectionHeading(
                                    title: 'Saved films',
                                    subtitle:
                                        '${movies.length} ${movies.length == 1 ? 'film' : 'films'} in your queue',
                                    padding: EdgeInsets.symmetric(
                                      horizontal: gutter,
                                    ),
                                  ),
                                ),
                                SliverList.separated(
                                  itemCount: movies.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox.shrink(),
                                  itemBuilder: (context, i) {
                                    final movie = movies[i];
                                    return ProgrammeRow(
                                      index: i,
                                      movie: movie,
                                      showVotes: true,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: gutter,
                                        vertical: 12,
                                      ),
                                      onTap: () => _openMovie(context, movie),
                                      trailing: IconAction(
                                        icon: Icons.close_rounded,
                                        tooltip: 'Remove from watchlist',
                                        semanticLabel:
                                            'Remove ${movie.title} from watchlist',
                                        iconSize: 18,
                                        onPressed: () =>
                                            _remove(context, movie),
                                      ),
                                    );
                                  },
                                ),
                                const SliverToBoxAdapter(
                                  child: SizedBox(height: AppSpacing.bottomClearance),
                                ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _QueueSummary extends StatelessWidget {
  final List<Movie> movies;
  final double gutter;

  const _QueueSummary({required this.movies, required this.gutter});

  @override
  Widget build(BuildContext context) {
    final rated = movies.where((m) => m.voteAverage > 0).toList();
    final avg = rated.isEmpty
        ? null
        : rated.map((m) => m.voteAverage).reduce((a, b) => a + b) /
              rated.length;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: gutter),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadii.sm),
          border: Border.all(color: AppColors.hairline, width: 1),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                '${movies.length} ${movies.length == 1 ? 'film' : 'films'} queued',
                style: AppType.label,
              ),
            ),
            Text(
              avg == null
                  ? 'No TMDB ratings yet'
                  : 'Average TMDB rating ${avg.toStringAsFixed(1)}',
              style: AppType.meta,
            ),
          ],
        ),
      ),
    );
  }
}
