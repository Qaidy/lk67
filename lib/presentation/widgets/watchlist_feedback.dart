import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/movie_model.dart';
import '../blocs/watchlist/watchlist_cubit.dart';

/// Toggles [movie] in [WatchlistCubit] and shows a consistent SnackBar with an
/// Undo action.
void toggleWatchlistWithFeedback(BuildContext context, Movie movie) {
  final cubit = context.read<WatchlistCubit>();
  final wasSaved = cubit.isSaved(movie.id);
  cubit.toggleMovie(movie);

  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;

  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        wasSaved
            ? 'Removed “${movie.title}” from your watchlist'
            : 'Saved “${movie.title}” to your watchlist',
      ),
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () => cubit.toggleMovie(movie),
      ),
    ),
  );
}
