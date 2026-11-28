# Tictac

A warm, calm, fully offline task manager for Android 8.0 (API 26) and newer.
No account, no backend, no ads, no tracking — Tasks live in a local SQL
database on the device.

## Status

v1 tracer bullet: capture a titled Task from a prominent Add Task action into
a persistent Inbox, with Today / Tasks / Categories bottom navigation and a
Settings entry in the top app bar.

## Architecture

Feature-first Flutter (`lib/src/features/<feature>/{domain,data,presentation}`)
with a shared app shell (`lib/src/app`) and replaceable platform boundaries
(`lib/src/core/platform`): clock, reminder scheduling, image picking,
permissions, and attachment storage are interfaces wired at the composition
root (`lib/src/app/tictac_app.dart`).

- State: Riverpod
- Navigation: go_router (bottom-nav shell)
- Persistence: Drift/SQLite, versioned schema from v1; failed opens or
  migrations surface an error and never silently clear user data
- Identity: cream/peach/orange palette, bundled Nunito Sans (SIL OFL), and an
  original checkmark/clock launcher mark with a matching native splash

## Testing

Behavior tests drive the real UI and domain code through the app composition
root with in-memory SQLite and fake platform boundaries (`test/harness`).
Persistence is exercised by recreating the composition root against the same
database.

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
```

## Launcher icon and splash

Regenerate the checkmark/clock mark for every Android density from its vector
painter (`tool/tictac_mark.dart`):

```sh
flutter test tool/generate_launcher_icons.dart
```

## CI

GitHub Actions (`.github/workflows/ci.yml`) runs code generation checks,
formatting, static analysis, and the test suite on every push and PR.
