import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/movie_model.dart';
import '../../../data/repositories/tmdb_repository.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final TmdbRepository _repository;

  HomeCubit(this._repository) : super(const HomeState());

  Future<void> loadHomeData() async {
    emit(state.copyWith(status: HomeStatus.loading));
    try {
      final results = await Future.wait([
        _repository.getTrendingMovies(timeWindow: state.trendingWindow),
        _repository.getNowPlayingMovies(),
        _repository.getPopularMovies(),
        _repository.getTopRatedMovies(),
        _repository.getUpcomingMovies(),
        _repository.getMovieGenres(),
      ]);

      emit(
        state.copyWith(
          status: HomeStatus.loaded,
          trending: (results[0] as PaginatedMovies).results,
          nowPlaying: (results[1] as PaginatedMovies).results,
          popular: (results[2] as PaginatedMovies).results,
          topRated: (results[3] as PaginatedMovies).results,
          upcoming: (results[4] as PaginatedMovies).results,
          genres: results[5] as List<Genre>,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(status: HomeStatus.error, errorMessage: e.toString()),
      );
    }
  }

  Future<void> switchTrendingWindow(String window) async {
    if (window == state.trendingWindow) return;
    emit(state.copyWith(trendingWindow: window));
    try {
      final res = await _repository.getTrendingMovies(timeWindow: window);
      emit(state.copyWith(trending: res.results));
    } catch (_) {
      // Keep existing trending list if toggle refresh fails silently
    }
  }
}
