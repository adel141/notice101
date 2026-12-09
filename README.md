# Notice 101

A single-screen school notice board built with Flutter. The supplied UI reference is [Notice 101 · UI screens.html](Notice%20101%20%C2%B7%20UI%20screens.html).

## Run

```sh
flutter pub get
flutter run -d chrome
```

The code was built and checked with the installed Flutter 3.44.0 / Dart 3.12.0 SDK. Flutter 3.50.0 is the latest stable release listed by the official release notes; the project uses Dart 3-compatible APIs and can be run with that SDK. The first list load intentionally waits five seconds so the skeleton state is visible. Set `mockApiDelay` in `lib/features/notices/data/mock_notices_repository.dart` to change the demonstration delay, or pass a custom `Duration` when constructing `MockNoticesRepository`.

## Features

- All and unread filters, plus category filters for classes, exams, and general notices.
- Inline expansion; opening an unread card immediately updates its read status and unread count.
- Optimistic mark-all-read with rollback on failure, and a snackbar Retry action.
- Pull to refresh, skeleton loading, empty and caught-up states, and a friendly load error with Retry.
- English and Bangla UI and notice titles, light and dark themes, and local read-state persistence.
- Demo controls in the overflow menu for one-shot load/save failures and an empty collection.

## Architecture

- `lib/features/notices/domain` contains the immutable Freezed notice and state models plus the repository contract.
- `lib/features/notices/data` contains the JSON fixture and fake REST repository. Dio interceptors implement the local `/notices` endpoints without contacting a server.
- `lib/core/storage` stores read flags through a small SharedPreferences abstraction.
- `lib/features/notices/presentation` contains the Riverpod controller and screen. The controller handles immediate updates, rollback, duplicate-operation protection, filters, and refresh.
- `lib/core/routing` configures go_router for the single-screen app; `lib/app` configures themes, localization, and the router.
- `assets/translations` contains English and Bangla UI strings.

The fixture contains the five sample notices visible in the supplied UI screens. The instructions mention twelve notices, but the remaining seven records were not supplied, so they have not been invented. The sample UI provides full body text for only the exam reminder; other bodies remain blank until source copy is available.

## Verification

Run the code generator after changing Freezed or Riverpod annotated files:

```sh
dart run build_runner build
```

Then run:

```sh
dart format .
flutter analyze
flutter test
```

The current tests cover fixture loading, persistence across repository instances, optimistic single-read rollback, mark-all rollback, one-shot failure recovery, and empty mode.

## Not included yet

- The seven unavailable fixture records and their exact copy.
- Swipe-to-read and attachment chips.
- Phone screenshots and the requested 30-second screen recording. `flutter devices` reported Windows, Chrome, and Edge only; no phone or emulator was connected, so device evidence has not been fabricated. Use the demo controls to capture list, expanded, failed-save, loading, empty, and error states on a phone when one is available.

With more time, add widget-level interaction coverage for locale/theme layout on narrow devices and capture the requested phone evidence on a connected device.
