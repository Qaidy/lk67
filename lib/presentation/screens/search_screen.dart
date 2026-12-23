import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/env_config.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/movie_model.dart';
import '../blocs/search/search_bloc.dart';
import '../blocs/search/search_event.dart';
import '../blocs/search/search_state.dart';
import '../widgets/empty_state.dart';
import '../widgets/movie_grid.dart';
import '../widgets/pressable.dart';
import '../widgets/section_heading.dart';
import '../widgets/shimmer_loading.dart';
import '../widgets/tmdb_image.dart';
import 'movie_detail_screen.dart';
import 'person_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  final _focus = FocusNode();

  static const _suggestions = [
    'Dune',
    'Oppenheimer',
    'Interstellar',
    'The Batman',
    'Spirited Away',
    'Parasite',
  ];

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 320) {
        context.read<SearchBloc>().add(const SearchLoadMoreMovies());
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _submit(String value) {
    _ctrl.text = value;
    _ctrl.selection = TextSelection.collapsed(offset: value.length);
    setState(() {});
    context.read<SearchBloc>().add(SearchQueryChanged(value));
    _focus.unfocus();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.maxContentWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.gutter,
                    20,
                    AppSpacing.gutter,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Search', style: AppType.h1),
                      const SizedBox(height: 4),
                      Text(
                        'Find a film, actor or director in the TMDB catalogue.',
                        style: AppType.bodySmall,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.gutter,
                    18,
                    AppSpacing.gutter,
                    14,
                  ),
                  child: TextField(
                    controller: _ctrl,
                    focusNode: _focus,
                    textInputAction: TextInputAction.search,
                    onSubmitted: _submit,
                    onChanged: (v) {
                      setState(() {});
                      context.read<SearchBloc>().add(SearchQueryChanged(v));
                    },
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search movies, actors, directors…',
                      prefixIcon: const Icon(Icons.search_rounded, size: 21),
                      suffixIcon: _ctrl.text.isNotEmpty
                          ? IconButton(
                              tooltip: 'Clear search',
                              icon: const Icon(Icons.close_rounded, size: 18),
                              onPressed: () {
                                _ctrl.clear();
                                setState(() {});
                                context.read<SearchBloc>().add(
                                  const SearchCleared(),
                                );
                              },
                            )
                          : null,
                    ),
                  ),
                ),
                Expanded(
                  child: BlocBuilder<SearchBloc, SearchState>(
                    builder: (context, state) {
                      if (state.status == SearchStatus.initial) {
                        return _SearchIdle(
                          suggestions: _suggestions,
                          onSuggestion: _submit,
                        );
                      }
                      if (state.status == SearchStatus.loading) {
                        return CustomScrollView(
                          physics: const BouncingScrollPhysics(),
                          slivers: [
                            MovieGridShimmerSliver(
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.gutter,
                                8,
                                AppSpacing.gutter,
                                AppSpacing.bottomClearance,
                              ),
                            ),
                          ],
                        );
                      }
                      if (state.status == SearchStatus.error) {
                        return EmptyState(
                          icon: Icons.cloud_off_rounded,
                          title: 'Search failed',
                          message:
                              state.errorMessage ??
                              'Something went wrong while searching. Try again.',
                          actionLabel: 'Try again',
                          onAction: () => context.read<SearchBloc>().add(
                            SearchQueryChanged(state.query),
                          ),
                        );
                      }
                      if (state.movies.isEmpty && state.people.isEmpty) {
                        return EmptyState(
                          icon: Icons.search_off_rounded,
                          title: 'No results',
                          message:
                              'Nothing matched “${state.query}”. Try a different title or name.',
                        );
                      }

                      return CustomScrollView(
                        controller: _scroll,
                        physics: const BouncingScrollPhysics(),
                        slivers: [
                          if (state.people.isNotEmpty) ...[
                            const SliverToBoxAdapter(
                              child: SizedBox(height: 4),
                            ),
                            SliverToBoxAdapter(
                              child: SectionHeading(
                                title: 'People',
                                subtitle:
                                    '${state.people.length} ${state.people.length == 1 ? 'match' : 'matches'}',
                              ),
                            ),
                            SliverToBoxAdapter(
                              child: SizedBox(
                                height:
                                    162 +
                                    MediaQuery.textScalerOf(context).scale(46),
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  padding: const EdgeInsets.fromLTRB(
                                    AppSpacing.gutter,
                                    14,
                                    AppSpacing.gutter,
                                    0,
                                  ),
                                  physics: const BouncingScrollPhysics(),
                                  itemCount: state.people.take(12).length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(width: 12),
                                  itemBuilder: (_, i) {
                                    final person = state.people[i];
                                    return _PersonTile(
                                      person: person,
                                      onTap: () => Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => PersonDetailScreen(
                                            personId: person.id,
                                            initialName: person.name,
                                            initialProfilePath:
                                                person.profilePath,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ],
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.only(
                                top: state.people.isNotEmpty ? 24 : 4,
                              ),
                              child: SectionHeading(
                                title: 'Films',
                                subtitle:
                                    state.status == SearchStatus.loadingMore
                                    ? 'Loading more…'
                                    : '${state.movies.length} titles',
                              ),
                            ),
                          ),
                          MovieGridSliver(
                            movies: state.movies,
                            onTap: _openMovie,
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.gutter,
                              16,
                              AppSpacing.gutter,
                              16,
                            ),
                          ),
                          if (state.status == SearchStatus.loadingMore)
                            const SliverToBoxAdapter(
                              child: Padding(
                                padding: EdgeInsets.only(bottom: 24),
                                child: Center(
                                  child: SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                ),
                              ),
                            )
                          else if (state.errorMessage != null)
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  4,
                                  20,
                                  20,
                                ),
                                child: Center(
                                  child: TextButton.icon(
                                    onPressed: () => context
                                        .read<SearchBloc>()
                                        .add(const SearchLoadMoreMovies()),
                                    icon: const Icon(
                                      Icons.refresh_rounded,
                                      size: 18,
                                    ),
                                    label: const Text(
                                      'Could not load more. Tap to retry',
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          const SliverToBoxAdapter(
                            child: SizedBox(height: AppSpacing.bottomClearance),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PersonTile extends StatelessWidget {
  final PersonSearchItem person;
  final VoidCallback onTap;

  const _PersonTile({required this.person, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      focusRadius: BorderRadius.circular(AppRadii.sm),
      semanticLabel: '${person.name}, ${person.knownForDepartment}',
      child: SizedBox(
        width: 108,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.sm),
              child: TmdbImage(
                imageUrl: EnvConfig.profileUrl(person.profilePath),
                width: 108,
                height: 132,
                fallbackIcon: Icons.person_rounded,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              person.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppType.label.copyWith(fontSize: 12.5, height: 1.25),
            ),
            const SizedBox(height: 2),
            Text(
              person.knownForDepartment,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppType.meta.copyWith(fontSize: 11.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchIdle extends StatelessWidget {
  final List<String> suggestions;
  final void Function(String) onSuggestion;

  const _SearchIdle({required this.suggestions, required this.onSuggestion});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        8,
        AppSpacing.gutter,
        AppSpacing.bottomClearance,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadii.sm),
              border: Border.all(color: AppColors.hairline, width: 1),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.search_rounded,
                  color: AppColors.textMuted,
                  size: 22,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Search the catalogue', style: AppType.label),
                      const SizedBox(height: 4),
                      Text(
                        'Enter a film title, an actor or a director. Results appear as you type.',
                        style: AppType.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Text('Suggested searches', style: AppType.h3),
          const SizedBox(height: 4),
          Text(
            'Start with one of these titles.',
            style: AppType.bodySmall,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: suggestions
                .map(
                  (term) => Semantics(
                    button: true,
                    label: 'Search $term',
                    child: Pressable(
                      onTap: () => onSuggestion(term),
                      pressedScale: 0.97,
                      focusRadius: BorderRadius.circular(AppRadii.sm),
                      child: Container(
                        constraints: const BoxConstraints(
                          minHeight: AppSizes.minTouchTarget,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceRaised,
                          borderRadius: BorderRadius.circular(AppRadii.sm),
                          border: Border.all(
                            color: AppColors.outline,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.search_rounded,
                              size: 14,
                              color: AppColors.textMuted,
                            ),
                            const SizedBox(width: 7),
                            Text(
                              term,
                              style: AppType.label.copyWith(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
