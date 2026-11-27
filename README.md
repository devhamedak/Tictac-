# Tictac

A warm, offline, account-free Android task manager.

Tictac opens directly into a calm Inbox where you can capture a Task with just
a title. Everything stays on the device — no account, no backend, no network.

## Stack

- **Flutter** (Android 8.0 / API 26 and newer, portrait phones)
- **Riverpod** for application state
- **go_router** for navigation
- **Drift / SQLite** for versioned, local-first persistence
- Bundled **Nunito Sans** rounded typography and a hand-drawn checkmark/clock
  launcher identity (no runtime font fetching)

## Architecture

The app is feature-first under `lib/src/`, with Flutter-independent domain
rules (`features/tasks/domain`), Drift persistence (`features/tasks/data`), and
replaceable platform boundaries (`core/platform`) for the clock, notification
scheduling, image picking, permissions, and attachment file storage.

The composition root (`lib/src/app/tictac_app.dart`) wires production
dependencies; the behavior-test harness swaps in in-memory SQLite and fakes
through the same constructor.

## Development

```sh
flutter pub get
flutter run
```

## Tests

```sh
flutter test
```

Behavior tests drive the real UI and domain code through the app composition
root against an in-memory SQLite database with fake platform boundaries.

## Regenerating the launcher icon

```sh
dart run tool/generate_icons.dart
```

## Continuous integration

GitHub Actions runs formatting, static analysis, and the test suite on every
push and pull request (`.github/workflows/ci.yml`).
