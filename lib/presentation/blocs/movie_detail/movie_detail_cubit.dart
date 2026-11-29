import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/movie_model.dart';
import '../../../data/repositories/tmdb_repository.dart';
import 'movie_detail_state.dart';

class MovieDetailCubit extends Cubit<MovieDetailState> {
  final TmdbRepository _repository;

  MovieDetailCubit(this._repository) : super(const MovieDetailState());

  Future<void> loadMovieDetail(int movieId) async {
    emit(state.copyWith(status: MovieDetailStatus.loading));
    try {
      final results = await Future.wait([
        _repository.getMovieDetail(movieId),
        _repository.getWatchProviders(movieId),
      ]);

      emit(
        state.copyWith(
          status: MovieDetailStatus.loaded,
          detail: results[0] as MovieDetail,
          watchProviders: results[1] as WatchProvidersResult,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: MovieDetailStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
