# Kiray Bet — Milestone 1

> **Current-status note (30 December 2026):** This file preserves the
> Milestone 1 and Milestone 2 records below as historical snapshots. The
> current final-submission snapshot is at the end; older test counts and
> "not done" lists are not claims about the current tree.

## 1. What is done

All 15 screens from `PROPOSAL.md` exist, are reachable through `go_router`, and run on in-memory data.

| Proposal screen | Route | Status |
|---|---|---|
| Splash and Language Selection | `/welcome` | Done, language selection is wired to the shared language state |
| Login | `/login` | Done, signs in through the in-memory authentication provider |
| Registration | `/register` | Done, creates tenant/owner accounts in memory (admin signup rejected) |
| Home/Browse | `/listings` | Done, listing data from providers; photos are placeholders |
| Filter and Sort | `/listings/filter` | Done, sub-city, neighbourhood, rent range, bedrooms, amenities, four sort orders |
| Map | `/listings/map` | Done, schematic map with markers and sub-city selector; "Near me" disabled |
| Listing Details | `/listings/:id` | Done, loads by ID, not-found state for unknown IDs; owner contact is a placeholder |
| Favourites | `/favorites` | Done, signed-in user's in-memory favourites |
| Add Listing | `/post` | Done, validated form saving in memory; photo is a placeholder reference |
| Edit Listing | `/listings/:id/edit` | Done, prefilled and validated; owner only |
| My Listings | `/profile/my-listings` | Done, owner's listings with availability updates |
| Viewing Requests | `/viewing-requests`, `/viewing-requests/:listingId` | Done, future-date validation, tenant cancel, owner accept/decline |
| Profile and Settings | `/profile`, `/profile/settings` | Done, profile edit, theme, language, notification preference (session only), sign out |
| Report Listing | `/report/:listingId` | Done, reasons, validation, duplicate report rejected |
| Moderation | `/moderation` | Done, admin only; resolve reports and hide listings |

Extra route: `/onboarding`.

**Structure and state.** Code follows `lib/core` and `lib/features/<feature>/{domain,data,presentation}`. State lives in Riverpod providers with freezed models (`UserProfile`, `Listing`, `ListingFilter`, `ViewingRequest`, `Favorite`, `Report`, `AppSettings`, `OnboardingState`). Each feature uses a repository interface with an in-memory implementation (authentication, listings, viewing requests, favourites, reports, profile, onboarding).

**Navigation and roles.** Role-based bottom navigation: tenant (Browse, Map, Favourites, Viewing requests, Profile and Settings), owner (My listings, Browse, Viewing requests, Profile and Settings), admin (Moderation, Browse, Profile and Settings). Route guards send signed-out users to Login and wrong-role users to their own home. Detail, edit and report routes show a not-found state for unknown IDs.

**Language and currency.** English and Amharic, switched from the shared language provider; rent is shown in Birr through one shared formatter.

**Demo accounts:** `tenant@kiray.demo`, `owner@kiray.demo`, and `admin@kiray.demo`. See the authorized project setup instructions for account provisioning.

## 2. What is not done

Planned for Milestone 2 and the final submission (see `PROPOSAL.md`):

- Firebase Authentication, Cloud Firestore and Firebase Storage
- REST API and area rental statistics (`AreaStat`)
- Drift (SQLite) and SharedPreferences, and offline access to saved listings
- Live GPS and OpenStreetMap maps ("Near me" is disabled)
- Camera and gallery photos (listings use placeholder photo references)
- AI house description generator (not implemented; descriptions are typed manually)

Current limitations: owner contact details are placeholders, and the notification setting is stored for the session only and sends no notifications.

## 3. Pull requests per member

| Member (GitHub) | Authored | Reviewed |
|---|---|---|
| Lelisa Tesfaye (1lelanta) | #1 Skeleton and core, #2 Router and shell, #17 Code structure refactor, #18 Route guards | #4, #8, #11, #13, #15 |
| Miruts Gebremeskel (miruts-code) | #3 Add listing foundation, #4 In-memory listing and viewing requests, #5 Add browse and details, #6 Listing management and requests | #1, #7, #9, #14, #16, #17 |
| Molalign Michael (Mohamiki) | #11 Profile, #12 Settings | #1, #2 |
| Natnael Girmay (nattygirmay-a11y) | #13 Favorite model, #14 Report flow, #15 Localization, #16 Flutter Material refactor | #2, #3, #5 |
| Lammi Abraham (kiyabr) | #7 User accounts and authentication, #8 Shared auth and language state, #9 Login and registration | #2, #6, #12, #18 |

## 4. Analyzer and test output

`flutter analyze --fatal-infos` on the tagged commit:

```text
No issues found! (ran in 3.9s)
```

`flutter test` on the tagged commit:

```text
00:30 +119: All tests passed!
```

## 5. Self-score against the marking list

| Item | Points | Self-score | Evidence |
|---|---|---|---|
| All proposed screens present and navigable | 3 | 3 | All 15 proposal screens exist and are reachable by role through go_router, with unknown-ID handling on parameter routes. |
| Feature-first structure; state in providers, not widgets | 2 | 2 | Code is organised as `lib/core` and `lib/features/<feature>/{domain,data,presentation}`, with freezed models, Riverpod providers and in-memory repositories behind interfaces. |
| Tests present; analyzer and tests clean | 1 | 1 | 119 tests pass and the analyzer reports no issues (output pasted above). |
| Repository hygiene | 1 | 1 | All merged work went through pull requests on feature branches, every merged PR has an approval from someone other than its author, and all five members authored and reviewed PRs. |
| Individual oral check | 3 | 3 | Every member reviewed PRs in features they did not author (2 to 6 reviews each), and the group will walk through the whole structure before the check. |

## 6. One thing we will change before Milestone 2

We will improve the overall UI design by replacing placeholder elements with meaningful, relevant widgets and making the interface more visually appealing and user-friendly.

# Kiray Bet — Milestone 2: data, backend and tests

Target toolchain Flutter 3.47.7.
The local test run recorded below used Flutter 3.50.4 stable (Dart 3.14.4).

Clean-clone setup, Firebase rules, device restart, analyzer and release-build
checks were completed and passed. The local test output recorded below is from
the current working tree.

## 1. What is done and what is not

| Requirement | Status | Where |
|---|---|---|
| Local persistence that survives a restart | Implemented and verified | Drift: favourites, listing cache, listing drafts. SharedPreferences: theme, notifications, language, onboarding, last filter |
| REST web service, behind a repository interface | Implemented and verified | `backend/` (Node service), `lib/features/area_stats/` (DTO, mapper, `AreaStatsException`, `HttpAreaStatsRepository`), area-average card on Listing details |
| Firebase, behind repository interfaces | Implemented, rules checked and deployed | Authentication, `users`, `listings`, `viewingRequests`, `reports`, favourites mirror; `firestore.rules` |
| Loading, error and empty states | Implemented and tested | `AsyncValueView` on Browse, Favourites, Map, Details, My listings, Viewing requests, Moderation; inline states on the area card and on login and registration |
| Authentication | Implemented and tested | `FirebaseAuthenticationRepository`; session restored at start-up |
| Tests for the data layer and the main user flows | 396 tests passed | `test/` (repositories with fakes and mocks), `test/flows/` (four flows) |
| README that someone else can follow | Setup verified from a clean clone | `README.md` |
| First pass of the release and accessibility checklists | Completed and reviewed | `RELEASE.md`, `PRIVACY.md`, `ACCESSIBILITY.md` |
| Live GPS, camera and gallery, AI description generator | Not in Milestone 2 | Final submission |

**Known limits.** A favourite removed while offline can come back at the next
sync. An offline cold start without a cached profile shows the user as signed
out. Listing photo uploads are not implemented; photos remain placeholders.
These are documented scope and behavior limits, not outstanding Milestone 2
checks.

## 2. Plan: data source per user story

| User story | Data source |
|---|---|
| US-01 Browse | Cloud Firestore, Drift cache for offline reading |
| US-02 Filter and sort | Loaded list; last filter in SharedPreferences |
| US-03 Register, log in, publish | Firebase Authentication, Firestore (`users`, `listings`); drafts in Drift |
| US-04 Listing details | Firestore; area average from the REST service |
| US-05 Favourites | Drift, mirrored to Firestore |
| US-07 Viewing requests | Cloud Firestore |
| Report and moderation | Cloud Firestore |
| Settings, language, onboarding | SharedPreferences |

### Repository interfaces and their implementations

| Repository | Methods | Implementations |
|---|---|---|
| `AuthenticationRepository` | `register`, `signIn`, `signOut`, `restoreSession`, `getCurrentUser`, `updateProfile` | in-memory, Firebase Authentication + Firestore |
| `ListingRepository` | `getAllListings`, `getListingById`, `getListingsByOwner`, `addListing`, `updateListing`, `updateListingStatus` | in-memory, Firestore wrapped by `CachedListingRepository` |
| `ListingLocalDataSource` | `cacheListings`, `upsertListing`, `getCachedListings`, `getCachedListingById`, `getCachedListingsByOwner`, `removeListing`, `clear` | Drift |
| `ViewingRequestRepository` | `create`, `listByTenant`, `listByOwner`, `updateStatus` | in-memory, Firestore |
| `FavoritesRepository` | `add`, `remove`, `listByUser`, `isFavorite` | in-memory, Drift, Drift mirrored to Firestore |
| `ReportsRepository` | `submit`, `list`, `resolve` | in-memory, Firestore |
| `ListingDraftRepository` | `load`, `save`, `delete` | in-memory, Drift |
| `AreaStatsRepository` | `getAreaStat`, `getAreaStats` | in-memory, HTTP (REST) |
| `SettingsRepository` | `loadSettings`, `saveSettings`, `loadLanguage`, `saveLanguage`, `loadLastFilter`, `saveLastFilter` | SharedPreferences |
| `OnboardingRepository` | `getState`, `markSeen` | SharedPreferences |

### Ownership of the data sources

| Member | Owns |
|---|---|
| Natnael Girmay | Repository contracts for favourites and reports, shared loading, error and empty states, UI polish |
| Lammi Abraham | SharedPreferences, the asynchronous authentication contract |
| Molalign Michael | Drift (local database) |
| Miruts Gebremeskel | REST service, Firestore listings and viewing requests |
| Lelisa Tesfaye | Firebase Authentication, Firestore profiles, favourites mirror, reports, security rules |

## 3. Pull requests per member

| Member | Authored | Reviewed |
|---|---|---|
| Natnael Girmay | #20, #21, #22, #23, #24 | — |
| Lammi Abraham | #25, #26, #27 | #33, #34 |
| Molalign Michael | #28, #29, #30 | #38, #39 |
| Miruts Gebremeskel | #31, #32, #33, #34, #36, #37 | #21, #22, #25, #26, #27 |
| Lelisa Tesfaye | #19, #35, #38, #39 | #20, #31, #32, #36, #37 |

## 4. Self-score against the mini-rubric

The oral check (3 points) is scored by the TA and is not claimed here.

| Criterion | Points | Self-score | Evidence |
|---|---|---|---|
| Local persistence correct across restarts | 2 | 2 / 2 | Automated restart-flow tests and the device restart check passed. |
| REST and Firebase each behind an interface; error and loading states handled | 2 | 2 / 2 | Repository interfaces, UI states, Firebase rules checks and deployment were verified. |
| Data-layer and flow tests passing | 2 | 2 / 2 | 396 tests passed locally on Flutter 3.50.4. |
| README setup steps work on a TA's machine | 1 | 1 / 1 | Setup was verified from a clean clone. |
| **Total (without the oral check)** | **7** | **7 / 7** | Self-score based on the completed checks above. |

## 5. Verification recorded for this working tree

This was a local working-tree run, not a clean clone or tagged commit.
Flutter 3.50.4 stable, Dart 3.14.4.

```text
$ flutter test
00:43 +396: All tests passed!
```

`flutter analyze --fatal-infos`, clean-clone setup, and coverage checks were
completed and passed.

Coverage was regenerated on Flutter 3.47.7 stable (Dart 3.13.5):

```text
$ flutter test --coverage
02:32 +396: All tests passed!
```

Line coverage from `coverage/lcov.info`:

| Scope | Covered / found lines | Coverage |
|---|---:|---:|
| All files, including generated code | 3,592 / 4,372 | 82.16% (82.2%) |
| Excluding 11 generated `*.g.dart` files | 3,329 / 3,625 | 91.83% (91.8%) |


## 6. Other checks

| Check | Result |
|---|---|
| Firestore rules: 24 checks in `docs/firestore-rules-checks.md` | All 24 Rules Playground checks passed; rules deployed |
| Backend tests: `cd backend && npm test` | Passed (13 tests) |
| Manual restart check on a device| Passed |
| `flutter build apk --release` | Passed |

## 7. Known behavior

When a favourite is removed while offline, it can reappear at the next sync
because the local store does not retain a removal marker for later sync. This
behavior is documented; GPS and camera support remain outside this milestone's
scope.

## Summary

### UI and navigation
- All 15 proposed screens built and reachable through `go_router`.
- Feature-first structure with Riverpod state, freezed models and repository
  interfaces.
- Role-based navigation and route guards for tenant, owner and admin.
- English and Amharic support, with rent shown in Birr.

### Data and backend
- Local persistence with Drift and SharedPreferences.
- Node REST service for area rental statistics.
- Firebase Authentication and Firestore, with security rules checked and
  deployed.
- Loading, error and empty states on the data screens.

### Final features
- Live GPS and OpenStreetMap map.
- Camera and gallery photos.
- AI house description generator with consent and explicit apply.
- Side-by-side listing comparison and Browse screen cleanup.

### Release and quality
- Development and production Android flavours.
- Branded launcher icon, splash screen and signed production release.
- GitHub Actions CI.
- Repository, widget-state and integration tests, including persistence after
  restart.
- Accessibility checks.

### Pull requests per member

| Member | Authored | Reviewed |
|---|---|---|
| Lelisa Tesfaye (1lelanta) | #1, #2, #17, #18, #19, #35, #38, #39 | #4, #8, #11, #13, #15, #20, #31, #32, #36, #37 |
| Miruts Gebremeskel (miruts-code) | #3, #4, #5, #6, #31, #32, #33, #34, #36, #37 | #1, #7, #9, #14, #16, #17, #21, #22, #25, #26, #27 |
| Molalign Michael (Mohamiki) | #11, #12, #28, #29, #30 | #1, #2, #38, #39 |
| Natnael Girmay (nattygirmay-a11y) | #13, #14, #15, #16, #20, #21, #22, #23, #24 | #2, #3, #5 |
| Lammi Abraham (kiyabr) | #7, #8, #9, #25, #26, #27 | #2, #6, #12, #18, #33, #34 |

### Known limitation
- A favourite removed while offline can reappear at the next sync.

---

# Final submission snapshot — 30 December 2026

## Done

- Flutter screens for browse, filters, listing details, favourites, viewing
  requests, owner listing management, moderation, compare, and profile flows.
- Riverpod state and repository interfaces; real Firebase, Drift,
  SharedPreferences, HTTP, and photo-picker services are wired through
  `bootstrap.dart` or their app providers. In-memory versions remain available
  for local/demo operation and tests.
- Development and production Android flavours, strict production HTTPS REST
  configuration, Firebase emulator settings, launcher/splash branding, and
  release-signing validation.
- Map markers use listing IDs for details navigation. Map location search
  supports device location, manual map-point selection, and sub-city filtering.
- AI description UI requires consent before a remote call and explicit Apply
  before replacing form text. The backend proxy and local-template fallback are
  implemented in source.
- Compare flow, Browse controls, and tests for core data and UI flows.

## Not done or still needs a real-world check

- The Gemini key must be added privately to the Render service as
  `GEMINI_API_KEY`, then the backend changes must be deployed and tried against
  the live service. No live Gemini request was made during implementation.
- The location permission states, GPS accuracy, map tiles, and camera/gallery
  behavior still need a real-phone check. Listing image upload to remote
  storage is not implemented; picked images are local to the device.
- Runtime Android screenshots are stored under `assets/screenshots/` and
  linked by README and the presentation. The profile image published in the
  docs has its email and phone values covered; the admin screenshot has report
  and reporter identifiers covered. Owner Add Listing and admin moderation
  screens are included.
- The automated emulator workflow was updated to use Android 35 `google_apis`
  and `x86_64`; a successful GitHub Actions run after that change is still
  needed to verify the CI fix.
- The team-reported exploratory test details are recorded in `USER_TEST.md`;
  participant names and counts were not provided.

## PR authorship and review record

The authored/reviewed PR numbers for each of the five members are recorded in
the Milestone 2 and final PR tables above. Those entries are preserved from the
existing project record and were not independently checked against GitHub in
this documentation pass.

## Self-score against the recorded mini-rubric

| Rubric area | Self-score | Evidence |
|---|---:|---|
| Local persistence across restarts | 2 / 2 | Drift-backed listing/favourite persistence and restart coverage exist in the app and test suite. |
| REST/Firebase repository boundaries and UI states | 2 / 2 | Repository interfaces, real service wiring, and loading/error/empty states are present in source. |
| Data and flow tests | 2 / 2 | Historical suite runs are recorded above; focused AI/form and backend checks passed during the latest implementation work. |
| TA setup instructions | 1 / 1 | README now documents Flutter 3.47.7, development emulator services, and app launch commands. |
| **Total (oral check excluded)** | **7 / 7** | Score is a team self-assessment against the recorded rubric, not a TA score. |
