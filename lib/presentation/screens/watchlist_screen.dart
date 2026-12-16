import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/movie_model.dart';
import '../blocs/watchlist/watchlist_cubit.dart';
import '../widgets/empty_state.dart';
import '../widgets/glass_icon_button.dart';
import '../widgets/movie_grid.dart';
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
        content: Text('Removed “${movie.title}”'),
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
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.aurora),
        child: BlocBuilder<WatchlistCubit, List<Movie>>(
          builder: (context, movies) {
            return SafeArea(
              bottom: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1280),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text(
                                    'Watchlist',
                                    style: TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 30,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.9,
                                      height: 1.05,
                                    ),
                                  ),
                                  SizedBox(height: 5),
                                  Text(
                                    'Your personal cinema queue.',
                                    style: TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (movies.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.accent.withValues(
                                    alpha: 0.14,
                                  ),
                                  borderRadius: BorderRadius.circular(99),
                                  border: Border.all(
                                    color: AppColors.accent.withValues(
                                      alpha: 0.35,
                                    ),
                                    width: 0.7,
                                  ),
                                ),
                                child: Text(
                                  '${movies.length}',
                                  style: const TextStyle(
                                    color: AppColors.accentBright,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Expanded(
                        child: movies.isEmpty
                            ? EmptyState(
                                icon: Icons.bookmark_border_rounded,
                                title: 'Your Watchlist is Empty',
                                message: 'Save the films you want to watch and they will be waiting for you right here.',
                                actionLabel: 'Explore movies',
                                onAction: onExplore,
                              )
                            : CustomScrollView(
                                physics: const BouncingScrollPhysics(),
                                slivers: [
                                  SliverToBoxAdapter(
                                    child: _Summary(movies: movies),
                                  ),
                                    SliverToBoxAdapter(
                                      child: Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                          AppSpacing.xl,
                                          22,
                                          AppSpacing.xl,
                                          2,
                                        ),
                                        child: Row(
                                          children: const [
                                            Text(
                                              'SAVED TITLES',
                                              style: TextStyle(
                                                color: AppColors.textMuted,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                letterSpacing: 1.2,
                                              ),
                                            ),
                                            Spacer(),
                                            Text(
                                              'Tap ✕ to remove',
                                              style: TextStyle(
                                                color: AppColors.textSubtle,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    MovieGridSliver(
                                      movies: movies,
                                      onTap: (m) => _openMovie(context, m),
                                      padding: const EdgeInsets.fromLTRB(
                                        AppSpacing.xl,
                                        AppSpacing.md,
                                        AppSpacing.xl,
                                        AppSpacing.xl,
                                      ),
                                      badgeBuilder: (m) => GlassIconButton(
                                        icon: Icons.close_rounded,
                                        tooltip: 'Remove from watchlist',
                                        semanticLabel:
                                            'Remove ${m.title} from watchlist',
                                        size: 32,
                                        iconSize: 16,
                                        background: AppColors.background
                                            .withValues(alpha: 0.78),
                                        onPressed: () => _remove(context, m),
                                      ),
                                    ),
                                  const SliverToBoxAdapter(
                                    child: SizedBox(height: 112),
                                  ),
                                ],
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  final List<Movie> movies;

  const _Summary({required this.movies});

  @override
  Widget build(BuildContext context) {
    final rated = movies.where((m) => m.voteAverage > 0).toList();
    final avg = rated.isEmpty
        ? null
        : rated.map((m) => m.voteAverage).reduce((a, b) => a + b) /
              rated.length;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.surfaceRaised, AppColors.surface],
        ),
        border: Border.all(color: AppColors.hairline, width: 0.7),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: AppColors.accentGradient,
              boxShadow: [
                BoxShadow(
                  color: AppColors.accent.withValues(alpha: 0.30),
                  blurRadius: 18,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: const Icon(
              Icons.local_movies_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${movies.length} ${movies.length == 1 ? 'film' : 'films'} queued',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  avg == null
                      ? 'No ratings yet · Ready for movie night'
                      : 'Average rating ${avg.toStringAsFixed(1)} · Ready for movie night',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
