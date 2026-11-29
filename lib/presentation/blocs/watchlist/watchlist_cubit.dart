import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/movie_model.dart';

class WatchlistCubit extends Cubit<List<Movie>> {
  WatchlistCubit() : super(const []);

  bool isSaved(int movieId) => state.any((m) => m.id == movieId);

  void toggleMovie(Movie movie) {
    if (isSaved(movie.id)) {
      emit(state.where((m) => m.id != movie.id).toList());
    } else {
      emit([movie, ...state]);
    }
  }

  void removeMovie(int movieId) {
    emit(state.where((m) => m.id != movieId).toList());
  }
}
