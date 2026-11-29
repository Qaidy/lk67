import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/env_config.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/movie_model.dart';
import '../blocs/home/home_cubit.dart';
import '../blocs/home/home_state.dart';
import '../blocs/watchlist/watchlist_cubit.dart';
import '../widgets/empty_state.dart';
import '../widgets/glass_icon_button.dart';
import '../widgets/gradient_button.dart';
import '../widgets/lk67_wordmark.dart';
import '../widgets/movie_horizontal_list.dart';
import '../widgets/pressable.dart';
import '../widgets/rating_badge.dart';
import '../widgets/section_header.dart';
import '../widgets/shimmer_loading.dart';
import '../widgets/tmdb_image.dart';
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
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 8), (_) {
      if (!_heroController.hasClients) return;
      final count = context.read<HomeCubit>().state.trending.take(6).length;
      if (count <= 1) return;
      _heroController.animateToPage(
        (_heroIndex + 1) % count,
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _heroController.dispose();
    super.dispose();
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
                title: 'Connection lost',
                message: state.errorMessage ?? 'We could not reach the LK67 library. Check your connection and try again.',
                actionLabel: 'Try again',
                onAction: () => context.read<HomeCubit>().loadHomeData(),
              ),
            );
          }

          final featured = state.trending.take(6).toList();

          return RefreshIndicator(
            color: AppColors.accent,
            backgroundColor: AppColors.surfaceRaised,
            onRefresh: () => context.read<HomeCubit>().loadHomeData(),
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: _HeroSection(
                    featured: featured,
                    controller: _heroController,
                    currentIndex: _heroIndex,
                    onIndexChanged: (i) => setState(() => _heroIndex = i),
                    onMovieTap: (m) => _openMovie(context, m),
                    trendingWindow: state.trendingWindow,
                    onWindowChange: _changeWindow,
                    onSearchTap: widget.onSearchTap,
                  ),
                ),
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (state.genres.isNotEmpty) ...[
                        const SizedBox(height: 26),
                        _GenreRail(
                          genres: state.genres,
                          onGenreTap: widget.onBrowseGenre,
                        ),
                      ],
                      const SizedBox(height: 30),
                      MovieHorizontalList(
                        title: 'Trending Now',
                        subtitle: state.trendingWindow == 'day'
                            ? 'What everyone is watching today'
                            : 'The biggest titles this week',
                        movies: state.trending,
                        onMovieTap: (m) => _openMovie(context, m),
                        trailing: _WindowToggle(
                          current: state.trendingWindow,
                          onChanged: _changeWindow,
                        ),
                      ),
                      const SizedBox(height: 34),
                      MovieHorizontalList(
                        title: 'Now Playing',
                        subtitle: 'In theaters right now',
                        movies: state.nowPlaying,
                        onMovieTap: (m) => _openMovie(context, m),
                      ),
                      const SizedBox(height: 34),
                      MovieHorizontalList(
                        title: 'Popular',
                        subtitle: 'The most talked-about films',
                        movies: state.popular,
                        onMovieTap: (m) => _openMovie(context, m),
                      ),
                      const SizedBox(height: 34),
                      MovieHorizontalList(
                        title: 'Top Rated',
                        subtitle: 'Critically adored, endlessly rewatched',
                        movies: state.topRated,
                        onMovieTap: (m) => _openMovie(context, m),
                      ),
                      const SizedBox(height: 34),
                      MovieHorizontalList(
                        title: 'Coming Soon',
                        subtitle: 'On the horizon',
                        movies: state.upcoming,
                        onMovieTap: (m) => _openMovie(context, m),
                      ),
                      const SizedBox(height: 132),
                    ],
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

// ─── Hero ───────────────────────────────────────────────────────────────────

class _HeroSection extends StatelessWidget {
  final List<Movie> featured;
  final PageController controller;
  final int currentIndex;
  final void Function(int) onIndexChanged;
  final void Function(Movie) onMovieTap;
  final String trendingWindow;
  final void Function(String) onWindowChange;
  final VoidCallback? onSearchTap;

  const _HeroSection({
    required this.featured,
    required this.controller,
    required this.currentIndex,
    required this.onIndexChanged,
    required this.onMovieTap,
    required this.trendingWindow,
    required this.onWindowChange,
    this.onSearchTap,
  });

  @override
  Widget build(BuildContext context) {
    if (featured.isEmpty) return const SizedBox.shrink();
    final size = MediaQuery.sizeOf(context);
    final heroH = (size.height * 0.74).clamp(540.0, 720.0);
    final movie = featured[currentIndex.clamp(0, featured.length - 1)];

    return SizedBox(
      height: heroH,
      child: Stack(
        children: [
          Positioned.fill(
            child: PageView.builder(
              controller: controller,
              physics: const BouncingScrollPhysics(),
              itemCount: featured.length,
              onPageChanged: onIndexChanged,
              itemBuilder: (_, i) => TmdbImage(
                imageUrl: EnvConfig.backdropUrl(featured[i].backdropPath),
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
              ),
            ),
          ),

          // Cinematic scrim + faint blue bloom from the bottom-left.
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(color: Colors.transparent),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(-0.9, 0.85),
                    radius: 0.9,
                    colors: [
                      AppColors.accent.withValues(alpha: 0.16),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Top bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(
                children: [
                  const Lk67Wordmark(size: 21),
                  const Spacer(),
                  GlassIconButton(
                    icon: Icons.search_rounded,
                    tooltip: 'Search movies',
                    onPressed: onSearchTap,
                    size: 40,
                  ),
                ],
              ),
            ),
          ),

          // Bottom content
          Positioned(
            left: 20,
            right: 20,
            bottom: 24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const _Eyebrow(label: 'FEATURED'),
                    const SizedBox(width: 8),
                    RatingBadge(rating: movie.voteAverage, large: true),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        '#${currentIndex + 1} in ${trendingWindow == 'day' ? 'today' : 'this week'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 320),
                  switchInCurve: Curves.easeOutCubic,
                  transitionBuilder: (child, animation) {
                    final slide = Tween<Offset>(
                      begin: const Offset(0, 0.08),
                      end: Offset.zero,
                    ).animate(animation);
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(position: slide, child: child),
                    );
                  },
                  child: Text(
                    movie.title,
                    key: ValueKey(movie.id),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.0,
                      height: 1.04,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      movie.releaseYear,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const _Dot(),
                    Text(
                      _formatVotes(movie.voteCount),
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12.5,
                      ),
                    ),
                    const _Dot(),
                    const Text(
                      'HD',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  movie.overview.isEmpty
                      ? 'A new story is waiting for you.'
                      : movie.overview,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 13.5,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    GradientButton(
                      label: 'View Details',
                      icon: Icons.play_arrow_rounded,
                      onPressed: () => onMovieTap(movie),
                    ),
                    const SizedBox(width: 10),
                    BlocBuilder<WatchlistCubit, List<Movie>>(
                      builder: (context, list) {
                        final saved = list.any((m) => m.id == movie.id);
                        return GlassIconButton(
                          icon: saved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_add_outlined,
                          tooltip: saved
                              ? 'Remove from watchlist'
                              : 'Save to watchlist',
                          active: saved,
                          size: 48,
                          onPressed: () =>
                              context.read<WatchlistCubit>().toggleMovie(movie),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    _DotIndicator(
                      count: featured.length,
                      current: currentIndex,
                    ),
                    const Spacer(),
                    Text(
                      '${(currentIndex + 1).toString().padLeft(2, '0')} / ${featured.length.toString().padLeft(2, '0')}',
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Eyebrow extends StatelessWidget {
  final String label;
  const _Eyebrow({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.45),
          width: 0.7,
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.accentBright,
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.3,
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 3,
      height: 3,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.textDisabled,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _DotIndicator extends StatelessWidget {
  final int count;
  final int current;

  const _DotIndicator({required this.count, required this.current});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(count, (i) {
        final active = i == current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.only(right: 5),
          width: active ? 20 : 5,
          height: 5,
          decoration: BoxDecoration(
            gradient: active ? AppColors.accentGradient : null,
            color: active ? null : Colors.white.withValues(alpha: 0.22),
            borderRadius: BorderRadius.circular(99),
          ),
        );
      }),
    );
  }
}

// ─── Genre rail ─────────────────────────────────────────────────────────────

class _GenreRail extends StatelessWidget {
  final List<Genre> genres;
  final void Function(Genre genre)? onGenreTap;

  const _GenreRail({required this.genres, this.onGenreTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Browse by Genre',
          subtitle: 'Pick a mood and dive in',
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            physics: const BouncingScrollPhysics(),
            itemCount: genres.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final genre = genres[i];
              return Pressable(
                onTap: onGenreTap == null ? null : () => onGenreTap!(genre),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceRaised,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: AppColors.hairline, width: 0.7),
                  ),
                  child: Text(
                    genre.name,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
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

// ─── Trending window toggle ─────────────────────────────────────────────────

class _WindowToggle extends StatelessWidget {
  final String current;
  final void Function(String) onChanged;

  const _WindowToggle({required this.current, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: AppColors.hairline, width: 0.7),
      ),
      padding: const EdgeInsets.all(3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [_chip('Today', 'day'), _chip('Week', 'week')],
      ),
    );
  }

  Widget _chip(String label, String value) {
    final selected = current == value;
    return GestureDetector(
      onTap: () => onChanged(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.accentGradient : null,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : AppColors.textMuted,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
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
