import 'package:equatable/equatable.dart';

import '../../../data/models/movie_model.dart';

enum MovieDetailStatus { initial, loading, loaded, error }

class MovieDetailState extends Equatable {
  final MovieDetailStatus status;
  final MovieDetail? detail;
  final WatchProvidersResult? watchProviders;
  final String? errorMessage;

  const MovieDetailState({
    this.status = MovieDetailStatus.initial,
    this.detail,
    this.watchProviders,
    this.errorMessage,
  });

  MovieDetailState copyWith({
    MovieDetailStatus? status,
    MovieDetail? detail,
    WatchProvidersResult? watchProviders,
    String? errorMessage,
  }) {
    return MovieDetailState(
      status: status ?? this.status,
      detail: detail ?? this.detail,
      watchProviders: watchProviders ?? this.watchProviders,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, detail, watchProviders, errorMessage];
}
