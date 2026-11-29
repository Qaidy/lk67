import 'package:equatable/equatable.dart';

class Genre extends Equatable {
  final int id;
  final String name;

  const Genre({required this.id, required this.name});

  factory Genre.fromJson(Map<String, dynamic> json) {
    return Genre(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
    );
  }

  @override
  List<Object?> get props => [id, name];
}

class Movie extends Equatable {
  final int id;
  final String title;
  final String originalTitle;
  final String overview;
  final String? posterPath;
  final String? backdropPath;
  final String releaseDate;
  final double voteAverage;
  final int voteCount;
  final double popularity;
  final List<int> genreIds;
  final bool adult;
  final String originalLanguage;

  const Movie({
    required this.id,
    required this.title,
    required this.originalTitle,
    required this.overview,
    this.posterPath,
    this.backdropPath,
    required this.releaseDate,
    required this.voteAverage,
    required this.voteCount,
    required this.popularity,
    required this.genreIds,
    required this.adult,
    required this.originalLanguage,
  });

  String get releaseYear {
    if (releaseDate.length >= 4) return releaseDate.substring(0, 4);
    return 'N/A';
  }

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title:
          (json['title'] as String?) ?? (json['name'] as String?) ?? 'Untitled',
      originalTitle: (json['original_title'] as String?) ?? '',
      overview: (json['overview'] as String?) ?? '',
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      releaseDate: (json['release_date'] as String?) ?? '',
      voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0.0,
      voteCount: (json['vote_count'] as num?)?.toInt() ?? 0,
      popularity: (json['popularity'] as num?)?.toDouble() ?? 0.0,
      genreIds:
          (json['genre_ids'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const [],
      adult: (json['adult'] as bool?) ?? false,
      originalLanguage: (json['original_language'] as String?) ?? 'en',
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    posterPath,
    backdropPath,
    releaseDate,
    voteAverage,
  ];
}

class PaginatedMovies extends Equatable {
  final int page;
  final int totalPages;
  final int totalResults;
  final List<Movie> results;

  const PaginatedMovies({
    required this.page,
    required this.totalPages,
    required this.totalResults,
    required this.results,
  });

  bool get hasMore => page < totalPages;

  factory PaginatedMovies.fromJson(Map<String, dynamic> json) {
    final rawList = (json['results'] as List<dynamic>?) ?? const [];
    return PaginatedMovies(
      page: (json['page'] as num?)?.toInt() ?? 1,
      totalPages: (json['total_pages'] as num?)?.toInt() ?? 1,
      totalResults: (json['total_results'] as num?)?.toInt() ?? 0,
      results: rawList
          .whereType<Map<String, dynamic>>()
          .map(Movie.fromJson)
          .toList(),
    );
  }

  @override
  List<Object?> get props => [page, totalPages, totalResults, results];
}

class CastMember extends Equatable {
  final int id;
  final String name;
  final String character;
  final String? profilePath;
  final int order;

  const CastMember({
    required this.id,
    required this.name,
    required this.character,
    this.profilePath,
    required this.order,
  });

  factory CastMember.fromJson(Map<String, dynamic> json) {
    return CastMember(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      character: (json['character'] as String?) ?? '',
      profilePath: json['profile_path'] as String?,
      order: (json['order'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [id, name, character, profilePath];
}

class CrewMember extends Equatable {
  final int id;
  final String name;
  final String job;
  final String department;
  final String? profilePath;

  const CrewMember({
    required this.id,
    required this.name,
    required this.job,
    required this.department,
    this.profilePath,
  });

  factory CrewMember.fromJson(Map<String, dynamic> json) {
    return CrewMember(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      job: (json['job'] as String?) ?? '',
      department: (json['department'] as String?) ?? '',
      profilePath: json['profile_path'] as String?,
    );
  }

  @override
  List<Object?> get props => [id, name, job];
}

class MovieVideo extends Equatable {
  final String id;
  final String key;
  final String name;
  final String site;
  final String type;
  final bool official;

  const MovieVideo({
    required this.id,
    required this.key,
    required this.name,
    required this.site,
    required this.type,
    required this.official,
  });

  bool get isYoutube => site.toLowerCase() == 'youtube';
  String get youtubeUrl => 'https://www.youtube.com/watch?v=$key';
  String get thumbnailUrl => 'https://img.youtube.com/vi/$key/hqdefault.jpg';

  factory MovieVideo.fromJson(Map<String, dynamic> json) {
    return MovieVideo(
      id: (json['id'] as String?) ?? '',
      key: (json['key'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      site: (json['site'] as String?) ?? '',
      type: (json['type'] as String?) ?? '',
      official: (json['official'] as bool?) ?? false,
    );
  }

  @override
  List<Object?> get props => [id, key, name, site, type];
}

class MovieReview extends Equatable {
  final String id;
  final String author;
  final String content;
  final String createdAt;
  final double? rating;

  const MovieReview({
    required this.id,
    required this.author,
    required this.content,
    required this.createdAt,
    this.rating,
  });

  factory MovieReview.fromJson(Map<String, dynamic> json) {
    final authorDetails = json['author_details'] as Map<String, dynamic>?;
    return MovieReview(
      id: (json['id'] as String?) ?? '',
      author: (json['author'] as String?) ?? 'Anonymous',
      content: (json['content'] as String?) ?? '',
      createdAt: (json['created_at'] as String?) ?? '',
      rating: (authorDetails?['rating'] as num?)?.toDouble(),
    );
  }

  @override
  List<Object?> get props => [id, author, content];
}

class WatchProvider extends Equatable {
  final int providerId;
  final String providerName;
  final String? logoPath;

  const WatchProvider({
    required this.providerId,
    required this.providerName,
    this.logoPath,
  });

  factory WatchProvider.fromJson(Map<String, dynamic> json) {
    return WatchProvider(
      providerId: (json['provider_id'] as num?)?.toInt() ?? 0,
      providerName: (json['provider_name'] as String?) ?? '',
      logoPath: json['logo_path'] as String?,
    );
  }

  @override
  List<Object?> get props => [providerId, providerName];
}

class WatchProvidersResult extends Equatable {
  final String? link;
  final List<WatchProvider> flatrate;
  final List<WatchProvider> rent;
  final List<WatchProvider> buy;

  const WatchProvidersResult({
    this.link,
    this.flatrate = const [],
    this.rent = const [],
    this.buy = const [],
  });

  bool get isEmpty => flatrate.isEmpty && rent.isEmpty && buy.isEmpty;

  factory WatchProvidersResult.fromJson(Map<String, dynamic> json) {
    List<WatchProvider> parseList(String key) {
      final list = json[key] as List<dynamic>? ?? const [];
      return list
          .whereType<Map<String, dynamic>>()
          .map(WatchProvider.fromJson)
          .toList();
    }

    return WatchProvidersResult(
      link: json['link'] as String?,
      flatrate: parseList('flatrate'),
      rent: parseList('rent'),
      buy: parseList('buy'),
    );
  }

  @override
  List<Object?> get props => [link, flatrate, rent, buy];
}

class MovieDetail extends Equatable {
  final int id;
  final String title;
  final String tagline;
  final String overview;
  final String? posterPath;
  final String? backdropPath;
  final String releaseDate;
  final int runtime;
  final double voteAverage;
  final int voteCount;
  final int budget;
  final int revenue;
  final String status;
  final String? homepage;
  final List<Genre> genres;
  final List<CastMember> cast;
  final List<CrewMember> crew;
  final List<MovieVideo> videos;
  final List<Movie> recommendations;
  final List<Movie> similar;
  final List<MovieReview> reviews;

  const MovieDetail({
    required this.id,
    required this.title,
    required this.tagline,
    required this.overview,
    this.posterPath,
    this.backdropPath,
    required this.releaseDate,
    required this.runtime,
    required this.voteAverage,
    required this.voteCount,
    required this.budget,
    required this.revenue,
    required this.status,
    this.homepage,
    required this.genres,
    required this.cast,
    required this.crew,
    required this.videos,
    required this.recommendations,
    required this.similar,
    required this.reviews,
  });

  String get formattedRuntime {
    if (runtime <= 0) return 'N/A';
    final hours = runtime ~/ 60;
    final minutes = runtime % 60;
    if (hours == 0) return '${minutes}m';
    return '${hours}h ${minutes}m';
  }

  String get releaseYear {
    if (releaseDate.length >= 4) return releaseDate.substring(0, 4);
    return 'N/A';
  }

  CrewMember? get director {
    for (final member in crew) {
      if (member.job.toLowerCase() == 'director') return member;
    }
    return null;
  }

  Movie toMovie() {
    return Movie(
      id: id,
      title: title,
      originalTitle: title,
      overview: overview,
      posterPath: posterPath,
      backdropPath: backdropPath,
      releaseDate: releaseDate,
      voteAverage: voteAverage,
      voteCount: voteCount,
      popularity: 0,
      genreIds: genres.map((g) => g.id).toList(),
      adult: false,
      originalLanguage: 'en',
    );
  }

  factory MovieDetail.fromJson(Map<String, dynamic> json) {
    final credits = json['credits'] as Map<String, dynamic>? ?? const {};
    final videosMap = json['videos'] as Map<String, dynamic>? ?? const {};
    final recsMap =
        json['recommendations'] as Map<String, dynamic>? ?? const {};
    final similarMap = json['similar'] as Map<String, dynamic>? ?? const {};
    final reviewsMap = json['reviews'] as Map<String, dynamic>? ?? const {};

    return MovieDetail(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String?) ?? 'Untitled',
      tagline: (json['tagline'] as String?) ?? '',
      overview: (json['overview'] as String?) ?? '',
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      releaseDate: (json['release_date'] as String?) ?? '',
      runtime: (json['runtime'] as num?)?.toInt() ?? 0,
      voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0.0,
      voteCount: (json['vote_count'] as num?)?.toInt() ?? 0,
      budget: (json['budget'] as num?)?.toInt() ?? 0,
      revenue: (json['revenue'] as num?)?.toInt() ?? 0,
      status: (json['status'] as String?) ?? '',
      homepage: json['homepage'] as String?,
      genres: (json['genres'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(Genre.fromJson)
          .toList(),
      cast: (credits['cast'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(CastMember.fromJson)
          .toList(),
      crew: (credits['crew'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(CrewMember.fromJson)
          .toList(),
      videos: (videosMap['results'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(MovieVideo.fromJson)
          .toList(),
      recommendations: (recsMap['results'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(Movie.fromJson)
          .toList(),
      similar: (similarMap['results'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(Movie.fromJson)
          .toList(),
      reviews: (reviewsMap['results'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(MovieReview.fromJson)
          .toList(),
    );
  }

  @override
  List<Object?> get props => [id, title, releaseDate, voteAverage];
}

class PersonSearchItem extends Equatable {
  final int id;
  final String name;
  final String knownForDepartment;
  final String? profilePath;
  final double popularity;

  const PersonSearchItem({
    required this.id,
    required this.name,
    required this.knownForDepartment,
    this.profilePath,
    required this.popularity,
  });

  factory PersonSearchItem.fromJson(Map<String, dynamic> json) {
    return PersonSearchItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      knownForDepartment: (json['known_for_department'] as String?) ?? '',
      profilePath: json['profile_path'] as String?,
      popularity: (json['popularity'] as num?)?.toDouble() ?? 0.0,
    );
  }

  @override
  List<Object?> get props => [id, name, profilePath];
}

class PersonDetail extends Equatable {
  final int id;
  final String name;
  final String biography;
  final String? birthday;
  final String? placeOfBirth;
  final String knownForDepartment;
  final String? profilePath;
  final List<Movie> movieCredits;

  const PersonDetail({
    required this.id,
    required this.name,
    required this.biography,
    this.birthday,
    this.placeOfBirth,
    required this.knownForDepartment,
    this.profilePath,
    required this.movieCredits,
  });

  factory PersonDetail.fromJson(Map<String, dynamic> json) {
    final creditsMap =
        json['movie_credits'] as Map<String, dynamic>? ?? const {};
    final castList = (creditsMap['cast'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(Movie.fromJson)
        .toList();
    castList.sort((a, b) => b.popularity.compareTo(a.popularity));

    return PersonDetail(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      biography: (json['biography'] as String?) ?? '',
      birthday: json['birthday'] as String?,
      placeOfBirth: json['place_of_birth'] as String?,
      knownForDepartment: (json['known_for_department'] as String?) ?? '',
      profilePath: json['profile_path'] as String?,
      movieCredits: castList,
    );
  }

  @override
  List<Object?> get props => [id, name, profilePath];
}
