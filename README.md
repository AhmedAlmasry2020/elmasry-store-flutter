# El-Masry Store (Flutter)

**Author: Ahmed El-Masry**

The mobile companion to the El-Masry Store website: a game-store app for
free-to-play games, built with Flutter and Bloc. Real data, no API key needed.

## Features

- Live catalog of free-to-play games from the FreeToGame API (no key required)
- Instant search and genre filter chips
- Game details: screenshots gallery, full description, developer/publisher
  info, and a "Play for free" button that opens the game page
- Favorites per user, stored locally with Hive
- Firebase Authentication: email/password sign-up and login (see
  "Firebase setup" below)
- Dark store theme with the gold El-Masry accent

## Tech stack

- **Flutter / Dart** with Material 3 (via the official `material_ui` package)
- **flutter_bloc** for state management (GamesBloc, FavoritesCubit, AuthCubit)
- **firebase_core + firebase_auth** for real email/password accounts
- **http** for the REST API
- **Hive** for local storage (session + favorites)
- **cached_network_image** for game artwork
- **url_launcher** to open the game pages

## Requirements

- Flutter SDK 3.35 or newer (built and tested on Flutter 3.50)

## How to run

```bash
flutter pub get
flutter run -d chrome   # web
flutter run             # with an Android emulator or a phone connected
```

No Flutter installed? See DEPLOY.md - a GitHub Actions workflow builds and
publishes the app to GitHub Pages for you.

On first start, create an account (email + password) or log in. Accounts
are real Firebase accounts, so the same login works on every device. The
catalog loads from the internet, so you need a connection.

## Project structure

```
lib/
  main.dart                     Entry point: storage init, providers, theme.
  theme.dart                    Dark theme with the gold accent.
  models/game.dart              Game and GameDetail models (JSON parsing).
  services/
    games_api.dart              FreeToGame API client (catalog + details).
    local_store.dart            Hive storage: login session + favorites.
  firebase_options.dart         Firebase project config (apiKey, appId, ...).
  bloc/
    games_bloc.dart             Loads the catalog; search + genre filters.
    favorites_cubit.dart        Favorite games per user, saved locally.
    auth_cubit.dart             Firebase Auth: login, sign-up, session.
  screens/
    login_screen.dart           Login / create-account form with validation.
    main_shell.dart             Bottom navigation (Games / Favorites).
    home_screen.dart            Search bar, genre chips, games grid.
    details_screen.dart         Gallery, description, info, favorite toggle.
    favorites_screen.dart       The user's favorite games grid.
  widgets/game_card.dart        One game card (image, title, genre, heart).
  utils/image_url.dart          CORS-safe image URLs on the web (see notes).
```

## How it fits together (interview prep)

1. `main()` initializes Firebase, opens the Hive boxes, then provides
   `GamesApi` (repository) and three Blocs to the widget tree.
2. `GamesBloc` fetches the full catalog once and keeps it in memory; search
   and genre filters are computed locally, so they are instant.
3. `GameCard` and `DetailsScreen` read `FavoritesCubit`; toggling a heart
   updates the UI immediately and saves to Hive in the background.
4. `AuthCubit` wraps Firebase Auth: it listens to `authStateChanges()`, so
   a signed-in user stays signed in between launches. The root widget
   watches it and swaps between the login screen and the main app, and
   reloads that user's favorites on every change.
5. Details are fetched lazily: the full description and screenshots are only
   loaded when a game is opened.

## Notes

- **Images on the web:** the FreeToGame image host does not send CORS
  headers, which blocks images in the browser only. On the web the app routes
  images through the free images.weserv.nl proxy (see utils/image_url.dart);
  on Android/iOS the original URLs are used directly.
- **The API:** https://www.freetogame.com/api-doc - free, no key. If it is
  ever down, the app shows a friendly error with a Retry button.

## Firebase setup

The app uses Firebase Authentication (email/password), wired to the
"elmasry-store" Firebase project. The web app config lives in
`lib/firebase_options.dart` - it holds client identifiers, not secrets.

The provider enabled in the console is **Email/Password**
(Build > Authentication). Sign-up, login, logout and persistent sessions
all work out of the box.

For an Android build, register an Android app in the same Firebase project
(package name is in android/app/build.gradle.kts) and paste its config into
the `android` section of firebase_options.dart as well.

## Putting it on your CV

After you have run it yourself, describe what is really in the app, for
example:

- "Built the El-Masry Store mobile app in Flutter: a game-store client that
  browses a live free-to-play catalog from a REST API, with instant search
  and genre filters."
- "Used Bloc for state management and Hive for offline storage of sessions
  and per-user favorites."
- "Added Firebase email/password authentication (sign-up, login, and
  persistent sessions)." (wired and verified - list it once you have run
  it yourself)
