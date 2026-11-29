class TmdbEndpoints {
  TmdbEndpoints._();

  // Trending
  static String trendingMovies(String timeWindow) =>
      '/trending/movie/$timeWindow';

  // Movie Lists
  static const String nowPlaying = '/movie/now_playing';
  static const String popular = '/movie/popular';
  static const String topRated = '/movie/top_rated';
  static const String upcoming = '/movie/upcoming';

  // Movie Details & Sub-resources
  static String movieDetail(int movieId) => '/movie/$movieId';
  static String movieCredits(int movieId) => '/movie/$movieId/credits';
  static String movieVideos(int movieId) => '/movie/$movieId/videos';
  static String movieImages(int movieId) => '/movie/$movieId/images';
  static String movieRecommendations(int movieId) =>
      '/movie/$movieId/recommendations';
  static String movieSimilar(int movieId) => '/movie/$movieId/similar';
  static String movieReviews(int movieId) => '/movie/$movieId/reviews';
  static String movieWatchProviders(int movieId) =>
      '/movie/$movieId/watch/providers';

  // Search
  static const String searchMovies = '/search/movie';
  static const String searchPeople = '/search/person';
  static const String searchMulti = '/search/multi';

  // Discover & Genres
  static const String discoverMovies = '/discover/movie';
  static const String movieGenres = '/genre/movie/list';

  // Person
  static String personDetail(int personId) => '/person/$personId';
}
