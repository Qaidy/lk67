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
import '../widgets/icon_action.dart';
import '../widgets/movie_grid.dart';
import '../widgets/section_heading.dart';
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
                      child: IconAction(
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
                      child: IconAction(
                        icon: Icons.arrow_back_rounded,
                        tooltip: 'Back',
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                    EmptyState(
                      icon: Icons.cloud_off_rounded,
                      title: 'Could not load profile',
                      message:
                          state.errorMessage ??
                          'This profile is unavailable right now. Try again.',
                      actionLabel: 'Try again',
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

            final wide = MediaQuery.sizeOf(context).width >= 1200;
            final gutter = wide ? AppSpacing.gutterWide : AppSpacing.gutter;
            final born = [
              if (person.birthday?.isNotEmpty == true) 'Born ${person.birthday}',
              if (person.placeOfBirth?.isNotEmpty == true)
                person.placeOfBirth!,
            ].join('  ·  ');

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverAppBar(
                  pinned: true,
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
                        onPressed: () => Navigator.of(context).pop(),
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
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(gutter, 8, gutter, 0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 116,
                              height: 148,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                  AppRadii.sm,
                                ),
                                border: Border.all(
                                  color: AppColors.hairline,
                                  width: 1,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(AppRadii.sm),
                                child: TmdbImage(
                                  imageUrl: EnvConfig.profileUrl(
                                    person.profilePath,
                                  ),
                                  fallbackIcon: Icons.person_rounded,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (person.knownForDepartment.isNotEmpty) ...[
                                    Text(
                                      person.knownForDepartment,
                                      style: AppType.eyebrow,
                                    ),
                                    const SizedBox(height: 6),
                                  ],
                                  Text(
                                    person.name,
                                    style: AppType.h1.copyWith(fontSize: 28),
                                  ),
                                  if (born.isNotEmpty) ...[
                                    const SizedBox(height: 10),
                                    Text(born, style: AppType.meta),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (person.biography.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppSizes.maxContentWidth,
                        ),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(gutter, 28, gutter, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SectionHeading(
                                title: 'Biography',
                                padding: EdgeInsets.zero,
                              ),
                              const SizedBox(height: 12),
                              ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 820),
                                child: ExpandableText(
                                  text: person.biography,
                                  maxLines: 7,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                if (person.movieCredits.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppSizes.maxContentWidth,
                        ),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(gutter, 30, gutter, 0),
                          child: SectionHeading(
                            title: 'Known for',
                            subtitle:
                                '${person.movieCredits.length} ${person.movieCredits.length == 1 ? 'title' : 'titles'}',
                            padding: EdgeInsets.zero,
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
                          padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 24),
                        ),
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
      ),
    );
  }
}
