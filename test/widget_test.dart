import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lk67/data/models/movie_model.dart';
import 'package:lk67/data/repositories/tmdb_repository.dart';
import 'package:lk67/main.dart';

class _FakeTmdbRepository extends TmdbRepository {
  static const _sampleMovie = Movie(
    id: 1,
    title: 'LK67 Premiere',
    originalTitle: 'LK67 Premiere',
    overview: 'A cinematic test movie.',
    releaseDate: '2026-05-01',
    voteAverage: 8.7,
    voteCount: 1200,
    popularity: 99.0,
    genreIds: [28],
    adult: false,
    originalLanguage: 'en',
  );

  static const _page = PaginatedMovies(
    page: 1,
    totalPages: 1,
    totalResults: 1,
    results: [_sampleMovie],
  );

  @override
  Future<PaginatedMovies> getTrendingMovies({
    String timeWindow = 'day',
    int page = 1,
  }) async => _page;

  @override
  Future<PaginatedMovies> getNowPlayingMovies({int page = 1}) async => _page;

  @override
  Future<PaginatedMovies> getPopularMovies({int page = 1}) async => _page;

  @override
  Future<PaginatedMovies> getTopRatedMovies({int page = 1}) async => _page;

  @override
  Future<PaginatedMovies> getUpcomingMovies({int page = 1}) async => _page;

  @override
  Future<List<Genre>> getMovieGenres() async => const [
    Genre(id: 28, name: 'Action'),
  ];

  @override
  Future<PaginatedMovies> discoverMovies({
    int page = 1,
    int? genreId,
    String sortBy = 'popularity.desc',
    int? year,
  }) async => _page;
}

void main() {
  testWidgets('LK67 renders home screen and bottom navigation tabs', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(Lk67App(repository: _FakeTmdbRepository()));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('LK67'), findsOneWidget);
    expect(find.text('Trending now'), findsOneWidget);
    expect(find.byTooltip('Discover'), findsOneWidget);
    expect(find.byTooltip('Search'), findsOneWidget);
    expect(find.byTooltip('Watchlist'), findsOneWidget);

    await tester.tap(find.byTooltip('Watchlist'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Your Watchlist is Empty'), findsOneWidget);
  });

  testWidgets('Watchlist toggle shows feedback SnackBar and handles large text scale', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.4)),
        child: Lk67App(repository: _FakeTmdbRepository()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));

    // Toggle watchlist from the Home hero shows a confirmation SnackBar.
    await tester.tap(find.byTooltip('Save to watchlist').first);
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      find.text('Saved “LK67 Premiere” to your watchlist'),
      findsOneWidget,
    );
    expect(find.text('1'), findsOneWidget);

    // Switch to Discover tab and verify grid renders without overflow under 1.4x scale.
    await tester.tap(find.byTooltip('Discover'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('1 titles'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
