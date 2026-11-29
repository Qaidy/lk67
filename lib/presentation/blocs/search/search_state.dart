import 'package:equatable/equatable.dart';

import '../../../data/models/movie_model.dart';

enum SearchStatus { initial, loading, loaded, loadingMore, error }

class SearchState extends Equatable {
  final SearchStatus status;
  final String query;
  final List<Movie> movies;
  final List<PersonSearchItem> people;
  final int currentPage;
  final bool hasMore;
  final String? errorMessage;

  const SearchState({
    this.status = SearchStatus.initial,
    this.query = '',
    this.movies = const [],
    this.people = const [],
    this.currentPage = 1,
    this.hasMore = false,
    this.errorMessage,
  });

  SearchState copyWith({
    SearchStatus? status,
    String? query,
    List<Movie>? movies,
    List<PersonSearchItem>? people,
    int? currentPage,
    bool? hasMore,
    String? errorMessage,
  }) {
    return SearchState(
      status: status ?? this.status,
      query: query ?? this.query,
      movies: movies ?? this.movies,
      people: people ?? this.people,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    query,
    movies,
    people,
    currentPage,
    hasMore,
    errorMessage,
  ];
}
