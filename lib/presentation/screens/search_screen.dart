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
import '../widgets/section_header.dart';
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
    'Studio Ghibli',
    'A24',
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
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.aurora),
        child: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1280),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Search',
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
                          'Movies, actors, directors — all in one place.',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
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
                                  20,
                                  8,
                                  20,
                                  132,
                                ),
                              ),
                            ],
                          );
                        }
                        if (state.status == SearchStatus.error) {
                          return EmptyState(
                            icon: Icons.cloud_off_rounded,
                            title: 'Search failed',
                            message: state.errorMessage ?? 'Something went wrong while searching. Give it another go.',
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
                                child: SectionHeader(
                                  title: 'People',
                                  subtitle: '${state.people.length} matches',
                                ),
                              ),
                              SliverToBoxAdapter(
                                child: SizedBox(
                                  height:
                                      106 +
                                      MediaQuery.textScalerOf(context)
                                          .scale(34),
                                  child: ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    padding: const EdgeInsets.fromLTRB(
                                      20,
                                      14,
                                      20,
                                      0,
                                    ),
                                    physics: const BouncingScrollPhysics(),
                                    itemCount: state.people.take(12).length,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(width: 16),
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
                                padding: const EdgeInsets.only(top: 24),
                                child: SectionHeader(
                                  title: 'Movies',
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
                                20,
                                16,
                                20,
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
                              child: SizedBox(height: 120),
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
      child: SizedBox(
        width: 82,
        child: Column(
          children: [
            Container(
              width: 72,
              height: 72,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.accentGradient,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.20),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: TmdbImage(
                imageUrl: EnvConfig.profileUrl(person.profilePath),
                borderRadius: BorderRadius.circular(99),
                fallbackIcon: Icons.person_rounded,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              person.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              person.knownForDepartment,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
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
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 130),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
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
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.accent.withValues(alpha: 0.28),
                        AppColors.accent.withValues(alpha: 0.02),
                      ],
                    ),
                    border: Border.all(
                      color: AppColors.accent.withValues(alpha: 0.25),
                      width: 0.8,
                    ),
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: AppColors.accentBright,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Looking for something?',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.2,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Search a title, an actor or a director. Results appear as you type.',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12.5,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            'TRENDING SEARCHES',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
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
                      pressedScale: 0.95,
                      child: Container(
                        constraints: const BoxConstraints(
                          minHeight: AppSizes.minTouchTarget,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceRaised,
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                          border: Border.all(
                            color: AppColors.hairline,
                            width: 0.7,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.north_west_rounded,
                              size: 14,
                              color: AppColors.textMuted,
                            ),
                            const SizedBox(width: 7),
                            Text(
                              term,
                              style: const TextStyle(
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
