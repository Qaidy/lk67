import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/movie_model.dart';
import '../blocs/discover/discover_cubit.dart';
import '../blocs/watchlist/watchlist_cubit.dart';
import '../widgets/app_nav_bar.dart';
import 'discover_screen.dart';
import 'home_screen.dart';
import 'search_screen.dart';
import 'watchlist_screen.dart';

class MainShellScreen extends StatefulWidget {
  final int initialIndex;

  const MainShellScreen({super.key, this.initialIndex = 0});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  late int _index = widget.initialIndex.clamp(0, 3);

  void _select(int index) {
    if (index == _index) return;
    ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
    setState(() => _index = index);
  }

  void _browseGenre(Genre genre) {
    context.read<DiscoverCubit>().applyFilters(genreId: genre.id);
    _select(1);
  }

  @override
  Widget build(BuildContext context) {
    final watchlistCount = context.watch<WatchlistCubit>().state.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(
            onBrowseGenre: _browseGenre,
            onSearchTap: () => _select(2),
          ),
          const DiscoverScreen(),
          const SearchScreen(),
          WatchlistScreen(onExplore: () => _select(1)),
        ],
      ),
      bottomNavigationBar: AppNavBar(
        index: _index,
        onChanged: _select,
        watchlistCount: watchlistCount,
      ),
    );
  }
}
