import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/movie_model.dart';
import '../blocs/discover/discover_cubit.dart';
import '../blocs/discover/discover_state.dart';
import '../widgets/empty_state.dart';
import '../widgets/glass_icon_button.dart';
import '../widgets/movie_grid.dart';
import '../widgets/pressable.dart';
import '../widgets/shimmer_loading.dart';
import 'movie_detail_screen.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final ScrollController _scroll = ScrollController();

  static const sortOptions = <String, String>{
    'popularity.desc': 'Most Popular',
    'vote_average.desc': 'Highest Rated',
    'primary_release_date.desc': 'Newest First',
    'revenue.desc': 'Box Office',
  };

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 420) {
        context.read<DiscoverCubit>().loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _openMovie(Movie m) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MovieDetailScreen(
          movieId: m.id,
          initialTitle: m.title,
          initialPosterPath: m.posterPath,
          initialBackdropPath: m.backdropPath,
        ),
      ),
    );
  }

  void _showFilters() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      builder: (_) => const _FilterSheet(),
    ).then((_) {
      // Applying a filter replaces the result set; don't leave the user
      // stranded halfway down the previous one.
      if (!mounted || !_scroll.hasClients) return;
      _scroll.jumpTo(0);
    });
  }

  void _resetScroll() {
    if (!_scroll.hasClients) return;
    _scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.aurora),
        child: BlocBuilder<DiscoverCubit, DiscoverState>(
          builder: (context, state) {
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
                                    'Discover',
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
                                    'Find your next obsession.',
                                    style: TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            GlassIconButton(
                              icon: Icons.tune_rounded,
                              tooltip: 'Filters',
                              semanticLabel:
                                  state.selectedYear != null ||
                                      state.sortBy != 'popularity.desc'
                                  ? 'Filters (active)'
                                  : 'Filters',
                              active:
                                  state.selectedYear != null ||
                                  state.sortBy != 'popularity.desc',
                              onPressed: _showFilters,
                              size: AppSizes.minTouchTarget,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      if (state.genres.isNotEmpty)
                        SizedBox(
                          height: AppSizes.minTouchTarget,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            physics: const BouncingScrollPhysics(),
                            itemCount: state.genres.length + 1,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 8),
                            itemBuilder: (ctx, i) {
                              if (i == 0) {
                                return _GenreChip(
                                  label: 'All',
                                  selected: state.selectedGenreId == null,
                                  onTap: () {
                                    _resetScroll();
                                    ctx.read<DiscoverCubit>().applyFilters(
                                      clearGenre: true,
                                    );
                                  },
                                );
                              }
                              final genre = state.genres[i - 1];
                              return _GenreChip(
                                label: genre.name,
                                selected: state.selectedGenreId == genre.id,
                                onTap: () {
                                  _resetScroll();
                                  ctx.read<DiscoverCubit>().applyFilters(
                                    genreId: genre.id,
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      const SizedBox(height: 18),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          children: [
                            Text(
                              state.status == DiscoverStatus.loading
                                  ? 'Loading titles…'
                                  : '${state.movies.length} titles',
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const Spacer(),
                            if (state.selectedYear != null) ...[
                              Semantics(
                                button: true,
                                label: 'Clear year ${state.selectedYear} filter',
                                child: Pressable(
                                  onTap: () {
                                    _resetScroll();
                                    context.read<DiscoverCubit>().applyFilters(
                                      clearYear: true,
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.accent.withValues(
                                        alpha: 0.16,
                                      ),
                                      borderRadius: BorderRadius.circular(
                                        AppRadii.pill,
                                      ),
                                      border: Border.all(
                                        color: AppColors.accent.withValues(
                                          alpha: 0.4,
                                        ),
                                        width: 0.7,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          '${state.selectedYear}',
                                          style: const TextStyle(
                                            color: AppColors.accentBright,
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        const Icon(
                                          Icons.close_rounded,
                                          size: 13,
                                          color: AppColors.accentBright,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            Text(
                              sortOptions[state.sortBy] ?? 'Most Popular',
                              style: const TextStyle(
                                color: AppColors.accentBright,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Expanded(
                        child: RefreshIndicator(
                          color: AppColors.accent,
                          backgroundColor: AppColors.surfaceRaised,
                          onRefresh: () =>
                              context.read<DiscoverCubit>().initialize(),
                          child: _buildBody(context, state),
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

  Widget _buildBody(BuildContext context, DiscoverState state) {
    if (state.status == DiscoverStatus.loading && state.movies.isEmpty) {
      return CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          MovieGridShimmerSliver(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 132),
          ),
        ],
      );
    }

    if (state.status == DiscoverStatus.error && state.movies.isEmpty) {
      return SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.55,
          child: EmptyState(
            icon: Icons.cloud_off_rounded,
            title: 'Could not load titles',
            message: state.errorMessage ?? 'The discovery feed is unavailable right now. Pull down to try again.',
            actionLabel: 'Retry',
            onAction: () => context.read<DiscoverCubit>().initialize(),
          ),
        ),
      );
    }

    if (state.movies.isEmpty) {
      return SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.55,
          child: EmptyState(
            icon: Icons.filter_alt_off_rounded,
            title: 'No matches',
            message: 'Try a different genre or clear the filters.',
            actionLabel: 'Reset filters',
            onAction: () => context.read<DiscoverCubit>().applyFilters(
              clearGenre: true,
              clearYear: true,
              sortBy: 'popularity.desc',
            ),
          ),
        ),
      );
    }

    return CustomScrollView(
      controller: _scroll,
      physics: const BouncingScrollPhysics(),
      slivers: [
        MovieGridSliver(
          movies: state.movies,
          onTap: _openMovie,
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        ),
        if (state.status == DiscoverStatus.loadingMore)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(bottom: 24),
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
          )
        else if (state.errorMessage != null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              child: Center(
                child: TextButton.icon(
                  onPressed: () => context.read<DiscoverCubit>().loadMore(),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Could not load more. Tap to retry'),
                ),
              ),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 112)),
      ],
    );
  }
}

class _GenreChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _GenreChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Pressable(
        onTap: onTap,
        pressedScale: 0.95,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: selected ? AppColors.accentGradient : null,
            color: selected ? null : AppColors.surfaceRaised,
            borderRadius: BorderRadius.circular(AppRadii.pill),
            border: Border.all(
              color: selected ? Colors.transparent : AppColors.hairline,
              width: 0.7,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppColors.accentFill.withValues(alpha: 0.28),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.textSecondary,
              fontSize: 13,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterSheet extends StatelessWidget {
  const _FilterSheet();

  static const years = [null, 2026, 2025, 2024, 2023, 2022, 2021, 2020];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DiscoverCubit>().state;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Refine',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    context.read<DiscoverCubit>().applyFilters(
                      clearGenre: true,
                      clearYear: true,
                      sortBy: 'popularity.desc',
                    );
                    Navigator.of(context).pop();
                  },
                  child: const Text('Reset'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const _SheetLabel('Sort by'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _DiscoverScreenState.sortOptions.entries.map((entry) {
                final selected = state.sortBy == entry.key;
                return _SheetChip(
                  label: entry.value,
                  selected: selected,
                  onTap: () => context.read<DiscoverCubit>().applyFilters(
                    sortBy: entry.key,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 22),
            const _SheetLabel('Release year'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: years.map((year) {
                final selected = state.selectedYear == year;
                return _SheetChip(
                  label: year == null ? 'Any' : '$year',
                  selected: selected,
                  onTap: () => year == null
                      ? context.read<DiscoverCubit>().applyFilters(
                          clearYear: true,
                        )
                      : context.read<DiscoverCubit>().applyFilters(year: year),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Done'),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _SheetLabel extends StatelessWidget {
  final String text;
  const _SheetLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.textMuted,
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.9,
      ),
    );
  }
}

class _SheetChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SheetChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Pressable(
        onTap: onTap,
        pressedScale: 0.95,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          constraints: const BoxConstraints(
            minHeight: AppSizes.minTouchTarget,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          decoration: BoxDecoration(
            color: selected ? AppColors.accentFill : AppColors.surfaceRaised,
            borderRadius: BorderRadius.circular(AppRadii.pill),
            border: Border.all(
              color: selected ? AppColors.accentFill : AppColors.hairline,
              width: 0.7,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.textSecondary,
              fontSize: 13,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
