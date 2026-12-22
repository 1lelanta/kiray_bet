# Kiray Bet — Release Checklist (Milestone 2 First Pass)

Status key: **Pass** | **In progress** | **Not yet**

Note: This is a first-pass checklist created in PR-07 before Firebase (PR-13 to PR-16), Drift (PR-08 to PR-10), REST area stats (PR-11 to PR-12), and final integration (PR-17) are merged. Lelisa refreshes all statuses in PR-17.

## Build & Quality Gates

- [ ] **In progress** — `flutter pub get` succeeds cleanly on course toolchain Flutter 3.47.7 (verified on baseline PR-01; re-check after final merges in PR-17).
- [ ] **In progress** — `flutter analyze --fatal-infos` reports zero issues on Flutter 3.47.7 (re-check in PR-17).
- [ ] **In progress** — `flutter test --coverage` passes with coverage summary pasted into `MILESTONE.md` (PR-17).
- [ ] **Pass** — Generated files (`*.freezed.dart`, `*.g.dart`) are committed so a clean clone needs no extra code-generation step before running tests.
- [ ] **Not yet** — Clean-clone verification following `README.md` completed and `m2` tag pushed (PR-17).

## Configuration & Secrets

- [ ] **Pass** — REST API base URL is supplied via `--dart-define=API_BASE_URL=...` (`AppConfig`) rather than hardcoded credentials.
- [ ] **In progress** — Firebase Auth and Firestore profile integration are in place; Android/iOS project configuration still needs to be generated for the target Firebase project.
- [ ] **Not yet** — Firestore security rules restrict writes to authenticated owners/admins and reads to authorized users (final rules in PR-16).
- [ ] **Pass** — No paid services or billing cards required (photo upload and paid storage skipped in Milestone 2).

## Functionality & States

- [ ] **Pass** — Settings, theme, notifications, signed-out language, onboarding-seen, and last-used filter persist across restarts via `SharedPreferences` (PR-05).
- [ ] **Pass** — Authentication repository contract is async with `restoreSession`, loading indicators, disabled buttons, and typed `AuthenticationFailure` errors including `networkError` (PR-06).
- [ ] **Not yet** — Drift local database for cached listings, offline favourites, and listing drafts (PR-08 to PR-10).
- [ ] **Not yet** — REST area statistics backend and client card with timeout and typed error handling (PR-11 to PR-12).
- [ ] **In progress** — Firebase Auth and `users/{uid}` profiles (PR-15); Firestore listings, viewing requests, favourites mirror, and reports remain (PR-13 to PR-16).
- [ ] **Pass** — Shared `AsyncValueView` provides loading, error-with-retry, and empty states on repository-backed screens (PR-03).
- [ ] **Not yet** — End-to-end flow tests covering sign-in, browse, favourite persistence, publish, viewing request, and offline browse (PR-17).

## Documentation & Governance

- [ ] **Pass** — First-pass `ACCESSIBILITY.md` and `PRIVACY.md` added (PR-07).
- [ ] **Not yet** — `README.md`, `MILESTONE.md`, and per-file `AI_USAGE.md` finalized (PR-17).
- [ ] **Not yet** — Consistent contributor credits verified across `docs/`, `MILESTONE.md`, and `AI_USAGE.md` before the oral check.
- [ ] **Pass** — `m1` tag remains untouched.
