import 'package:equatable/equatable.dart';

import '../../../data/models/movie_model.dart';

enum HomeStatus { initial, loading, loaded, error }

class HomeState extends Equatable {
  final HomeStatus status;
  final String trendingWindow; // 'day' or 'week'
  final List<Movie> trending;
  final List<Movie> nowPlaying;
  final List<Movie> popular;
  final List<Movie> topRated;
  final List<Movie> upcoming;
  final List<Genre> genres;
  final String? errorMessage;

  const HomeState({
    this.status = HomeStatus.initial,
    this.trendingWindow = 'day',
    this.trending = const [],
    this.nowPlaying = const [],
    this.popular = const [],
    this.topRated = const [],
    this.upcoming = const [],
    this.genres = const [],
    this.errorMessage,
  });

  HomeState copyWith({
    HomeStatus? status,
    String? trendingWindow,
    List<Movie>? trending,
    List<Movie>? nowPlaying,
    List<Movie>? popular,
    List<Movie>? topRated,
    List<Movie>? upcoming,
    List<Genre>? genres,
    String? errorMessage,
  }) {
    return HomeState(
      status: status ?? this.status,
      trendingWindow: trendingWindow ?? this.trendingWindow,
      trending: trending ?? this.trending,
      nowPlaying: nowPlaying ?? this.nowPlaying,
      popular: popular ?? this.popular,
      topRated: topRated ?? this.topRated,
      upcoming: upcoming ?? this.upcoming,
      genres: genres ?? this.genres,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    trendingWindow,
    trending,
    nowPlaying,
    popular,
    topRated,
    upcoming,
    genres,
    errorMessage,
  ];
}
