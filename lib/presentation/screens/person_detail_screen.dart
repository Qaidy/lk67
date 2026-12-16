import 'dart:ui' show ImageFilter;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/env_config.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/movie_model.dart';
import '../../data/repositories/tmdb_repository.dart';
import '../blocs/person_detail/person_detail_cubit.dart';
import '../blocs/person_detail/person_detail_state.dart';
import '../widgets/empty_state.dart';
import '../widgets/expandable_text.dart';
import '../widgets/glass_icon_button.dart';
import '../widgets/movie_grid.dart';
import '../widgets/section_header.dart';
import '../widgets/shimmer_loading.dart';
import '../widgets/tmdb_image.dart';
import 'movie_detail_screen.dart';

class PersonDetailScreen extends StatelessWidget {
  final int personId;
  final String? initialName;
  final String? initialProfilePath;

  const PersonDetailScreen({
    super.key,
    required this.personId,
    this.initialName,
    this.initialProfilePath,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          PersonDetailCubit(context.read<TmdbRepository>())
            ..loadPerson(personId),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: BlocBuilder<PersonDetailCubit, PersonDetailState>(
          builder: (context, state) {
            if (state.status == PersonDetailStatus.loading) {
              return Stack(
                children: [
                  const PersonDetailShimmer(),
                  Positioned(
                    top: 8,
                    left: 12,
                    child: SafeArea(
                      child: GlassIconButton(
                        icon: Icons.arrow_back_rounded,
                        tooltip: 'Back',
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                  ),
                ],
              );
            }
            if (state.status == PersonDetailStatus.error) {
              return SafeArea(
                child: Stack(
                  children: [
                    Positioned(
                      top: 8,
                      left: 12,
                      child: GlassIconButton(
                        icon: Icons.arrow_back_rounded,
                        tooltip: 'Back',
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                    EmptyState(
                      icon: Icons.cloud_off_rounded,
                      title: 'Could not load profile',
                      message: state.errorMessage ?? 'This profile is unavailable right now. Please try again.',
                      actionLabel: 'Retry',
                      onAction: () => context
                          .read<PersonDetailCubit>()
                          .loadPerson(personId),
                    ),
                  ],
                ),
              );
            }

            final person = state.person;
            if (person == null) return const SizedBox.shrink();

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // ── Blurred portrait header ───────────────────────────
                SliverAppBar(
                  expandedHeight: 280,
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
                  flexibleSpace: FlexibleSpaceBar(
                    stretchModes: const [StretchMode.zoomBackground],
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (person.profilePath != null &&
                            person.profilePath!.isNotEmpty)
                          Opacity(
                            opacity: 0.6,
                            child: ImageFiltered(
                              imageFilter: ImageFilter.blur(
                                sigmaX: 30,
                                sigmaY: 30,
                              ),
                              child: TmdbImage(
                                imageUrl: EnvConfig.profileUrl(
                                  person.profilePath,
                                ),
                                fit: BoxFit.cover,
                              ),
                            ),
                          )
                        else
                          const ColoredBox(color: AppColors.surfaceRaised),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                AppColors.background.withValues(alpha: 0.58),
                                AppColors.background.withValues(alpha: 0.34),
                                AppColors.background.withValues(alpha: 0.94),
                                AppColors.background,
                              ],
                              stops: const [0, 0.38, 0.84, 1],
                            ),
                          ),
                        ),
                        Positioned(
                          left: -60,
                          right: -60,
                          bottom: -40,
                          child: IgnorePointer(
                            child: Container(
                              height: 180,
                              decoration: BoxDecoration(
                                gradient: RadialGradient(
                                  colors: [
                                    AppColors.accent.withValues(alpha: 0.18),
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

                // ── Identity block (overlaps header cleanly) ─────────
                SliverToBoxAdapter(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppSizes.maxContentWidth,
                      ),
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.topCenter,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 78),
                            child: Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                  ),
                                  child: Text(
                                    person.name,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 27,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.8,
                                      height: 1.1,
                                    ),
                                  ),
                                ),
                                if (person.knownForDepartment.isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.accent.withValues(
                                        alpha: 0.14,
                                      ),
                                      borderRadius: BorderRadius.circular(
                                        AppRadii.pill,
                                      ),
                                      border: Border.all(
                                        color: AppColors.accent.withValues(
                                          alpha: 0.35,
                                        ),
                                        width: 0.7,
                                      ),
                                    ),
                                    child: Text(
                                      person.knownForDepartment,
                                      style: const TextStyle(
                                        color: AppColors.accentBright,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                                if (person.birthday?.isNotEmpty == true ||
                                    person.placeOfBirth?.isNotEmpty ==
                                        true) ...[
                                  const SizedBox(height: 12),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 28,
                                    ),
                                    child: Text(
                                      [
                                        if (person.birthday?.isNotEmpty == true)
                                          'Born ${person.birthday}',
                                        if (person.placeOfBirth?.isNotEmpty ==
                                            true)
                                          person.placeOfBirth!,
                                      ].join('  ·  '),
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: AppColors.textMuted,
                                        fontSize: 12.5,
                                        height: 1.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Positioned(
                            top: -62,
                            child: Container(
                              width: 124,
                              height: 124,
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: AppColors.accentGradient,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.accent.withValues(
                                      alpha: 0.30,
                                    ),
                                    blurRadius: 26,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: TmdbImage(
                                imageUrl: EnvConfig.profileUrl(
                                  person.profilePath,
                                ),
                                borderRadius: BorderRadius.circular(
                                  AppRadii.pill,
                                ),
                                fallbackIcon: Icons.person_rounded,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // ── Biography ─────────────────────────────────────────
                if (person.biography.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppSizes.maxContentWidth,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SectionHeader(
                                title: 'Biography',
                                padding: EdgeInsets.zero,
                              ),
                              const SizedBox(height: 12),
                              ExpandableText(
                                text: person.biography,
                                maxLines: 7,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                // ── Known for ─────────────────────────────────────────
                if (person.movieCredits.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppSizes.maxContentWidth,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 30, 20, 2),
                          child: SectionHeader(
                            title: 'Known For',
                            padding: EdgeInsets.zero,
                            trailing: Text(
                              '${person.movieCredits.length} titles',
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppSizes.maxContentWidth,
                        ),
                        child: MovieGrid(
                          movies: person.movieCredits.take(18).toList(),
                          onTap: (Movie m) => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => MovieDetailScreen(
                                movieId: m.id,
                                initialTitle: m.title,
                                initialPosterPath: m.posterPath,
                                initialBackdropPath: m.backdropPath,
                              ),
                            ),
                          ),
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                        ),
                      ),
                    ),
                  ),
                ],

                const SliverToBoxAdapter(child: SizedBox(height: 40)),
              ],
            );
          },
        ),
      ),
    );
  }
}
