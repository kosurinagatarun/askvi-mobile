# AskVi app

One Flutter app for iPhone, iPad, Android, Windows and macOS. No web build: the website covers browsers.

## Run

    flutter pub get
    flutter run                                            # demo mode: made-up data, any 6-digit code
    flutter run --dart-define=API_BASE=https://api.askvi.ae

## Check

    flutter analyze
    flutter test

## Build

Android builds on the Linux server. iPhone, Mac and Windows build in GitHub Actions
(`.github/workflows/build.yml`, started by hand).

    flutter build apk --release --dart-define=API_BASE=https://api.askvi.ae

## Notes

- App ID: `ae.askvi.app`.
- Text lives in `lib/l10n/app_en.arb` and `app_ar.arb`. The Arabic needs a native reader's check.
- Fonts (DM Sans, Caveat, IBM Plex Sans Arabic) are bundled; licences are in `assets/fonts/`.
- Icons are generated from `assets/brand/` with `dart run flutter_launcher_icons`.
- Android releases are signed with the key in `../askvi-app-signing/` (not in git). Keep a copy:
  without it, installed apps cannot be updated.
- With `API_BASE`, Home and Company show your real companies. Without it, they show sample data.
- Menu, tabs, side panel and routes all come from `lib/features/shell/nav.dart`.
- Screens are written once with the widgets in `lib/design/adaptive/` (page, list and detail,
  table, sheet or dialog, loading, error and offline).
- Server calls go through `lib/core/api_client.dart`, which renews the sign-in token when needed.
- Sign-in: email code or Google (Android, iOS, macOS), then the two-step code if the account has it.
- App lock (More, Settings) uses the device's fingerprint, face or passcode.
- Adding a company needs the `companies/scan` and `confirm` routes on the server.
