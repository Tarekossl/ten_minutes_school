# Notice 101

A small notice board for students, on a single screen. Unread notices stand
out. Tapping a notice opens it in place and marks it read straight away. If
the save fails, the notice quietly goes back to unread and a snackbar offers
Retry.

Built with Flutter 3.50 (stable) and Dart 3.14, using Riverpod (codegen),
go_router, Dio, freezed and easy_localization. English and Bangla, light and
dark mode.

## Screenshots

All taken on one phone (Pixel 7 emulator, Android 17).

| Notices | Notice opened (in place) | Save failed (rollback) |
|---|---|---|
| ![Notices](docs/screenshots/01_notices.png) | ![Opened](docs/screenshots/02_notice_opened.png) | ![Rollback](docs/screenshots/03_save_failed_rollback.png) |

| Loading | Empty | Error |
|---|---|---|
| ![Loading](docs/screenshots/04_loading.png) | ![Empty](docs/screenshots/05_empty.png) | ![Error](docs/screenshots/06_error.png) |

| Unread filter: all caught up | Bangla | Dark mode |
|---|---|---|
| ![Caught up](docs/screenshots/07_unread_caught_up.png) | ![Bangla](docs/screenshots/08_bangla.png) | ![Dark](docs/screenshots/09_dark.png) |

Screen recording (about 30 s): [docs/screen_recording.mp4](docs/screen_recording.mp4)

## How to run

```bash
flutter pub get
flutter run
```

Generated files (`*.g.dart`, `*.freezed.dart`, `locale_keys.g.dart`) are
committed, so the app runs right after cloning. After you change a
`@riverpod`, `@freezed` or DTO class, or a translation file, regenerate them:

```bash
dart run build_runner build -d
dart run easy_localization:generate -S assets/translations -f keys -O lib/core/l10n -o locale_keys.g.dart
```

Checks:

```bash
flutter analyze   # No issues found
flutter test      # 64 tests
dart format .
```

### Seeing each state

The settings sheet (the **⚙ tune** icon, top right) has language, theme and
three debug switches.

| State | How to see it |
|---|---|
| **Loading** | Start the app. The mock API answers after 5 s, so the skeleton shows for 5 s. |
| **Empty** | Turn on **Return empty list** and pull to refresh. Or comment out the marked `'notices':` line in [`mock_notice_server.dart`](lib/features/notices/data/mock/mock_notice_server.dart) as the brief describes. |
| **Error** | Turn on airplane mode, then tap **Reload from scratch** (or restart the app). Turn airplane mode off and tap **Retry**. **Fail next load** does the same without touching the network. |
| **Rollback** | Turn on **Fail next save**, then open an unread notice. It turns read, then rolls back to unread with a "Couldn't mark as read · RETRY" snackbar. |
| **All caught up** | Pick the **Unread** chip, then tap **Mark all read**. |
| **Persistence** | Read a few notices, close the app fully, and open it again. |

Nothing fails at random. Each "fail next" switch fails exactly once, then
turns itself off.

## What's in it

**Must have**
- [x] Notices are fetched through a repository from a mock API (a Dio interceptor over the local JSON file, 5 s delay).
- [x] All / Unread filter chips, an unread count badge, and pull to refresh.
- [x] Optimistic mark-as-read on open and Mark all read, both rolling back if the save fails, and both protected against double taps.
- [x] Tapping a notice expands it in place. There is no detail screen.
- [x] Read state survives an app restart (shared_preferences).
- [x] Loading skeleton, empty state, error state with Retry, and "You're all caught up" under the Unread filter.
- [x] Unread is obvious without colour alone.
- [x] English and Bangla, with no hard-coded user text; light and dark mode; colours and spacing come from the theme.

**Bonus**
- [x] Category filter chips (Exams, Classes, General).
- [x] Swipe to mark read or unread, with Undo.
- [x] An attachment chip when a notice has a link.

## Architecture

```
lib/
  main.dart                  Composition root: connects data → presentation
  app.dart                   MaterialApp.router, theme, locales
  core/
    debug/                   Debug switches (fail next load/save, empty)
    l10n/                    Locales, generated LocaleKeys
    router/                  go_router (one route)
    settings/                Theme mode, kept across restarts
    storage/                 SharedPreferences provider
    theme/                   Palette, AppSpacing + AppPalette theme extensions
  features/notices/
    domain/                  Notice, NoticesFeed, NoticeFilter, NoticeFailure,
                             NoticeRepository (interface). Pure Dart.
    data/                    Mock server + Dio interceptor, DTOs, mappers,
                             NoticeApi, NoticeRepositoryImpl, read-state store
    presentation/            NoticesController, view providers, screen, widgets
assets/
  mock/notices.json          12 bilingual notices
  translations/{en,bn}.json
```

**Layer rule:** `presentation/` never imports `data/` (checked with
`grep -r "/data/" lib/features/notices/presentation`, which finds nothing).
The presentation layer declares `noticeRepositoryProvider` with the domain
interface as its type. `main.dart` is the only file that overrides it with
the data implementation, and tests override it with a fake.

**Request path:**
`NoticesController → NoticeRepository → NoticeApi (Dio) → MockApiInterceptor → MockNoticeServer`.
The interceptor answers every request locally, so nothing goes over the
network.

| Call | Returns |
|---|---|
| `GET /notices` | `200 { server_time, notices: [...] }` |
| `GET /notices?filter=unread` | the same shape, unread notices only |
| `POST /notices/{id}/read` | `200 { id, is_read: true }` |
| `POST /notices/{id}/unread` | `200 { id, is_read: false }` (added for the swipe bonus) |
| `POST /notices/read-all` | `200 { updated: <count> }` |

## Key decisions

1. **`material_ui` instead of `package:flutter/material.dart`.** In Flutter
   3.50, `flutter/material` is deprecated and the template imports
   `material_ui`. A side effect: easy_localization still registers the old
   Material localization delegates, which `material_ui` widgets can't see, so
   the app crashed in Bangla ("No MaterialLocalizations found").
   [`AppLocales.delegates`](lib/core/l10n/app_locales.dart) keeps
   easy_localization's translation delegate and adds `material_ui`'s own
   delegates. A widget test renders the screen in Bangla to cover this.
2. **Optimistic updates with per-notice rollback.** The UI changes first and
   the save runs after. On failure, only the notices that save changed are
   reverted, rather than restoring a snapshot of the whole list. A snapshot
   would undo any other change made in the meantime.
3. **Double taps.** Each notice has at most one save in flight. A second
   open while the first is running is ignored. Mark all read runs one at a
   time and waits for any single save that's still running. Retry and Undo
   wait for the running save instead of being dropped. A refresh that
   returns while a save is running keeps that save's optimistic value.
4. **A failed refresh keeps the list.** Pull to refresh failing (for example
   offline) shows a snackbar with Retry. Throwing away a perfectly good list
   for a full-screen error would be unkind. The full error state is used
   only when there's nothing to show.
5. **Riverpod's automatic retry is off** for the notices provider. Riverpod 3
   retries failed providers in the background by default, which hid the
   error state. The brief wants a visible error with an explicit Retry.
6. **Unread without colour alone.** An unread card has a bold title, a "New"
   text label, an accent bar on its left edge and full opacity. Read cards
   fade to 55 %. Screen readers hear "Unread notice" or "Read notice".
7. **The open notice stays visible under the Unread filter.** Otherwise,
   opening an unread notice would mark it read and remove it from the list
   while you're reading it.
8. **Mock data dates.** The brief's `published_at` values are clock times
   only (`"09:45:00"`), which can't produce "Yesterday" or "Mon". The JSON
   stores full timestamps and a fixed `server_time`. The mock server shifts
   them all by (now − `server_time`), so the newest notice always reads
   "2 h ago". The brief's five notices keep their original times and text.
9. **"2 h ago" is measured against the server's `server_time`**, not the
   phone's clock, so a wrong device clock can't show a notice from the
   future. Counts, times and day names use Bangla digits and day names in
   Bangla.
10. **Delays.** The brief says both "5 seconds" (States section) and "about
    half a second" (Mock API section). Loading uses 5 s so the skeleton can
    be checked. Saves use 0.8 s, so a forced failure rolls back quickly
    enough to follow. Both are one constant in
    [`mock_api_config.dart`](lib/features/notices/data/mock/mock_api_config.dart).
11. **Where read state is saved.** The brief asks the mock API to keep the
    read flags in memory and also save them to local storage. The mock
    server does exactly that through `ReadStateStore` (one JSON map in
    shared_preferences, with a versioned key; a corrupt value is ignored).
12. **Offline detection.** Since no request really goes out,
    `connectivity_plus` is checked in the interceptor. Offline requests fail
    with a Dio connection error, which the repository maps to
    `NetworkFailure`.
13. **Errors never reach the UI raw.** The repository turns every exception
    into `NetworkFailure` or `ServerFailure`. The UI shows only translated,
    friendly text.
14. **Debug switches are in all builds**, not only debug builds, so the
    rollback and error states can also be demonstrated on a release build.
    In a real app they would be behind `kDebugMode`.
15. **`kotlin.incremental=false`** in `android/gradle.properties`. On
    Windows, with the project and the pub cache on different drives, the
    Kotlin incremental cache fails to close and the Android build breaks.
16. **Labels use `context.tr(...)`, never context-free `.tr()`.** The
    context version registers a dependency on the locale, so every label
    rebuilds when the language changes. With plain `.tr()`, `const` widgets
    such as "Mark all read" stayed in English after switching to Bangla.
    Found on the emulator; a widget test now switches language at runtime.
17. **The screen decides by state first, value second.** In Riverpod 3 a
    loading or error state keeps the previous value. So "Reload from
    scratch" checks `isLoading` / `hasError` before `value`; otherwise the
    old list stayed on screen instead of the skeleton or the error.
18. **Long titles end with an ellipsis** in the app bar (Bangla text and a
    large font size overflowed the row).

## What I cut

- **Opening attachments.** The chip shows that a notice has a link and its
  file name, but tapping it does nothing (that needs `url_launcher` and a
  real file).
- **Caching the notice list offline.** Only read flags are saved. Starting
  the app offline shows the error state, not the last list.
- **Pagination.** Twelve notices don't need it.
- **Golden tests and on-device integration tests.** Behaviour is covered by
  unit and widget tests instead.

## With more time

- Cache the last list, so an offline start shows stale data plus a banner.
- Queue failed saves and retry them when the connection comes back.
- Integration tests on a device (`integration_test`), plus golden tests for
  light, dark, English and Bangla.
- CI (GitHub Actions) running `flutter analyze`, `dart format` and
  `flutter test` on every push.
- An accessibility pass with TalkBack and large font sizes.
- Open attachments with `url_launcher`, plus deep links to a notice through
  go_router.

## Tests

64 tests in [`test/`](test/):

- Mock JSON shape: 12 notices, unique ids, both languages, no future dates.
- Domain: language fallback, filters, unread count.
- Mock server: routes, sorting, date shift, read/unread/read-all, read state
  surviving a restart, each failure switch firing exactly once, the empty
  switch, 404s, corrupt saved data.
- Repository through real Dio: mapping, offline → `NetworkFailure`, forced
  failures → `ServerFailure`.
- Controller: optimistic updates, rollback, double taps, mark-all waiting for
  a running save, Undo, a failed refresh keeping the list, a refresh not
  overwriting a pending save.
- Relative time rules and Bangla digits.
- Screen widget tests with real translations: list and badge, opening and
  counting down, rollback snackbar, all caught up, error with Retry, empty,
  Bangla with dark mode, switching language at runtime, reload from scratch
  showing the skeleton and then the error.

## AI usage

Built with Claude Code (Claude Opus 5.5) in VS Code. Every prompt, in order,
is in [AI_PROMPTS.md](AI_PROMPTS.md), with what each one produced and what I
checked.
