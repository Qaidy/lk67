import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/movie_model.dart';
import '../blocs/discover/discover_cubit.dart';
import '../blocs/discover/discover_state.dart';
import '../widgets/empty_state.dart';
import '../widgets/icon_action.dart';
import '../widgets/movie_grid.dart';
import '../widgets/pressable.dart';
import '../widgets/primary_action.dart';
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
    'popularity.desc': 'Most popular',
    'vote_average.desc': 'Highest rated',
    'primary_release_date.desc': 'Newest first',
    'revenue.desc': 'Box office',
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
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<DiscoverCubit, DiscoverState>(
          builder: (context, state) {
            final wide = MediaQuery.sizeOf(context).width >= 1200;
            final gutter = wide ? AppSpacing.gutterWide : AppSpacing.gutter;
            final hasActiveFilters =
                state.selectedYear != null || state.sortBy != 'popularity.desc';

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
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Discover', style: AppType.h1),
                                const SizedBox(height: 4),
                                Text(
                                  'Filter the TMDB catalogue by genre, year and order.',
                                  style: AppType.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          IconAction(
                            icon: Icons.tune_rounded,
                            tooltip: 'Filters',
                            semanticLabel: hasActiveFilters
                                ? 'Filters (active)'
                                : 'Filters',
                            active: hasActiveFilters,
                            onPressed: _showFilters,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (state.genres.isNotEmpty)
                      SizedBox(
                        height: AppSizes.minTouchTarget,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: EdgeInsets.symmetric(horizontal: gutter),
                          physics: const BouncingScrollPhysics(),
                          itemCount: state.genres.length + 1,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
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
                    const SizedBox(height: 16),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: gutter),
                      child: Row(
                        children: [
                          Text(
                            state.status == DiscoverStatus.loading
                                ? 'Loading titles…'
                                : '${state.movies.length} titles',
                            style: AppType.meta,
                          ),
                          const Spacer(),
                          if (state.selectedYear != null) ...[
                            Semantics(
                              button: true,
                              label:
                                  'Clear year ${state.selectedYear} filter',
                              child: Pressable(
                                onTap: () {
                                  _resetScroll();
                                  context.read<DiscoverCubit>().applyFilters(
                                    clearYear: true,
                                  );
                                },
                                focusRadius: BorderRadius.circular(
                                  AppRadii.xs,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceRaised,
                                    borderRadius: BorderRadius.circular(
                                      AppRadii.xs,
                                    ),
                                    border: Border.all(
                                      color: AppColors.hairlineMid,
                                      width: 1,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '${state.selectedYear}',
                                        style: AppType.meta.copyWith(
                                          color: AppColors.textPrimary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(
                                        Icons.close_rounded,
                                        size: 14,
                                        color: AppColors.textPrimary,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                          ],
                          Text(
                            sortOptions[state.sortBy] ?? 'Most popular',
                            style: AppType.meta.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: RefreshIndicator(
                        color: AppColors.accent,
                        backgroundColor: AppColors.surface,
                        onRefresh: () =>
                            context.read<DiscoverCubit>().initialize(),
                        child: _buildBody(context, state, gutter),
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

  Widget _buildBody(BuildContext context, DiscoverState state, double gutter) {
    if (state.status == DiscoverStatus.loading && state.movies.isEmpty) {
      return CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          MovieGridShimmerSliver(
            padding: EdgeInsets.fromLTRB(
              gutter,
              10,
              gutter,
              AppSpacing.bottomClearance,
            ),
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
            message:
                state.errorMessage ??
                'The discovery feed is unavailable right now. Pull down to try again.',
            actionLabel: 'Try again',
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
            message: 'No films match this genre and year. Clear a filter to widen the search.',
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
          padding: EdgeInsets.fromLTRB(gutter, 10, gutter, 20),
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
        const SliverToBoxAdapter(
          child: SizedBox(height: AppSpacing.bottomClearance),
        ),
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
        pressedScale: 0.97,
        focusRadius: BorderRadius.circular(AppRadii.sm),
        child: AnimatedContainer(
          duration:
              (MediaQuery.maybeDisableAnimationsOf(context) ?? false)
                  ? Duration.zero
                  : AppMotion.base,
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.ink : AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadii.sm),
            border: Border.all(
              color: selected ? AppColors.ink : AppColors.outline,
              width: 1,
            ),
          ),
          child: Text(
            label,
            style: AppType.label.copyWith(
              fontSize: 13,
              color: selected ? AppColors.canvas : AppColors.textSecondary,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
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
                Text('Refine', style: AppType.h2),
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
            PrimaryAction(
              label: 'Done',
              expanded: true,
              onPressed: () => Navigator.of(context).pop(),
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
    return Text(text, style: AppType.eyebrow);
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
        pressedScale: 0.97,
        focusRadius: BorderRadius.circular(AppRadii.sm),
        child: AnimatedContainer(
          duration:
              (MediaQuery.maybeDisableAnimationsOf(context) ?? false)
                  ? Duration.zero
                  : AppMotion.base,
          curve: Curves.easeOutCubic,
          constraints: const BoxConstraints(
            minHeight: AppSizes.minTouchTarget,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.ink : AppColors.surfaceRaised,
            borderRadius: BorderRadius.circular(AppRadii.sm),
            border: Border.all(
              color: selected ? AppColors.ink : AppColors.outline,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppType.label.copyWith(
                  fontSize: 13,
                  color: selected ? AppColors.canvas : AppColors.textSecondary,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
