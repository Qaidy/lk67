import '../../core/constants/tmdb_endpoints.dart';
import '../../core/network/tmdb_client.dart';
import '../models/movie_model.dart';

class TmdbRepository {
  final TmdbClient _client;

  TmdbRepository({TmdbClient? client}) : _client = client ?? TmdbClient();

  Future<PaginatedMovies> getTrendingMovies({
    String timeWindow = 'day',
    int page = 1,
  }) async {
    final data = await _client.get(
      TmdbEndpoints.trendingMovies(timeWindow),
      queryParameters: {'page': page},
    );
    return PaginatedMovies.fromJson(data);
  }

  Future<PaginatedMovies> getNowPlayingMovies({int page = 1}) async {
    final data = await _client.get(
      TmdbEndpoints.nowPlaying,
      queryParameters: {'page': page},
    );
    return PaginatedMovies.fromJson(data);
  }

  Future<PaginatedMovies> getPopularMovies({int page = 1}) async {
    final data = await _client.get(
      TmdbEndpoints.popular,
      queryParameters: {'page': page},
    );
    return PaginatedMovies.fromJson(data);
  }

  Future<PaginatedMovies> getTopRatedMovies({int page = 1}) async {
    final data = await _client.get(
      TmdbEndpoints.topRated,
      queryParameters: {'page': page},
    );
    return PaginatedMovies.fromJson(data);
  }

  Future<PaginatedMovies> getUpcomingMovies({int page = 1}) async {
    final data = await _client.get(
      TmdbEndpoints.upcoming,
      queryParameters: {'page': page},
    );
    return PaginatedMovies.fromJson(data);
  }

  Future<List<Genre>> getMovieGenres() async {
    final data = await _client.get(TmdbEndpoints.movieGenres);
    final list = data['genres'] as List<dynamic>? ?? const [];
    return list.whereType<Map<String, dynamic>>().map(Genre.fromJson).toList();
  }

  Future<PaginatedMovies> discoverMovies({
    int page = 1,
    int? genreId,
    String sortBy = 'popularity.desc',
    int? year,
  }) async {
    final params = <String, dynamic>{
      'page': page,
      'sort_by': sortBy,
      'include_adult': false,
      if (genreId != null) 'with_genres': genreId.toString(),
      'primary_release_year': ?year,
      if (sortBy == 'vote_average.desc') 'vote_count.gte': 200,
    };
    final data = await _client.get(
      TmdbEndpoints.discoverMovies,
      queryParameters: params,
    );
    return PaginatedMovies.fromJson(data);
  }

  Future<PaginatedMovies> searchMovies({
    required String query,
    int page = 1,
  }) async {
    final data = await _client.get(
      TmdbEndpoints.searchMovies,
      queryParameters: {'query': query, 'page': page, 'include_adult': false},
    );
    return PaginatedMovies.fromJson(data);
  }

  Future<List<PersonSearchItem>> searchPeople({
    required String query,
    int page = 1,
  }) async {
    final data = await _client.get(
      TmdbEndpoints.searchPeople,
      queryParameters: {'query': query, 'page': page, 'include_adult': false},
    );
    final raw = data['results'] as List<dynamic>? ?? const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(PersonSearchItem.fromJson)
        .toList();
  }

  Future<MovieDetail> getMovieDetail(int movieId) async {
    final data = await _client.get(
      TmdbEndpoints.movieDetail(movieId),
      queryParameters: {
        'append_to_response': 'credits,videos,recommendations,similar,reviews',
      },
    );
    return MovieDetail.fromJson(data);
  }

  Future<WatchProvidersResult> getWatchProviders(
    int movieId, {
    String region = 'ID',
  }) async {
    final data = await _client.get(TmdbEndpoints.movieWatchProviders(movieId));
    final results = data['results'] as Map<String, dynamic>? ?? const {};
    final regional =
        (results[region] ?? results['US']) as Map<String, dynamic>?;
    if (regional == null) return const WatchProvidersResult();
    return WatchProvidersResult.fromJson(regional);
  }

  Future<PersonDetail> getPersonDetail(int personId) async {
    final data = await _client.get(
      TmdbEndpoints.personDetail(personId),
      queryParameters: {'append_to_response': 'movie_credits'},
    );
    return PersonDetail.fromJson(data);
  }
}
