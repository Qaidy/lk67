import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config/env_config.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/movie_model.dart';
import '../../data/repositories/tmdb_repository.dart';
import '../blocs/movie_detail/movie_detail_cubit.dart';
import '../blocs/movie_detail/movie_detail_state.dart';
import '../blocs/watchlist/watchlist_cubit.dart';
import '../widgets/banner_backdrop.dart';
import '../widgets/empty_state.dart';
import '../widgets/expandable_text.dart';
import '../widgets/icon_action.dart';
import '../widgets/movie_rail.dart';
import '../widgets/pressable.dart';
import '../widgets/primary_action.dart';
import '../widgets/rating_mark.dart';
import '../widgets/section_heading.dart';
import '../widgets/shimmer_loading.dart';
import '../widgets/tmdb_image.dart';
import '../widgets/watchlist_feedback.dart';
import 'person_detail_screen.dart';

class MovieDetailScreen extends StatelessWidget {
  final int movieId;
  final String? initialTitle;
  final String? initialPosterPath;
  final String? initialBackdropPath;

  const MovieDetailScreen({
    super.key,
    required this.movieId,
    this.initialTitle,
    this.initialPosterPath,
    this.initialBackdropPath,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          MovieDetailCubit(context.read<TmdbRepository>())
            ..loadMovieDetail(movieId),
      child: _DetailView(
        movieId: movieId,
        initialTitle: initialTitle,
        initialPosterPath: initialPosterPath,
        initialBackdropPath: initialBackdropPath,
      ),
    );
  }
}

class _DetailView extends StatelessWidget {
  final int movieId;
  final String? initialTitle;
  final String? initialPosterPath;
  final String? initialBackdropPath;

  const _DetailView({
    required this.movieId,
    this.initialTitle,
    this.initialPosterPath,
    this.initialBackdropPath,
  });

  void _openMovie(BuildContext context, Movie m) {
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

  Future<void> _openUrl(BuildContext context, String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the video.')),
      );
    }
  }

  void _showReview(BuildContext context, MovieReview review) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      builder: (_) => _ReviewSheet(review: review),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocBuilder<MovieDetailCubit, MovieDetailState>(
        builder: (context, state) {
          final detail = state.detail;
          final title = detail?.title ?? initialTitle ?? 'Loading…';
          final backdrop = detail?.backdropPath ?? initialBackdropPath;
          final poster = detail?.posterPath ?? initialPosterPath;
          final size = MediaQuery.sizeOf(context);
          final isLandscape = size.width > size.height;
          final topPad = MediaQuery.paddingOf(context).top + 48;
          final backdropH = size.width * 9 / 16;
          final headerH = isLandscape
              ? (size.height * 0.62).clamp(300.0, 460.0)
              : (topPad + backdropH + 16.0).clamp(260.0, 420.0);
          const backdropSize = 'w1280';
          final wide = size.width >= 1200;
          final gutter = wide ? AppSpacing.gutterWide : AppSpacing.gutter;

          MovieVideo? trailer;
          if (detail != null) {
            for (final v in detail.videos) {
              if (v.isYoutube) {
                trailer = v;
                break;
              }
            }
          }

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                expandedHeight: headerH,
                pinned: true,
                stretch: true,
                backgroundColor: AppColors.background,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                scrolledUnderElevation: 0,
                leadingWidth: 60,
                automaticallyImplyLeading: false,
                leading: Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Center(
                    child: IconAction(
                      icon: Icons.arrow_back_rounded,
                      tooltip: 'Back',
                      onArtwork: true,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ),
                actions: [
                  if (detail != null)
                    BlocBuilder<WatchlistCubit, List<Movie>>(
                      builder: (ctx, list) {
                        final saved = list.any((m) => m.id == detail.id);
                        return Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: Center(
                            child: IconAction(
                              icon: saved
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              tooltip: saved
                                  ? 'Remove from watchlist'
                                  : 'Save to watchlist',
                              active: saved,
                              onArtwork: true,
                              onPressed: () => toggleWatchlistWithFeedback(
                                ctx,
                                detail.toMovie(),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  stretchModes: const [StretchMode.zoomBackground],
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      BannerBackdrop(
                        imageUrl: EnvConfig.backdropUrl(
                          backdrop,
                          size: backdropSize,
                        ),
                        fallbackUrl: EnvConfig.posterUrl(poster),
                        portraitAlignment: Alignment.topCenter,
                        landscapeAlignment: Alignment.center,
                        portraitPadding: EdgeInsets.only(top: topPad),
                        memCacheWidth: 1600,
                      ),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: AppColors.detailScrim,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Poster + title.
              _constrainedSliver(
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: gutter),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _Poster(path: poster, fallbackPath: backdrop),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (detail != null)
                              Text(
                                '${detail.releaseYear}  ·  ${detail.formattedRuntime}',
                                style: AppType.meta,
                              ),
                            const SizedBox(height: 8),
                            Text(
                              title,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: AppType.h1.copyWith(
                                fontSize: 30,
                                height: 1.06,
                              ),
                            ),
                            if (detail?.tagline.isNotEmpty == true) ...[
                              const SizedBox(height: 8),
                              Text(
                                detail!.tagline,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppType.quote,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Actions.
              _constrainedSliver(
                Padding(
                  padding: EdgeInsets.fromLTRB(gutter, 20, gutter, 0),
                  child: detail == null
                      ? const _ActionsShimmer()
                      : Row(
                          children: [
                            if (trailer != null)
                              PrimaryAction(
                                label: 'Watch trailer',
                                icon: Icons.play_arrow_rounded,
                                tone: ActionTone.primary,
                                onPressed: () =>
                                    _openUrl(context, trailer!.youtubeUrl),
                              )
                            else
                              BlocBuilder<WatchlistCubit, List<Movie>>(
                                builder: (ctx, list) {
                                  final saved = list.any(
                                    (m) => m.id == detail.id,
                                  );
                                  return PrimaryAction(
                                    label: saved
                                        ? 'Saved to watchlist'
                                        : 'Save to watchlist',
                                    icon: saved
                                        ? Icons.bookmark_rounded
                                        : Icons.bookmark_add_outlined,
                                    tone: ActionTone.primary,
                                    onPressed: () =>
                                        toggleWatchlistWithFeedback(
                                          ctx,
                                          detail.toMovie(),
                                        ),
                                  );
                                },
                              ),
                            if (trailer != null) ...[
                              const SizedBox(width: 10),
                              BlocBuilder<WatchlistCubit, List<Movie>>(
                                builder: (ctx, list) {
                                  final saved = list.any(
                                    (m) => m.id == detail.id,
                                  );
                                  return IconAction(
                                    icon: saved
                                        ? Icons.bookmark_rounded
                                        : Icons.bookmark_border_rounded,
                                    tooltip: saved
                                        ? 'Remove from watchlist'
                                        : 'Save to watchlist',
                                    active: saved,
                                    size: AppSizes.primaryControlHeight,
                                    onPressed: () =>
                                        toggleWatchlistWithFeedback(
                                          ctx,
                                          detail.toMovie(),
                                        ),
                                  );
                                },
                              ),
                            ],
                          ],
                        ),
                ),
              ),

              // Facts.
              _constrainedSliver(
                Padding(
                  padding: EdgeInsets.fromLTRB(gutter, 20, gutter, 0),
                  child: detail == null
                      ? const _StatsShimmer()
                      : Container(
                          decoration: const BoxDecoration(
                            border: Border(
                              top: BorderSide(
                                color: AppColors.hairline,
                                width: 1,
                              ),
                              bottom: BorderSide(
                                color: AppColors.hairline,
                                width: 1,
                              ),
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          child: Row(
                            children: [
                              _Fact(
                                label: 'TMDB rating',
                                value: detail.voteAverage > 0
                                    ? detail.voteAverage.toStringAsFixed(1)
                                    : 'N/A',
                              ),
                              _Fact(
                                label: 'Votes',
                                value: _compactNumber(detail.voteCount),
                              ),
                              _Fact(
                                label: 'Runtime',
                                value: detail.formattedRuntime,
                              ),
                            ],
                          ),
                        ),
                ),
              ),

              // Genres.
              if (detail != null && detail.genres.isNotEmpty)
                _constrainedSliver(
                  Padding(
                    padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 0),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: detail.genres
                          .map((g) => _GenreTag(g.name))
                          .toList(),
                    ),
                  ),
                ),

              // Body states.
              if (state.status == MovieDetailStatus.loading)
                _constrainedSliver(const _BodyShimmer())
              else if (state.status == MovieDetailStatus.error)
                _constrainedSliver(
                  SizedBox(
                    height: 320,
                    child: EmptyState(
                      icon: Icons.cloud_off_rounded,
                      title: 'Could not load this film',
                      message:
                          state.errorMessage ??
                          'The details are unavailable right now. Try again.',
                      actionLabel: 'Try again',
                      onAction: () => context
                          .read<MovieDetailCubit>()
                          .loadMovieDetail(movieId),
                    ),
                  ),
                )
              else if (detail != null) ...[
                // Synopsis.
                _constrainedSliver(
                  Padding(
                    padding: EdgeInsets.fromLTRB(gutter, 28, gutter, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionHeading(
                          title: 'Synopsis',
                          padding: EdgeInsets.zero,
                        ),
                        const SizedBox(height: 12),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 820),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ExpandableText(
                                text: detail.overview.isNotEmpty
                                    ? detail.overview
                                    : 'No synopsis is available for this film yet.',
                                maxLines: 5,
                              ),
                              if (detail.director != null) ...[
                                const SizedBox(height: 12),
                                Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: 'Directed by  ',
                                        style: AppType.meta,
                                      ),
                                      TextSpan(
                                        text: detail.director!.name,
                                        style: AppType.meta.copyWith(
                                          color: AppColors.textPrimary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Where to watch.
                if (state.watchProviders != null &&
                    !state.watchProviders!.isEmpty)
                  _constrainedSliver(
                    Padding(
                      padding: EdgeInsets.fromLTRB(gutter, 28, gutter, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionHeading(
                            title: 'Where to watch',
                            padding: EdgeInsets.zero,
                          ),
                          const SizedBox(height: 12),
                          _WatchProviders(providers: state.watchProviders!),
                        ],
                      ),
                    ),
                  ),

                // Trailers.
                if (detail.videos.any((v) => v.isYoutube))
                  _constrainedSliver(
                    Padding(
                      padding: EdgeInsets.fromLTRB(gutter, 28, gutter, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionHeading(
                            title: 'Trailers and clips',
                            padding: EdgeInsets.zero,
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            height:
                                150 +
                                MediaQuery.textScalerOf(context).scale(42),
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              padding: EdgeInsets.zero,
                              physics: const BouncingScrollPhysics(),
                              itemCount: detail.videos
                                  .where((v) => v.isYoutube)
                                  .length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 12),
                              itemBuilder: (_, i) {
                                final video = detail.videos
                                    .where((v) => v.isYoutube)
                                    .elementAt(i);
                                return _TrailerCard(
                                  video: video,
                                  onTap: () =>
                                      _openUrl(context, video.youtubeUrl),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Cast.
                if (detail.cast.isNotEmpty)
                  _constrainedSliver(
                    Padding(
                      padding: EdgeInsets.fromLTRB(gutter, 28, gutter, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionHeading(
                            title: 'Top cast',
                            padding: EdgeInsets.zero,
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            height:
                                128 +
                                MediaQuery.textScalerOf(context).scale(42),
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              padding: EdgeInsets.zero,
                              physics: const BouncingScrollPhysics(),
                              itemCount: detail.cast.take(16).length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 12),
                              itemBuilder: (ctx, i) {
                                final actor = detail.cast[i];
                                return _CastCard(
                                  actor: actor,
                                  onTap: () => Navigator.of(ctx).push(
                                    MaterialPageRoute(
                                      builder: (_) => PersonDetailScreen(
                                        personId: actor.id,
                                        initialName: actor.name,
                                        initialProfilePath: actor.profilePath,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Reviews.
                if (detail.reviews.isNotEmpty)
                  _constrainedSliver(
                    Padding(
                      padding: EdgeInsets.fromLTRB(gutter, 28, gutter, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionHeading(
                            title: 'Reviews',
                            padding: EdgeInsets.zero,
                          ),
                          const SizedBox(height: 12),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 820),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: detail.reviews.take(3).map(
                                (review) => _ReviewCard(
                                  review: review,
                                  onTap: () => _showReview(context, review),
                                ),
                              ).toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Recommendations.
                if (detail.recommendations.isNotEmpty)
                  _constrainedSliver(
                    Padding(
                      padding: const EdgeInsets.only(top: 30),
                      child: MovieRail(
                        title: 'Recommended',
                        subtitle: 'From TMDB recommendations',
                        movies: detail.recommendations,
                        cardWidth: 140,
                        titleLines: 2,
                        onMovieTap: (m) => _openMovie(context, m),
                      ),
                    ),
                  ),

                if (detail.similar.isNotEmpty)
                  _constrainedSliver(
                    Padding(
                      padding: const EdgeInsets.only(top: 30),
                      child: MovieRail(
                        title: 'Similar titles',
                        subtitle: 'Films TMDB lists as similar',
                        movies: detail.similar,
                        cardWidth: 140,
                        titleLines: 2,
                        onMovieTap: (m) => _openMovie(context, m),
                      ),
                    ),
                  ),
              ],

              const SliverToBoxAdapter(
                child: SizedBox(height: AppSpacing.bottomClearance),
              ),
            ],
          );
        },
      ),
    );
  }
}

SliverToBoxAdapter _constrainedSliver(Widget child) {
  return SliverToBoxAdapter(
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
        child: SizedBox(width: double.infinity, child: child),
      ),
    ),
  );
}

// Header pieces.

class _Poster extends StatelessWidget {
  final String? path;
  final String? fallbackPath;
  const _Poster({this.path, this.fallbackPath});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 108,
      height: 162,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.sm),
        border: Border.all(color: AppColors.hairline, width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.sm),
        child: TmdbImage(
          imageUrl: EnvConfig.posterUrl(path),
          fallbackUrl: EnvConfig.backdropUrl(fallbackPath),
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  final String label;
  final String value;

  const _Fact({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppType.meta,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppType.h3.copyWith(fontSize: 19, height: 1.15),
          ),
        ],
      ),
    );
  }
}

class _GenreTag extends StatelessWidget {
  final String name;
  const _GenreTag(this.name);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.xs),
        border: Border.all(color: AppColors.hairline, width: 1),
      ),
      child: Text(
        name,
        style: AppType.meta.copyWith(
          color: AppColors.textSecondary,
          fontSize: 12,
        ),
      ),
    );
  }
}

// Sections.

class _WatchProviders extends StatelessWidget {
  final WatchProvidersResult providers;
  const _WatchProviders({required this.providers});

  @override
  Widget build(BuildContext context) {
    final entries = <_ProviderEntry>[];
    final seen = <int>{};
    void addAll(List<WatchProvider> list, String kind) {
      for (final p in list) {
        if (seen.add(p.providerId)) {
          entries.add(_ProviderEntry(provider: p, kind: kind));
        }
      }
    }

    addAll(providers.flatrate, 'Stream');
    addAll(providers.rent, 'Rent');
    addAll(providers.buy, 'Buy');

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: entries.take(10).map((entry) {
        return Container(
          padding: const EdgeInsets.fromLTRB(6, 6, 12, 6),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadii.sm),
            border: Border.all(color: AppColors.hairline, width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TmdbImage(
                imageUrl: EnvConfig.posterUrl(
                  entry.provider.logoPath,
                  size: 'w185',
                ),
                width: 28,
                height: 28,
                borderRadius: BorderRadius.circular(AppRadii.xs),
                fallbackIcon: Icons.live_tv_rounded,
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    entry.provider.providerName,
                    style: AppType.label.copyWith(fontSize: 12.5),
                  ),
                  Text(
                    entry.kind,
                    style: AppType.meta.copyWith(fontSize: 11.5),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _ProviderEntry {
  final WatchProvider provider;
  final String kind;
  _ProviderEntry({required this.provider, required this.kind});
}

class _TrailerCard extends StatelessWidget {
  final MovieVideo video;
  final VoidCallback onTap;

  const _TrailerCard({required this.video, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      focusRadius: BorderRadius.circular(AppRadii.sm),
      semanticLabel: 'Play ${video.name}',
      child: SizedBox(
        width: 244,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.sm),
              child: Stack(
                children: [
                  TmdbImage(
                    imageUrl: video.thumbnailUrl,
                    width: 244,
                    height: 137,
                    fallbackIcon: Icons.movie_outlined,
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.0),
                            Colors.black.withValues(alpha: 0.45),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: Center(
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.background.withValues(alpha: 0.82),
                          borderRadius: BorderRadius.circular(AppRadii.sm),
                          border: Border.all(
                            color: AppColors.ink.withValues(alpha: 0.28),
                            width: 1,
                          ),
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: AppColors.ink,
                          size: 26,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              video.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppType.label.copyWith(fontSize: 13),
            ),
            const SizedBox(height: 2),
            Text(
              video.type.isEmpty ? 'Video' : video.type,
              style: AppType.meta.copyWith(fontSize: 11.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _CastCard extends StatelessWidget {
  final CastMember actor;
  final VoidCallback onTap;

  const _CastCard({required this.actor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      focusRadius: BorderRadius.circular(AppRadii.sm),
      semanticLabel: '${actor.name}, ${actor.character}',
      child: SizedBox(
        width: 92,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.sm),
              child: TmdbImage(
                imageUrl: EnvConfig.profileUrl(actor.profilePath),
                width: 92,
                height: 108,
                fallbackIcon: Icons.person_rounded,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              actor.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppType.label.copyWith(fontSize: 12.5, height: 1.25),
            ),
            const SizedBox(height: 2),
            Text(
              actor.character,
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

class _ReviewCard extends StatelessWidget {
  final MovieReview review;
  final VoidCallback onTap;

  const _ReviewCard({required this.review, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final initial = review.author.trim().isEmpty
        ? '?'
        : review.author.trim().substring(0, 1).toUpperCase();

    return Pressable(
      onTap: onTap,
      pressedScale: 0.99,
      focusRadius: BorderRadius.circular(AppRadii.sm),
      semanticLabel: 'Read review by ${review.author}',
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadii.sm),
          border: Border.all(color: AppColors.hairline, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceRaised,
                    borderRadius: BorderRadius.circular(AppRadii.xs),
                    border: Border.all(
                      color: AppColors.hairlineSoft,
                      width: 1,
                    ),
                  ),
                  child: Text(
                    initial,
                    style: AppType.label.copyWith(
                      color: AppColors.ink,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    review.author,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.label.copyWith(fontSize: 13.5),
                  ),
                ),
                if (review.rating != null)
                  RatingMark(rating: review.rating!, overlay: false),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              review.content,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: AppType.bodySmall.copyWith(
                color: AppColors.textMuted,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Read full review',
              style: AppType.label.copyWith(
                color: AppColors.accent,
                fontSize: 12.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewSheet extends StatelessWidget {
  final MovieReview review;
  const _ReviewSheet({required this.review});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.82,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 4, 22, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(review.author, style: AppType.h3)),
                  if (review.rating != null)
                    RatingMark(rating: review.rating!, overlay: false),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                review.content,
                style: AppType.body.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 14.5,
                  height: 1.7,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Shimmers.

class _ActionsShimmer extends StatelessWidget {
  const _ActionsShimmer();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        ShimmerBox(width: 156, height: 44, radius: 8),
        SizedBox(width: 10),
        ShimmerBox(width: 44, height: 44, radius: 8),
      ],
    );
  }
}

class _StatsShimmer extends StatelessWidget {
  const _StatsShimmer();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: ShimmerBox(width: double.infinity, height: 58, radius: 6),
        ),
        SizedBox(width: 10),
        Expanded(
          child: ShimmerBox(width: double.infinity, height: 58, radius: 6),
        ),
        SizedBox(width: 10),
        Expanded(
          child: ShimmerBox(width: double.infinity, height: 58, radius: 6),
        ),
      ],
    );
  }
}

class _BodyShimmer extends StatelessWidget {
  const _BodyShimmer();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(20, 28, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBox(width: 110, height: 18, radius: 6),
          SizedBox(height: 14),
          ShimmerBox(width: double.infinity, height: 13, radius: 6),
          SizedBox(height: 8),
          ShimmerBox(width: double.infinity, height: 13, radius: 6),
          SizedBox(height: 8),
          ShimmerBox(width: 220, height: 13, radius: 6),
          SizedBox(height: 28),
          ShimmerBox(width: 140, height: 18, radius: 6),
          SizedBox(height: 14),
          ShimmerBox(width: double.infinity, height: 100, radius: 8),
        ],
      ),
    );
  }
}

String _compactNumber(int value) {
  if (value >= 1000000) {
    return '${(value / 1000000).toStringAsFixed(1)}M';
  }
  if (value >= 1000) {
    return '${(value / 1000).toStringAsFixed(1)}K';
  }
  return '$value';
}
