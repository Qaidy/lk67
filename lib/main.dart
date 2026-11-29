import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'core/debug_screenshot.dart';
import 'data/repositories/tmdb_repository.dart';
import 'presentation/blocs/discover/discover_cubit.dart';
import 'presentation/blocs/home/home_cubit.dart';
import 'presentation/blocs/search/search_bloc.dart';
import 'presentation/blocs/watchlist/watchlist_cubit.dart';
import 'presentation/screens/main_shell_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: AppColors.background,
      systemNavigationBarIconBrightness: Brightness.light,
      systemNavigationBarDividerColor: Colors.transparent,
    ),
  );

  // Pre-load Host Grotesk so the first frame renders with the right typeface.
  await GoogleFonts.pendingFonts([GoogleFonts.hostGrotesk()]);
  await dotenv.load(fileName: '.env');
  assert(() {
    registerScreenshotExtension();
    return true;
  }());
  runApp(Lk67App(repository: TmdbRepository()));
}

class Lk67App extends StatelessWidget {
  final TmdbRepository repository;

  const Lk67App({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: repository,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => HomeCubit(repository)..loadHomeData()),
          BlocProvider(create: (_) => DiscoverCubit(repository)..initialize()),
          BlocProvider(create: (_) => SearchBloc(repository)),
          BlocProvider(create: (_) => WatchlistCubit()),
        ],
        child: MaterialApp(
          title: 'LK67',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.theme,
          darkTheme: AppTheme.theme,
          themeMode: ThemeMode.dark,
          scrollBehavior: const _AppScrollBehavior(),
          home: const MainShellScreen(),
        ),
      ),
    );
  }
}

class _AppScrollBehavior extends MaterialScrollBehavior {
  const _AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };
}
