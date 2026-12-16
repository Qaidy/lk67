// Temporary visual QA harness. Not part of the shipped app.
import 'package:flutter/widgets.dart';
import 'package:lk67/data/models/movie_model.dart';
import 'package:lk67/data/repositories/tmdb_repository.dart';
import 'package:lk67/main.dart';

const _seeds = [
  (
    'Dune: Part Two',
    8.5,
    '2024-02-27',
    '/1pdfLvkbY9ohJlCjQH2CZjjYVvJ.jpg',
    '/xOMo8BRK7PfcJv9JCnx7s5hj0PX.jpg',
  ),
  (
    'Oppenheimer',
    8.2,
    '2023-07-19',
    '/8Gxv8gSFCU0XGDykEGv7zR1n2ua.jpg',
    '/fm6KqXpk3M2HVveHwCrBSSBaO0V.jpg',
  ),
  (
    'Interstellar',
    8.4,
    '2014-11-05',
    '/gEU2QniE6E77NI6lCU6MxlNBvIx.jpg',
    '/xJHokMbljvjADYdit5fK5VQsXEG.jpg',
  ),
  (
    'The Batman',
    7.7,
    '2022-03-01',
    '/74xTEgt7R36Fpooo50r9T25onhq.jpg',
    '/b0PlSFdDwbyK0cf5RxwDpaOJQvQ.jpg',
  ),
  (
    'Blade Runner 2049',
    8.0,
    '2017-10-04',
    '/gajva2L0rPYkEWjzgFlBXCAVBE5.jpg',
    '/ilRyazdMJwN05exqhwK4tMKBYZs.jpg',
  ),
  (
    'Spirited Away',
    8.5,
    '2001-07-20',
    '/39wmItIWsg5sZMyRUHLkWBcuVCM.jpg',
    '/Ab8mkHmkYADjU7wQiOkia9BzGvS.jpg',
  ),
  (
    'Everything Everywhere All at Once',
    7.8,
    '2022-03-24',
    '/u68AjlvlutfEIcpmbYpKcdi09ut.jpg',
    '/ss0Os3uWJfQAENILHZUdX8Tt1OC.jpg',
  ),
  (
    'Parasite',
    8.5,
    '2019-05-30',
    '/7IiTTgloJzvGI1TAYymCfbfl3vT.jpg',
    '/TU9NIjwzjoKPwQHoHshkFcQUCG.jpg',
  ),
];

Movie _movie(int i) {
  final seed = _seeds[i % _seeds.length];
  return Movie(
    id: i + 1,
    title: seed.$1,
    originalTitle: seed.$1,
    overview:
        'A breathtaking journey through impossible worlds, where every choice '
        'echoes across time and every hero must decide what they are willing '
        'to leave behind. A story about love, loss and the things we hold on to.',
    posterPath: seed.$4,
    backdropPath: seed.$5,
    releaseDate: seed.$3,
    voteAverage: seed.$2,
    voteCount: 12000 + i * 733,
    popularity: 100 - i.toDouble(),
    genreIds: const [28, 12],
    adult: false,
    originalLanguage: 'en',
  );
}

class _FakeRepository extends TmdbRepository {
  _FakeRepository();

  @override
  Future<PaginatedMovies> getTrendingMovies({
    String timeWindow = 'day',
    int page = 1,
  }) async => PaginatedMovies(
    page: 1,
    totalPages: 5,
    totalResults: 80,
    results: [for (var i = 0; i < 8; i++) _movie(i)],
  );

  @override
  Future<PaginatedMovies> getNowPlayingMovies({int page = 1}) async =>
      PaginatedMovies(
        page: 1,
        totalPages: 5,
        totalResults: 80,
        results: [for (var i = 2; i < 10; i++) _movie(i)],
      );

  @override
  Future<PaginatedMovies> getPopularMovies({int page = 1}) async =>
      PaginatedMovies(
        page: 1,
        totalPages: 5,
        totalResults: 80,
        results: [for (var i = 1; i < 9; i++) _movie(i)],
      );

  @override
  Future<PaginatedMovies> getTopRatedMovies({int page = 1}) async =>
      PaginatedMovies(
        page: 1,
        totalPages: 5,
        totalResults: 80,
        results: [for (var i = 3; i < 11; i++) _movie(i)],
      );

  @override
  Future<PaginatedMovies> getUpcomingMovies({int page = 1}) async =>
      PaginatedMovies(
        page: 1,
        totalPages: 5,
        totalResults: 80,
        results: [for (var i = 4; i < 12; i++) _movie(i)],
      );

  @override
  Future<List<Genre>> getMovieGenres() async => const [
    Genre(id: 28, name: 'Action'),
    Genre(id: 12, name: 'Adventure'),
    Genre(id: 16, name: 'Animation'),
    Genre(id: 35, name: 'Comedy'),
    Genre(id: 80, name: 'Crime'),
    Genre(id: 18, name: 'Drama'),
    Genre(id: 14, name: 'Fantasy'),
    Genre(id: 27, name: 'Horror'),
    Genre(id: 878, name: 'Sci-Fi'),
    Genre(id: 53, name: 'Thriller'),
  ];

  @override
  Future<PaginatedMovies> discoverMovies({
    int page = 1,
    int? genreId,
    String sortBy = 'popularity.desc',
    int? year,
  }) async => PaginatedMovies(
    page: 1,
    totalPages: 5,
    totalResults: 80,
    results: [for (var i = 0; i < 14; i++) _movie(i)],
  );
}

void main() {
  runApp(Lk67App(repository: _FakeRepository()));
}
