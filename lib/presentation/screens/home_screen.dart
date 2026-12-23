import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/env_config.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/movie_model.dart';
import '../blocs/home/home_cubit.dart';
import '../blocs/home/home_state.dart';
import '../blocs/watchlist/watchlist_cubit.dart';
import '../widgets/banner_backdrop.dart';
import '../widgets/empty_state.dart';
import '../widgets/icon_action.dart';
import '../widgets/lk67_wordmark.dart';
import '../widgets/movie_rail.dart';
import '../widgets/pressable.dart';
import '../widgets/primary_action.dart';
import '../widgets/programme_row.dart';
import '../widgets/rating_mark.dart';
import '../widgets/section_heading.dart';
import '../widgets/shimmer_loading.dart';
import '../widgets/watchlist_feedback.dart';
import 'movie_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final void Function(Genre genre)? onBrowseGenre;
  final VoidCallback? onSearchTap;

  const HomeScreen({super.key, this.onBrowseGenre, this.onSearchTap});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _heroController = PageController();
  int _heroIndex = 0;

  @override
  void dispose() {
    _heroController.dispose();
    super.dispose();
  }

  void _handleHeroPageChanged(int index) {
    if (!mounted) return;
    setState(() => _heroIndex = index);
  }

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

  void _changeWindow(String window) {
    if (_heroController.hasClients) {
      _heroController.jumpToPage(0);
    }
    setState(() => _heroIndex = 0);
    context.read<HomeCubit>().switchTrendingWindow(window);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          if (state.status == HomeStatus.initial ||
              state.status == HomeStatus.loading) {
            return const HomeShimmerLoading();
          }

          if (state.status == HomeStatus.error) {
            return SafeArea(
              child: EmptyState(
                icon: Icons.wifi_off_rounded,
                title: 'Could not reach TMDB',
                message:
                    state.errorMessage ??
                    'The film programme needs a connection to load. Check your network and try again.',
                actionLabel: 'Try again',
                onAction: () => context.read<HomeCubit>().loadHomeData(),
              ),
            );
          }

          final featured = state.trending.take(6).toList();
          final wide = MediaQuery.sizeOf(context).width >= 1200;
          final gutter = wide ? AppSpacing.gutterWide : AppSpacing.gutter;

          return RefreshIndicator(
            color: AppColors.accent,
            backgroundColor: AppColors.surface,
            onRefresh: () => context.read<HomeCubit>().loadHomeData(),
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              slivers: [
                SliverToBoxAdapter(
                  child: _FeaturedSection(
                    featured: featured,
                    controller: _heroController,
                    currentIndex: _heroIndex,
                    onIndexChanged: _handleHeroPageChanged,
                    onMovieTap: (m) => _openMovie(context, m),
                    trendingWindow: state.trendingWindow,
                    onWindowChange: _changeWindow,
                    onSearchTap: widget.onSearchTap,
                    gutter: gutter,
                  ),
                ),
                SliverToBoxAdapter(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppSizes.maxContentWidth,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (state.genres.isNotEmpty) ...[
                            const SizedBox(height: 28),
                            _GenreRail(
                              genres: state.genres,
                              gutter: gutter,
                              onGenreTap: widget.onBrowseGenre,
                            ),
                          ],
                          const SizedBox(height: 36),
                          MovieRail(
                            title: 'In theatres',
                            subtitle: 'Playing in cinemas now',
                            movies: state.nowPlaying,
                            onMovieTap: (m) => _openMovie(context, m),
                            cardWidth: 156,
                            titleLines: 2,
                          ),
                          const SizedBox(height: 40),
                          _ProgrammeSection(
                            title: 'Popular this week',
                            subtitle: 'Most viewed titles on TMDB',
                            movies: state.popular.take(6).toList(),
                            onMovieTap: (m) => _openMovie(context, m),
                          ),
                          const SizedBox(height: 40),
                          _ChartSection(
                            title: 'Highest rated',
                            subtitle: 'Top scores from TMDB voters',
                            movies: state.topRated.take(8).toList(),
                            onMovieTap: (m) => _openMovie(context, m),
                          ),
                          const SizedBox(height: 40),
                          MovieRail(
                            title: 'Coming soon',
                            subtitle: 'Upcoming theatrical releases',
                            movies: state.upcoming,
                            onMovieTap: (m) => _openMovie(context, m),
                            cardWidth: 136,
                          ),
                          const SizedBox(height: AppSpacing.bottomClearance),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// Featured film block with a manual programme index selector.

class _FeaturedSection extends StatelessWidget {
  final List<Movie> featured;
  final PageController controller;
  final int currentIndex;
  final void Function(int) onIndexChanged;
  final void Function(Movie) onMovieTap;
  final String trendingWindow;
  final void Function(String) onWindowChange;
  final VoidCallback? onSearchTap;
  final double gutter;

  const _FeaturedSection({
    required this.featured,
    required this.controller,
    required this.currentIndex,
    required this.onIndexChanged,
    required this.onMovieTap,
    required this.trendingWindow,
    required this.onWindowChange,
    required this.onSearchTap,
    required this.gutter,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isLandscape = size.width > size.height;
    final topPad = MediaQuery.paddingOf(context).top + 52;
    final backdropH = size.width * 9 / 16;
    final heroH = isLandscape
        ? (size.height * 0.86).clamp(360.0, 560.0)
        : (topPad + backdropH + 250.0).clamp(480.0, 660.0);
    final contentWidth = size.width >= 1100 ? 620.0 : double.infinity;
    final titleSize = size.width < 360
        ? 32.0
        : (size.width >= 1400 ? 42.0 : 38.0);
    final backdropSize = size.width > 1200 ? 'w1280' : 'w780';

    final topBar = SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
          child: Padding(
            padding: EdgeInsets.fromLTRB(gutter, 10, gutter, 0),
            child: Row(
              children: [
                const Lk67Wordmark(size: 24),
                const Spacer(),
                IconAction(
                  icon: Icons.search_rounded,
                  tooltip: 'Search movies',
                  onArtwork: true,
                  onPressed: onSearchTap,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (featured.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: topBar,
      );
    }

    final movie = featured[currentIndex.clamp(0, featured.length - 1)];
    final overview = movie.overview.trim().isEmpty
        ? 'No synopsis has been published for this film yet.'
        : movie.overview.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: heroH,
          child: Stack(
            children: [
              Positioned.fill(
                child: PageView.builder(
                  controller: controller,
                  physics: const BouncingScrollPhysics(),
                  itemCount: featured.length,
                  onPageChanged: onIndexChanged,
                  itemBuilder: (_, i) {
                    final slide = featured[i];
                    return GestureDetector(
                      onTap: () => onMovieTap(slide),
                      child: BannerBackdrop(
                        imageUrl: EnvConfig.backdropUrl(
                          slide.backdropPath,
                          size: backdropSize,
                        ),
                        fallbackUrl: EnvConfig.posterUrl(slide.posterPath),
                        portraitAlignment: Alignment.topCenter,
                        landscapeAlignment: const Alignment(0.5, 0),
                        portraitPadding: EdgeInsets.only(top: topPad),
                        featherEdges: false,
                      ),
                    );
                  },
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const DecoratedBox(
                        decoration: BoxDecoration(gradient: AppColors.heroScrim),
                      ),
                      if (isLandscape)
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: AppColors.landscapeScrim,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Positioned(top: 0, left: 0, right: 0, child: topBar),
              Positioned(
                left: 0,
                right: 0,
                bottom: 22,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppSizes.maxContentWidth,
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: gutter),
                      child: Align(
                        alignment: Alignment.bottomLeft,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: contentWidth),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    'Featured film',
                                    style: AppType.eyebrow.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  RatingMark(
                                    rating: movie.voteAverage,
                                    overlay: false,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              AnimatedSwitcher(
                                duration:
                                    (MediaQuery.maybeDisableAnimationsOf(
                                              context,
                                            ) ??
                                            false)
                                        ? Duration.zero
                                        : AppMotion.slow,
                                switchInCurve: Curves.easeOutCubic,
                                transitionBuilder: (child, animation) {
                                  return FadeTransition(
                                    opacity: animation,
                                    child: SlideTransition(
                                      position: Tween<Offset>(
                                        begin: const Offset(0, 0.05),
                                        end: Offset.zero,
                                      ).animate(animation),
                                      child: child,
                                    ),
                                  );
                                },
                                child: Text(
                                  movie.title,
                                  key: ValueKey(movie.id),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppType.display.copyWith(
                                    fontSize: titleSize,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                '${movie.releaseYear}  ·  ${_formatVotes(movie.voteCount)}',
                                style: AppType.meta,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                overview,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppType.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                  fontSize: 13.5,
                                ),
                              ),
                              const SizedBox(height: 18),
                              Row(
                                children: [
                                  PrimaryAction(
                                    label: 'Open film',
                                    onPressed: () => onMovieTap(movie),
                                  ),
                                  const SizedBox(width: 10),
                                  BlocBuilder<WatchlistCubit, List<Movie>>(
                                    builder: (context, list) {
                                      final saved = list.any(
                                        (m) => m.id == movie.id,
                                      );
                                      return IconAction(
                                        icon: saved
                                            ? Icons.bookmark_rounded
                                            : Icons.bookmark_border_rounded,
                                        tooltip: saved
                                            ? 'Remove from watchlist'
                                            : 'Save to watchlist',
                                        active: saved,
                                        onArtwork: true,
                                        onPressed: () =>
                                            toggleWatchlistWithFeedback(
                                              context,
                                              movie,
                                            ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
            child: Padding(
              padding: EdgeInsets.fromLTRB(gutter, 18, gutter, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Trending now',
                          style: AppType.h2,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 12),
                      _WindowToggle(
                        current: trendingWindow,
                        onChanged: onWindowChange,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _IndexSelector(
                        count: featured.length,
                        current: currentIndex,
                        onSelect: (i) {
                          if (!controller.hasClients) return;
                          controller.animateToPage(
                            i,
                            duration: AppMotion.slow,
                            curve: Curves.easeOutCubic,
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _IndexSelector extends StatelessWidget {
  final int count;
  final int current;
  final ValueChanged<int> onSelect;

  const _IndexSelector({
    required this.count,
    required this.current,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(count, (i) {
        final active = i == current;
        return Pressable(
          onTap: () => onSelect(i),
          selected: active,
          semanticLabel: 'Show featured film ${i + 1} of $count',
          focusRadius: BorderRadius.circular(AppRadii.xs),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: AppSizes.minTouchTarget,
              minHeight: AppSizes.minTouchTarget,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  (i + 1).toString().padLeft(2, '0'),
                  style: AppType.index.copyWith(
                    fontSize: 16,
                    color: active
                        ? AppColors.textPrimary
                        : AppColors.textSubtle,
                  ),
                ),
                const SizedBox(height: 4),
                AnimatedContainer(
                  duration:
                      (MediaQuery.maybeDisableAnimationsOf(context) ?? false)
                          ? Duration.zero
                          : AppMotion.base,
                  curve: Curves.easeOutCubic,
                  height: 2,
                  width: 18,
                  color: active ? AppColors.accent : Colors.transparent,
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class _WindowToggle extends StatelessWidget {
  final String current;
  final void Function(String) onChanged;

  const _WindowToggle({required this.current, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _tab(context, 'Today', 'day', 'Trending today'),
        _tab(context, 'This week', 'week', 'Trending this week'),
      ],
    );
  }

  Widget _tab(
    BuildContext context,
    String label,
    String value,
    String semantic,
  ) {
    final selected = current == value;
    return Pressable(
      onTap: () => onChanged(value),
      selected: selected,
      semanticLabel: semantic,
      focusRadius: BorderRadius.circular(AppRadii.xs),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.minTouchTarget),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: AppType.label.copyWith(
                  fontSize: 13,
                  color: selected
                      ? AppColors.textPrimary
                      : AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 4),
              AnimatedContainer(
                duration:
                    (MediaQuery.maybeDisableAnimationsOf(context) ?? false)
                        ? Duration.zero
                        : AppMotion.base,
                curve: Curves.easeOutCubic,
                height: 2,
                width: 22,
                color: selected ? AppColors.accent : Colors.transparent,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Genre tags.

class _GenreRail extends StatelessWidget {
  final List<Genre> genres;
  final double gutter;
  final void Function(Genre genre)? onGenreTap;

  const _GenreRail({required this.genres, required this.gutter, this.onGenreTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeading(
          title: 'Browse by genre',
          subtitle: 'Filter Discover by genre',
          padding: EdgeInsets.symmetric(horizontal: gutter),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: AppSizes.minTouchTarget,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: gutter),
            physics: const BouncingScrollPhysics(),
            itemCount: genres.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final genre = genres[i];
              return Pressable(
                onTap: onGenreTap == null ? null : () => onGenreTap!(genre),
                semanticLabel: 'Browse ${genre.name} movies',
                focusRadius: BorderRadius.circular(AppRadii.sm),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadii.sm),
                    border: Border.all(color: AppColors.outline, width: 1),
                  ),
                  child: Text(
                    genre.name,
                    style: AppType.label.copyWith(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// Programme rows (poster + index).

class _ProgrammeSection extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Movie> movies;
  final void Function(Movie) onMovieTap;

  const _ProgrammeSection({
    required this.title,
    required this.subtitle,
    required this.movies,
    required this.onMovieTap,
  });

  @override
  Widget build(BuildContext context) {
    if (movies.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeading(title: title, subtitle: subtitle),
        const SizedBox(height: 4),
        for (var i = 0; i < movies.length; i++)
          ProgrammeRow(
            index: i,
            movie: movies[i],
            onTap: () => onMovieTap(movies[i]),
            showVotes: true,
            trailing: BlocBuilder<WatchlistCubit, List<Movie>>(
              builder: (context, list) {
                final saved = list.any((m) => m.id == movies[i].id);
                return IconAction(
                  icon: saved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  tooltip: saved
                      ? 'Remove from watchlist'
                      : 'Save to watchlist',
                  active: saved,
                  onPressed: () =>
                      toggleWatchlistWithFeedback(context, movies[i]),
                );
              },
            ),
          ),
      ],
    );
  }
}

// Numbered chart table (no posters).

class _ChartSection extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Movie> movies;
  final void Function(Movie) onMovieTap;

  const _ChartSection({
    required this.title,
    required this.subtitle,
    required this.movies,
    required this.onMovieTap,
  });

  @override
  Widget build(BuildContext context) {
    if (movies.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeading(title: title, subtitle: subtitle),
        const SizedBox(height: 4),
        for (var i = 0; i < movies.length; i++)
          ProgrammeRow(
            index: i,
            movie: movies[i],
            onTap: () => onMovieTap(movies[i]),
            showPoster: false,
            ratingInMeta: false,
            showVotes: true,
          ),
      ],
    );
  }
}

String _formatVotes(int votes) {
  if (votes >= 1000000) {
    return '${(votes / 1000000).toStringAsFixed(1)}M votes';
  }
  if (votes >= 1000) {
    return '${(votes / 1000).toStringAsFixed(1)}K votes';
  }
  return '$votes votes';
}
