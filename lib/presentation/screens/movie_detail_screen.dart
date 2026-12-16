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
import '../widgets/glass_icon_button.dart';
import '../widgets/gradient_button.dart';
import '../widgets/movie_horizontal_list.dart';
import '../widgets/pressable.dart';
import '../widgets/rating_badge.dart';
import '../widgets/section_header.dart';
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
          final backdropSize = size.width > 1200 ? 'original' : 'w1280';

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
              // ── Cinematic header ──────────────────────────────────────
              SliverAppBar(
                expandedHeight: headerH,
                pinned: true,
                stretch: true,
                backgroundColor: AppColors.background,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                scrolledUnderElevation: 0,
                leadingWidth: 64,
                leading: Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Center(
                    child: GlassIconButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: 'Back',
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
                            child: GlassIconButton(
                              icon: saved
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              tooltip: saved
                                  ? 'Remove from watchlist'
                                  : 'Save to watchlist',
                              active: saved,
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
                      Positioned(
                        left: -80,
                        right: -80,
                        bottom: -60,
                        child: IgnorePointer(
                          child: Container(
                            height: 220,
                            decoration: BoxDecoration(
                              gradient: RadialGradient(
                                colors: [
                                  AppColors.accent.withValues(alpha: 0.14),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Poster + title ────────────────────────────────────────
              _constrainedSliver(
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _Poster(path: poster, fallbackPath: backdrop),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                const _TypePill(label: 'MOVIE'),
                                if (detail != null) ...[
                                  Text(
                                    detail.releaseYear,
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const _Dot(),
                                  Text(
                                    detail.formattedRuntime,
                                    style: const TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              title,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.7,
                                height: 1.08,
                              ),
                            ),
                            if (detail?.tagline.isNotEmpty == true) ...[
                              const SizedBox(height: 7),
                              Text(
                                detail!.tagline,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.accentBright,
                                  fontSize: 13,
                                  fontStyle: FontStyle.italic,
                                  height: 1.4,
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

              // ── Actions ───────────────────────────────────────────────
              _constrainedSliver(
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: detail == null
                      ? const _ActionsShimmer()
                      : Row(
                          children: [
                            if (trailer != null)
                              GradientButton(
                                label: 'Watch Trailer',
                                icon: Icons.play_arrow_rounded,
                                onPressed: () =>
                                    _openUrl(context, trailer!.youtubeUrl),
                              )
                            else
                              BlocBuilder<WatchlistCubit, List<Movie>>(
                                builder: (ctx, list) {
                                  final saved = list.any(
                                    (m) => m.id == detail.id,
                                  );
                                  return GradientButton(
                                    label: saved
                                        ? 'Saved to Watchlist'
                                        : 'Save to Watchlist',
                                    icon: saved
                                        ? Icons.bookmark_rounded
                                        : Icons.bookmark_add_outlined,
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
                                  return GlassIconButton(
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

              // ── Stats ─────────────────────────────────────────────────
              _constrainedSliver(
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                  child: detail == null
                      ? const _StatsShimmer()
                      : Row(
                          children: [
                            _StatCard(
                              label: 'Rating',
                              value: detail.voteAverage.toStringAsFixed(1),
                              icon: Icons.star_rounded,
                              iconColor: AppColors.gold,
                            ),
                            const SizedBox(width: 10),
                            _StatCard(
                              label: 'Votes',
                              value: _compactNumber(detail.voteCount),
                              icon: Icons.people_alt_rounded,
                              iconColor: AppColors.accentBright,
                            ),
                            const SizedBox(width: 10),
                            _StatCard(
                              label: 'Runtime',
                              value: detail.formattedRuntime,
                              icon: Icons.schedule_rounded,
                              iconColor: AppColors.textSecondary,
                            ),
                          ],
                        ),
                ),
              ),

              // ── Genres ────────────────────────────────────────────────
              if (detail != null && detail.genres.isNotEmpty)
                _constrainedSliver(
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                    child: Wrap(
                      spacing: 7,
                      runSpacing: 7,
                      children: detail.genres
                          .map((g) => _GenrePill(g.name))
                          .toList(),
                    ),
                  ),
                ),

              // ── Body states ───────────────────────────────────────────
              if (state.status == MovieDetailStatus.loading)
                _constrainedSliver(const _BodyShimmer())
              else if (state.status == MovieDetailStatus.error)
                _constrainedSliver(
                  SizedBox(
                    height: 320,
                    child: EmptyState(
                      icon: Icons.cloud_off_rounded,
                      title: 'Could not load this film',
                      message: state.errorMessage ?? 'The details are unavailable right now. Please try again.',
                      actionLabel: 'Retry',
                      onAction: () => context
                          .read<MovieDetailCubit>()
                          .loadMovieDetail(movieId),
                    ),
                  ),
                )
              else if (detail != null) ...[
                // Synopsis
                _constrainedSliver(
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 30, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionHeader(
                          title: 'Synopsis',
                          padding: EdgeInsets.zero,
                        ),
                        const SizedBox(height: 12),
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
                                const TextSpan(
                                  text: 'Directed by  ',
                                  style: TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 13,
                                  ),
                                ),
                                TextSpan(
                                  text: detail.director!.name,
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 13,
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
                ),

                // Where to watch
                if (state.watchProviders != null &&
                    !state.watchProviders!.isEmpty)
                  _constrainedSliver(
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 30, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionHeader(
                            title: 'Where to Watch',
                            padding: EdgeInsets.zero,
                          ),
                          const SizedBox(height: 12),
                          _WatchProviders(providers: state.watchProviders!),
                        ],
                      ),
                    ),
                  ),

                // Trailers
                if (detail.videos.any((v) => v.isYoutube))
                  _constrainedSliver(
                    Padding(
                      padding: const EdgeInsets.only(top: 30),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionHeader(title: 'Trailers & Clips'),
                          const SizedBox(height: 14),
                          SizedBox(
                            height:
                                150 +
                                MediaQuery.textScalerOf(context).scale(42),
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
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

                // Cast
                if (detail.cast.isNotEmpty)
                  _constrainedSliver(
                    Padding(
                      padding: const EdgeInsets.only(top: 30),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionHeader(title: 'Top Cast'),
                          const SizedBox(height: 14),
                          SizedBox(
                            height:
                                128 +
                                MediaQuery.textScalerOf(context).scale(42),
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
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

                // Reviews
                if (detail.reviews.isNotEmpty)
                  _constrainedSliver(
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 30, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionHeader(
                            title: 'Reviews',
                            padding: EdgeInsets.zero,
                          ),
                          const SizedBox(height: 12),
                          ...detail.reviews
                              .take(3)
                              .map(
                                (review) => _ReviewCard(
                                  review: review,
                                  onTap: () => _showReview(context, review),
                                ),
                              ),
                        ],
                      ),
                    ),
                  ),

                // Recommendations
                if (detail.recommendations.isNotEmpty)
                  _constrainedSliver(
                    Padding(
                      padding: const EdgeInsets.only(top: 30),
                      child: MovieHorizontalList(
                        title: 'Recommended',
                        subtitle: 'Because you liked this one',
                        movies: detail.recommendations,
                        onMovieTap: (m) => _openMovie(context, m),
                      ),
                    ),
                  ),

                if (detail.similar.isNotEmpty)
                  _constrainedSliver(
                    Padding(
                      padding: const EdgeInsets.only(top: 30),
                      child: MovieHorizontalList(
                        title: 'Similar Titles',
                        movies: detail.similar,
                        onMovieTap: (m) => _openMovie(context, m),
                      ),
                    ),
                  ),
              ],

              const SliverToBoxAdapter(child: SizedBox(height: 48)),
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
        child: child,
      ),
    ),
  );
}

// ─── Header pieces ──────────────────────────────────────────────────────────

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
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.10),
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.55),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: TmdbImage(
          imageUrl: EnvConfig.posterUrl(path),
          fallbackUrl: EnvConfig.backdropUrl(fallbackPath),
        ),
      ),
    );
  }
}

class _TypePill extends StatelessWidget {
  final String label;
  const _TypePill({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.45),
          width: 0.7,
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.accentBright,
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.0,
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
      margin: const EdgeInsets.symmetric(horizontal: 7),
      decoration: const BoxDecoration(
        color: AppColors.textDisabled,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceRaised,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.hairline, width: 0.7),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 14, color: iconColor),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GenrePill extends StatelessWidget {
  final String name;
  const _GenrePill(this.name);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceHighest,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: AppColors.hairline, width: 0.7),
      ),
      child: Text(
        name,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

// ─── Sections ───────────────────────────────────────────────────────────────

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
      spacing: 9,
      runSpacing: 9,
      children: entries.take(10).map((entry) {
        return Container(
          padding: const EdgeInsets.fromLTRB(6, 6, 12, 6),
          decoration: BoxDecoration(
            color: AppColors.surfaceRaised,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.hairline, width: 0.7),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TmdbImage(
                imageUrl: EnvConfig.posterUrl(
                  entry.provider.logoPath,
                  size: 'w185',
                ),
                width: 30,
                height: 30,
                borderRadius: BorderRadius.circular(8),
                fallbackIcon: Icons.live_tv_rounded,
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    entry.provider.providerName,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    entry.kind,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                    ),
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
      child: SizedBox(
        width: 244,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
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
                            Colors.black.withValues(alpha: 0.05),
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
                          shape: BoxShape.circle,
                          color: Colors.black.withValues(alpha: 0.55),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.35),
                            width: 0.8,
                          ),
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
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
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              video.type.isEmpty ? 'Video' : video.type,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 11.5,
              ),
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
      child: SizedBox(
        width: 92,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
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
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              actor.character,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5),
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
      pressedScale: 0.985,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceRaised,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.hairline, width: 0.7),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.accentGradient,
                  ),
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    review.author,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
                if (review.rating != null) RatingBadge(rating: review.rating!),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              review.content,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 13,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Read full review',
              style: TextStyle(
                color: AppColors.accentBright,
                fontSize: 12,
                fontWeight: FontWeight.w600,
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
                  Expanded(
                    child: Text(
                      review.author,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  if (review.rating != null)
                    RatingBadge(rating: review.rating!, large: true),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                review.content,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 14,
                  height: 1.75,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Shimmers ───────────────────────────────────────────────────────────────

class _ActionsShimmer extends StatelessWidget {
  const _ActionsShimmer();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        ShimmerBox(width: 156, height: 48, radius: 99),
        SizedBox(width: 10),
        ShimmerBox(width: 48, height: 48, radius: 99),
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
          child: ShimmerBox(width: double.infinity, height: 66, radius: 16),
        ),
        SizedBox(width: 10),
        Expanded(
          child: ShimmerBox(width: double.infinity, height: 66, radius: 16),
        ),
        SizedBox(width: 10),
        Expanded(
          child: ShimmerBox(width: double.infinity, height: 66, radius: 16),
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
      padding: EdgeInsets.fromLTRB(20, 30, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBox(width: 110, height: 16, radius: 5),
          SizedBox(height: 14),
          ShimmerBox(width: double.infinity, height: 14, radius: 6),
          SizedBox(height: 8),
          ShimmerBox(width: double.infinity, height: 14, radius: 6),
          SizedBox(height: 8),
          ShimmerBox(width: 220, height: 14, radius: 6),
          SizedBox(height: 30),
          ShimmerBox(width: 140, height: 16, radius: 5),
          SizedBox(height: 14),
          ShimmerBox(width: double.infinity, height: 110, radius: 16),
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
