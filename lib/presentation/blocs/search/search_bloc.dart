import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/movie_model.dart';
import '../../../data/repositories/tmdb_repository.dart';
import 'search_event.dart';
import 'search_state.dart';

EventTransformer<T> _debounce<T>(Duration duration) {
  return (events, mapper) {
    final controller = StreamController<T>.broadcast();
    Timer? timer;
    late final StreamSubscription<T> sub;
    sub = events.listen(
      (event) {
        timer?.cancel();
        timer = Timer(duration, () {
          if (!controller.isClosed) controller.add(event);
        });
      },
      onError: controller.addError,
      onDone: () {
        timer?.cancel();
        controller.close();
      },
    );
    controller.onCancel = () {
      timer?.cancel();
      sub.cancel();
    };
    return controller.stream.asyncExpand(mapper);
  };
}

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  final TmdbRepository _repository;

  SearchBloc(this._repository) : super(const SearchState()) {
    on<SearchQueryChanged>(
      _onQueryChanged,
      transformer: _debounce(const Duration(milliseconds: 400)),
    );
    on<SearchCleared>(_onCleared);
    on<SearchLoadMoreMovies>(_onLoadMore);
  }

  Future<void> _onQueryChanged(
    SearchQueryChanged event,
    Emitter<SearchState> emit,
  ) async {
    final trimmed = event.query.trim();
    if (trimmed.isEmpty) {
      emit(const SearchState());
      return;
    }

    emit(state.copyWith(status: SearchStatus.loading, query: trimmed));
    try {
      final results = await Future.wait([
        _repository.searchMovies(query: trimmed, page: 1),
        _repository.searchPeople(query: trimmed, page: 1),
      ]);

      final moviePage = results[0] as PaginatedMovies;
      final peopleList = results[1] as List<PersonSearchItem>;

      emit(
        state.copyWith(
          status: SearchStatus.loaded,
          movies: moviePage.results,
          people: peopleList,
          currentPage: moviePage.page,
          hasMore: moviePage.hasMore,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(status: SearchStatus.error, errorMessage: e.toString()),
      );
    }
  }

  void _onCleared(SearchCleared event, Emitter<SearchState> emit) {
    emit(const SearchState());
  }

  Future<void> _onLoadMore(
    SearchLoadMoreMovies event,
    Emitter<SearchState> emit,
  ) async {
    if (!state.hasMore ||
        state.query.isEmpty ||
        state.status == SearchStatus.loadingMore) {
      return;
    }

    emit(state.copyWith(status: SearchStatus.loadingMore));
    try {
      final nextPage = state.currentPage + 1;
      final res = await _repository.searchMovies(
        query: state.query,
        page: nextPage,
      );
      emit(
        state.copyWith(
          status: SearchStatus.loaded,
          movies: [...state.movies, ...res.results],
          currentPage: res.page,
          hasMore: res.hasMore,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(status: SearchStatus.loaded, errorMessage: e.toString()),
      );
    }
  }
}
