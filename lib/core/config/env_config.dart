import 'package:flutter_dotenv/flutter_dotenv.dart';

class EnvConfig {
  EnvConfig._();

  static const String baseUrl = 'https://api.themoviedb.org/3';
  static const String imageBaseUrl = 'https://image.tmdb.org/t/p';

  static String get readAccessToken {
    if (!dotenv.isInitialized) return '';
    return dotenv.maybeGet('TMDB_READ_ACCES_TOKEN') ??
        dotenv.maybeGet('TMDB_READ_ACCESS_TOKEN') ??
        '';
  }

  static String get apiKey {
    if (!dotenv.isInitialized) return '';
    return dotenv.maybeGet('TMDB_API_KEY') ?? '';
  }

  static String posterUrl(String? path, {String size = 'w500'}) {
    if (path == null || path.isEmpty) return '';
    return '$imageBaseUrl/$size$path';
  }

  static String backdropUrl(String? path, {String size = 'w1280'}) {
    if (path == null || path.isEmpty) return '';
    return '$imageBaseUrl/$size$path';
  }

  static String profileUrl(String? path, {String size = 'w300'}) {
    if (path == null || path.isEmpty) return '';
    return '$imageBaseUrl/$size$path';
  }
}
