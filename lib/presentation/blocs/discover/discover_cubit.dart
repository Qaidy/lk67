import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/tmdb_repository.dart';
import 'discover_state.dart';

class DiscoverCubit extends Cubit<DiscoverState> {
  final TmdbRepository _repository;

  DiscoverCubit(this._repository) : super(const DiscoverState());

  Future<void> initialize() async {
    emit(state.copyWith(status: DiscoverStatus.loading));
    try {
      final genres = await _repository.getMovieGenres();
      final page1 = await _repository.discoverMovies(
        page: 1,
        genreId: state.selectedGenreId,
        sortBy: state.sortBy,
        year: state.selectedYear,
      );
      emit(
        state.copyWith(
          status: DiscoverStatus.loaded,
          genres: genres,
          movies: page1.results,
          currentPage: page1.page,
          hasMore: page1.hasMore,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: DiscoverStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> applyFilters({
    int? genreId,
    bool clearGenre = false,
    String? sortBy,
    int? year,
    bool clearYear = false,
  }) async {
    emit(
      state.copyWith(
        status: DiscoverStatus.loading,
        selectedGenreId: genreId,
        clearGenre: clearGenre,
        sortBy: sortBy,
        selectedYear: year,
        clearYear: clearYear,
      ),
    );
    try {
      final res = await _repository.discoverMovies(
        page: 1,
        genreId: clearGenre ? null : (genreId ?? state.selectedGenreId),
        sortBy: sortBy ?? state.sortBy,
        year: clearYear ? null : (year ?? state.selectedYear),
      );
      emit(
        state.copyWith(
          status: DiscoverStatus.loaded,
          movies: res.results,
          currentPage: res.page,
          hasMore: res.hasMore,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: DiscoverStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> loadMore() async {
    if (!state.hasMore ||
        state.status == DiscoverStatus.loading ||
        state.status == DiscoverStatus.loadingMore) {
      return;
    }

    emit(state.copyWith(status: DiscoverStatus.loadingMore));
    try {
      final nextPage = state.currentPage + 1;
      final res = await _repository.discoverMovies(
        page: nextPage,
        genreId: state.selectedGenreId,
        sortBy: state.sortBy,
        year: state.selectedYear,
      );
      emit(
        state.copyWith(
          status: DiscoverStatus.loaded,
          movies: [...state.movies, ...res.results],
          currentPage: res.page,
          hasMore: res.hasMore,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: DiscoverStatus.loaded,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
