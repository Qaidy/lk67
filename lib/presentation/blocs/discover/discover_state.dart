import 'package:equatable/equatable.dart';

import '../../../data/models/movie_model.dart';

enum DiscoverStatus { initial, loading, loaded, loadingMore, error }

class DiscoverState extends Equatable {
  final DiscoverStatus status;
  final List<Movie> movies;
  final List<Genre> genres;
  final int? selectedGenreId;
  final String sortBy;
  final int? selectedYear;
  final int currentPage;
  final bool hasMore;
  final String? errorMessage;

  const DiscoverState({
    this.status = DiscoverStatus.initial,
    this.movies = const [],
    this.genres = const [],
    this.selectedGenreId,
    this.sortBy = 'popularity.desc',
    this.selectedYear,
    this.currentPage = 1,
    this.hasMore = true,
    this.errorMessage,
  });

  DiscoverState copyWith({
    DiscoverStatus? status,
    List<Movie>? movies,
    List<Genre>? genres,
    int? selectedGenreId,
    bool clearGenre = false,
    String? sortBy,
    int? selectedYear,
    bool clearYear = false,
    int? currentPage,
    bool? hasMore,
    String? errorMessage,
  }) {
    return DiscoverState(
      status: status ?? this.status,
      movies: movies ?? this.movies,
      genres: genres ?? this.genres,
      selectedGenreId: clearGenre
          ? null
          : (selectedGenreId ?? this.selectedGenreId),
      sortBy: sortBy ?? this.sortBy,
      selectedYear: clearYear ? null : (selectedYear ?? this.selectedYear),
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    movies,
    genres,
    selectedGenreId,
    sortBy,
    selectedYear,
    currentPage,
    hasMore,
    errorMessage,
  ];
}
