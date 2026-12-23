# LK67

LK67 is a dark, cinematic Flutter app for discovering movies and actors powered by [The Movie Database (TMDB)](https://www.themoviedb.org/). Browse popular releases, search the TMDB catalog, explore detailed movie pages, and maintain an in-app watchlist.

The interface ships dark-only on purpose: poster and still artwork is the brightest content on every screen, and the near-black canvas from `DESIGN.md` keeps that artwork legible while one electric-blue gradient marks the primary action. Inter runs across every tier because `DESIGN.md` specifies a single variable sans for display, body, and controls.

## Features

- Home feed with trending movies, now-playing releases, popular titles, top-rated movies, and upcoming releases
- Daily or weekly trending window
- Browse by genre
- Discover movies with sorting and release-year filters
- Endless pagination and pull-to-refresh
- Live movie, actor, and director search
- Movie detail pages with synopsis, ratings, cast, trailers, reviews, recommendations, and similar titles
- Regional watch-provider information
- Personal watchlist with save, remove, and undo actions
- Responsive layouts for mobile, tablet, web, and desktop
- Dark streaming-catalogue theme following `DESIGN.md`: near-black `#0f1014` canvas, Inter across every tier, one electric-blue CTA gradient, 8px cards and 6px controls, flat tonal surfaces, and loading skeletons

## Tech Stack

- Flutter and Dart
- `flutter_bloc` for state management
- `dio` for HTTP requests
- `flutter_dotenv` for environment configuration
- `cached_network_image` for remote artwork
- `shimmer` for loading placeholders
- `google_fonts` for typography
- TMDB REST API

## Project Structure

```text
lib/
├── core/
│   ├── config/       # Environment configuration
│   ├── constants/    # TMDB endpoint definitions
│   ├── network/      # Dio-based TMDB HTTP client
│   └── theme/        # App colors and Material theme
├── data/
│   ├── models/       # Movie, person, and API response models
│   └── repositories/ # TMDB repository
└── presentation/
    ├── blocs/        # Cubits and Bloc state management
    ├── screens/      # Home, discover, search, detail, and watchlist screens
    └── widgets/      # Reusable UI components
test/
├── widget_test.dart   # Home, navigation, watchlist, large text scale
└── ui_flow_test.dart  # Discover filters, search, detail, watchlist flows
```

## Prerequisites

- A current stable Flutter SDK
- Dart SDK 3.14 or newer
- A TMDB account and API credentials
- A supported target platform and its normal Flutter tooling

Check that your environment is configured:

```bash
flutter doctor
```

## TMDB Configuration

Create a `.env` file in the project root. TMDB supports two authentication methods:

```dotenv
TMDB_READ_ACCESS_TOKEN=your_tmdb_read_access_token
```

or:

```dotenv
TMDB_API_KEY=your_tmdb_api_key
```

When both values are present, LK67 uses the read access token. Never commit `.env`; it is intentionally excluded by `.gitignore`.

The app loads `.env` as a Flutter asset, so keep the file in the repository root and do not commit real credentials.

## Installation

```bash
git clone https://github.com/Qaidy/lk67.git
cd lk67
flutter pub get
flutter run
```

To select a specific target, run:

```bash
flutter devices
flutter run -d <device-id>
```

## Running Tests

Run the complete Flutter test suite:

```bash
flutter test
```

The test suite covers the initial home screen, bottom navigation, watchlist save and undo feedback, and a full discover, search, detail, and watchlist flow at desktop and mobile widths.

## Build

### Android

```bash
flutter build apk
```

### Web

```bash
flutter build web
```

### Linux

```bash
flutter build linux
```

### Windows

```bash
flutter build windows
```

### macOS

```bash
flutter build macos
```

### iOS

On macOS:

```bash
flutter build ios
```

Additional signing and provisioning setup may be required in Xcode.

## State and Data Flow

LK67 uses the repository pattern to keep TMDB networking separate from presentation code:

```text
UI Screen
  -> Cubit / Bloc
  -> TmdbRepository
  -> TmdbClient
  -> TMDB API
```

The watchlist is currently stored in memory for the active app session. It resets when the app is restarted.

## Data Attribution

This product uses the TMDB API but is not endorsed or certified by TMDB. Movie data and artwork belong to their respective providers and rights holders.

## License

No license has been specified for this repository. Please contact the maintainers before redistributing or commercializing the project.
