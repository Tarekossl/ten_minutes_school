# AI usage log

- **Tool:** Claude Code (VS Code extension)
- **Model:** Claude Opus 5.5
- **Date:** 9 December 2026

Every prompt I sent is listed below in order, word for word (including
typos). Under each one: what it produced and what was checked.

---

### Prompt 1

> read this carefully and give me  instruction to complete it in five step.

*(Attached: `Assessment Brief.pdf`)*

**Result:** a five-step plan: setup, domain + mock data, data layer, state +
UI, deliverables. It also pointed out three things in the brief:
- the delay is given two ways (5 s and about 0.5 s);
- the brief has only 5 notices but asks for 12;
- `published_at` holds a clock time only, with no date.

**Correction later:** the plan said to remove `material_ui`. That was wrong:
in Flutter 3.50, `material_ui` replaces the deprecated
`package:flutter/material.dart`. It was caught and corrected in prompt 2.

---

### Prompt 2

> please complete the first step

**Result:**
- Packages added.
- Light and dark themes from the brief palette, with `AppSpacing` and
  `AppPalette` theme extensions.
- English and Bangla translations, with generated `LocaleKeys`.
- go_router, a persisted theme mode, and the feature folder skeleton.

**Checked:** `flutter analyze` clean, theme tests passing.
**Commit:** `chore: project setup, theme, localization, routing`.

---

### Prompt 3

> complete second step

**Result:**
- 12 bilingual mock notices: the brief's 5 plus 7 new.
- Full timestamps and a `server_time` anchor.
- Freezed `Notice` and `NoticesFeed`, the `NoticeFilter` enum, the sealed
  `NoticeFailure`, and the `NoticeRepository` interface.

**Checked:** a JSON shape test and domain tests. The domain layer imports
only `freezed_annotation`.
**Commit:** `feat(notices): domain models and mock data`.

---

### Prompt 4

> now complete second step

*(Sent by mistake and interrupted before anything ran.)*

> mistake. complete third step

**Result:**
- The mock server: in-memory flags, saved to shared_preferences.
- A Dio interceptor with the 5 s delay and offline detection.
- The debug switches.
- DTOs and mappers.
- A repository that maps every error to `NetworkFailure` or `ServerFailure`.
- `main.dart` as the only place connecting data to presentation.

**Checked:** 19 new tests (mock server and repository through real Dio).
Nothing in `presentation/` imports `data/`.
**Commit:** `feat(notices): mock API, repository, local persistence`.

---

### Prompt 5

> complete fourth step

**Result:**
- `NoticesController`: optimistic read, swipe with Undo, Mark all read,
  per-notice rollback and double-tap guards.
- The screen: chips, badge, cards that expand in place, pull to refresh,
  skeleton, empty, all-caught-up and error states, and the settings sheet.

**Problems found by the new widget tests and fixed:**
- Bangla crashed, because easy_localization registers the old Material
  localization delegates.
- Riverpod 3's automatic retry hid the error state.
- The Android build failed with a Kotlin incremental cache error on Windows.

**Checked:** 61 tests passing, analyze clean, debug APK built.
**Commit:** `feat(notices): list, filters, optimistic read, rollback, states`.

---

### Prompt 6

> complete fifth step

**Result:**
- This file and the README (how to run, how to see each state, key
  decisions, what was cut, what's next).
- A Pixel 7 emulator created from the installed system image.
- Screenshots of every screen on that one emulator.
- Two bugs found while taking the screenshots, each fixed with a test that
  fails on the old code: labels staying in English after switching to
  Bangla (commit `fix(l10n): ...`), and "Reload from scratch" not showing
  the skeleton or the error (commit `fix(notices): ...`).
- A screen recording, scripted with adb so the taps are repeatable.

### Prompt 7

> start again

(Sent after the session was interrupted part-way through step 5.)

**Result:**
- Restarted the emulator. The first recording on the freshly booted
  emulator ran too slowly and ended in the wrong state, so I checked each
  step with screenshots and recorded again once the emulator was warm.
- README test count and key decisions updated; docs committed and pushed.

---

## How I used the AI

- I gave the brief and asked for a plan first, then one step at a time, and
  committed after each step, so every commit is a working state.
- I read each step's summary before asking for the next. Every
  non-obvious choice is written down with its reason under "Key decisions"
  in the README.
- Claims were checked by running things, not trusted: `flutter analyze`,
  64 tests, a debug APK build, and the app running on an emulator.
