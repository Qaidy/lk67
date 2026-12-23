import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lk67/data/models/movie_model.dart';
import 'package:lk67/data/repositories/tmdb_repository.dart';
import 'package:lk67/main.dart';

const _sampleMovie = Movie(
  id: 1,
  title: 'Dune: Part Two',
  originalTitle: 'Dune: Part Two',
  overview: 'Paul Atreides unites with the Fremen to seek revenge.',
  releaseDate: '2024-02-27',
  voteAverage: 8.5,
  voteCount: 12000,
  popularity: 99.0,
  genreIds: [28],
  adult: false,
  originalLanguage: 'en',
);

const _page = PaginatedMovies(
  page: 1,
  totalPages: 1,
  totalResults: 1,
  results: [_sampleMovie],
);

const _detail = MovieDetail(
  id: 1,
  title: 'Dune: Part Two',
  tagline: 'Long live the fighters.',
  overview: 'Paul Atreides unites with the Fremen to seek revenge.',
  releaseDate: '2024-02-27',
  runtime: 166,
  voteAverage: 8.5,
  voteCount: 12000,
  budget: 0,
  revenue: 0,
  status: 'Released',
  genres: [Genre(id: 28, name: 'Action'), Genre(id: 878, name: 'Sci-Fi')],
  cast: [
    CastMember(
      id: 2,
      name: 'Timothée Chalamet',
      character: 'Paul Atreides',
      order: 0,
    ),
  ],
  crew: [
    CrewMember(id: 3, name: 'Denis Villeneuve', job: 'Director', department: 'Directing'),
  ],
  videos: [
    MovieVideo(
      id: 'v1',
      key: 'Way9Dexny3w',
      name: 'Official Trailer',
      site: 'YouTube',
      type: 'Trailer',
      official: true,
    ),
  ],
  recommendations: [_sampleMovie],
  similar: [_sampleMovie],
  reviews: [
    MovieReview(
      id: 'r1',
      author: 'Film Critic',
      content: 'A large, patient science fiction film with real weight.',
      createdAt: '2024-03-01',
      rating: 8.0,
    ),
  ],
);

const _person = PersonDetail(
  id: 2,
  name: 'Timothée Chalamet',
  biography: 'An actor known for leading roles in science fiction and drama.',
  birthday: '1995-12-27',
  placeOfBirth: 'New York City, USA',
  knownForDepartment: 'Acting',
  movieCredits: [_sampleMovie],
);

class _FakeTmdbRepository extends TmdbRepository {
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
    Genre(id: 878, name: 'Sci-Fi'),
  ];

  @override
  Future<PaginatedMovies> discoverMovies({
    int page = 1,
    int? genreId,
    String sortBy = 'popularity.desc',
    int? year,
  }) async => _page;

  @override
  Future<PaginatedMovies> searchMovies({
    required String query,
    int page = 1,
  }) async => _page;

  @override
  Future<List<PersonSearchItem>> searchPeople({
    required String query,
    int page = 1,
  }) async => const [
    PersonSearchItem(
      id: 2,
      name: 'Timothée Chalamet',
      knownForDepartment: 'Acting',
      popularity: 10,
    ),
  ];

  @override
  Future<MovieDetail> getMovieDetail(int movieId) async => _detail;

  @override
  Future<WatchProvidersResult> getWatchProviders(
    int movieId, {
    String region = 'ID',
  }) async => const WatchProvidersResult();

  @override
  Future<PersonDetail> getPersonDetail(int personId) async => _person;
}

Future<void> _pump(WidgetTester tester, {double width = 1440}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(Lk67App(repository: _FakeTmdbRepository()));
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  testWidgets('Home to Discover filter flow at desktop width', (tester) async {
    await _pump(tester);
    expect(find.text('Trending now'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Action').first);
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('1 titles'), findsOneWidget);

    await tester.tap(find.byTooltip('Filters'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Refine'), findsOneWidget);

    await tester.tap(find.text('2024').last);
    await tester.pump(const Duration(milliseconds: 150));
    await tester.tap(find.text('Done'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.bySemanticsLabel('Clear year 2024 filter'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Search, person, movie detail and watchlist flow', (
    tester,
  ) async {
    await _pump(tester);

    // Save the featured film from Home.
    await tester.tap(find.byTooltip('Save to watchlist').first);
    await tester.pump(const Duration(milliseconds: 150));
    expect(
      find.text('Saved “Dune: Part Two” to your watchlist'),
      findsOneWidget,
    );

    // Search.
    await tester.tap(find.byTooltip('Search'));
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('Suggested searches'), findsOneWidget);

    await tester.enterText(find.byType(EditableText), 'Dune');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('Films'), findsOneWidget);
    expect(find.text('Timothée Chalamet'), findsOneWidget);

    // Person detail from search results.
    await tester.tap(find.text('Timothée Chalamet'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Biography'), findsOneWidget);
    expect(find.text('Known for'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Back'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    // Movie detail from search results.
    await tester.tap(find.text('Dune: Part Two').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Watch trailer'), findsOneWidget);
    expect(find.text('Synopsis'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Scroll to cast and reviews, then open a cast member.
    await tester.drag(
      find.byType(CustomScrollView),
      const Offset(0, -780),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Top cast'), findsOneWidget);

    await tester.tap(find.text('Timothée Chalamet').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Biography'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    await tester.drag(
      find.byType(CustomScrollView),
      const Offset(0, -520),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Reviews'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Back'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    // Watchlist shows the saved film and supports remove + undo.
    await tester.tap(find.byTooltip('Watchlist'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Saved films'), findsOneWidget);
    expect(find.text('Dune: Part Two'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove from watchlist'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.text('Removed “Dune: Part Two” from your watchlist'),
      findsOneWidget,
    );
    expect(find.text('Your Watchlist is Empty'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Dune: Part Two'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Mobile width screens render without overflow', (tester) async {
    await _pump(tester, width: 390);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Discover'));
    await tester.pump(const Duration(milliseconds: 150));
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Search'));
    await tester.pump(const Duration(milliseconds: 150));
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Watchlist'));
    await tester.pump(const Duration(milliseconds: 150));
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Home'));
    await tester.pump(const Duration(milliseconds: 150));
    await tester.tap(find.text('Dune: Part Two').first);
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
  });
}
