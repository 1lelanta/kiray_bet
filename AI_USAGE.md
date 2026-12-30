# AI usage disclosure: Kiray Bet, Milestone 1

> This file contains the team's earlier Milestone 1/2 disclosures and the
> additional final integration work below. Historical test totals are retained
> as historical records, not as current CI results.

## Tools used

| Member | Tool | Version / model | Used for |
|---|---|---|---|
| Miruts Gebremeskel | Codex | 6.0 luna| Explanations, debugging suggestions, and implementation guidance for listing features: model/repository, browse, details, listing management, and viewing requests. |
| Lammi Abraham | Antigravity |gemini flash 3.8| Explanations, debugging suggestions, and implementation guidance for authentication: accounts, shared authentication and language state, login, and registration. |
| Lelisa Tesfaye | GitHub Copilot |gpt 6| Explanations, debugging suggestions, and implementation guidance for the project skeleton, core structure, router, shell, and route guards. |
| Natnael Girmay | ChatGPT | 6 | Explanations, debugging suggestions, and implementation guidance for favourites, reports, localization, and the Flutter Material refactor. |
| Molalign Michael | Claude |Opus 5.5| Explanations, debugging suggestions, and implementation guidance for profile and settings features. |


## What was generated and where

| Files / area | Member | AI-use level | What the tool produced | What the team changed or retained responsibility for | How it was checked |
|---|---|---|---|---|---|
| `lib/features/listings/` (listing model/repository, browse, details, listing management, viewing requests) | Miruts | 3 — Draft and verify | Explanations of feature structure, possible fixes and implementation steps for listing workflows. | The implementation was reviewed against the in-memory/provider design; team members provided review comments. | Listing repository, form, browse/filter, map and viewing-request tests; integrated Flutter analysis and tests; browser run. |
| `lib/features/authentication/` (accounts, shared authentication/language state, login, registration) | Lammi | 3 — Draft and verify | Explanations and possible fixes for authentication, account state and language selection. | The implementation was reviewed by the feature owner and team members. | Authentication repository, provider and entry-screen tests. |
| `lib/features/profile/` (profile, settings) | Molalign | 3 — Draft and verify | Explanations and possible fixes for profile editing and settings behavior. | Suggestions were reviewed against the shared in-memory state. | Profile, settings and app-settings tests; Flutter analysis. |
| `lib/features/favorites/`, `lib/features/report/`, `lib/core/localization/` | Natnael | 3 — Draft and verify | Explanations and possible fixes for favourites, reporting/moderation, localization and Material-library compatibility. | The implementation was reviewed by the feature owner. | Repository, presentation, localization and widget tests in the relevant feature directories. |
| `lib/core/` and `lib/core/router/` (project structure, router, shell, guards) | Lelisa | 3 — Draft and verify | Explanations and possible fixes for routing, role access, navigation and core organization. | Suggestions were reviewed against the existing GoRouter/Riverpod design; team members reviewed the implementation. | Router guard and bottom-navigation tests; integrated Flutter tests. |


Pull request authorship and review records are listed in `MILESTONE.md`.

## Work completed without AI assistance

The team designed the folder structure, implementation guidelines and scope specification independently. This work established the project organization, implementation scope and shared architectural decisions before feature development.

## Problems found in AI output

Reported issues in AI-assisted output included limited modularization, duplicated logic, unused imports and inconsistent structure. Some suggestions also led to test failures or did not meet requirements. The team reviewed and corrected the affected output.
## Individual declaration

The following table records the individual declarations submitted for Milestone 1.

| Name | I wrote or reviewed and can explain these files | I entered no passwords, keys or personal data into an AI tool (yes / no) | Signature |
|---|---|---|---|
| Lelisa Tesfaye | `lib/core/constants/route_paths.dart`; `lib/core/router/app_router.dart`; `lib/core/router/app_shell.dart`; `lib/core/localization/common_strings.dart`; `lib/features/listings/data/in_memory_listing_repository.dart`; `lib/features/profile/presentation/screens/profile_details_screen.dart` | yes | Lelisa Tesfaye |
| Miruts Gebremeskel | `lib/features/listings/domain/listing.dart`; `lib/features/listings/data/in_memory_listing_repository.dart`; `lib/features/listings/presentation/screens/listings_screen.dart`; `lib/features/listings/presentation/screens/viewing_requests_screen.dart`; `lib/features/authentication/data/in_memory_authentication_repository.dart`; `lib/features/report/presentation/widgets/report_card.dart` | yes | Miruts Gebremeskel |
| Natnael Girmay | `lib/features/favorites/domain/favorite.dart`; `lib/features/favorites/presentation/widgets/favorite_button.dart`; `lib/features/report/data/in_memory_reports_repository.dart`; `lib/core/localization/l10n.dart`; `lib/core/router/app_router.dart`; `lib/features/listings/presentation/screens/listing_detail_screen.dart` | yes | Natnael Girmay |
| Molalign Michael | `lib/features/profile/presentation/screens/profile_details_screen.dart`; `lib/features/profile/data/in_memory_profile_repository.dart`; `lib/features/profile/presentation/screens/account_settings_screen.dart`; `lib/features/profile/presentation/providers/app_settings_provider.dart`; `lib/core/widgets/app_scaffold.dart`; `lib/core/router/app_shell.dart` | yes | Molalign Michael |
| Lammi Abraham | `lib/features/authentication/domain/user_profile.dart`; `lib/features/authentication/data/in_memory_authentication_repository.dart`; `lib/features/authentication/presentation/providers/authentication_providers.dart`; `lib/features/authentication/presentation/screens/registration_screen.dart`; `lib/core/router/app_router.dart`; `lib/features/listings/presentation/screens/listing_form_screen.dart` | yes | Lammi Abraham |


---

# AI usage disclosure: Kiray Bet, Milestone 2

## Tools used

| Tool | Used for |
|---|---|
| Claude (Anthropic) | Initial drafts for Milestone 2 pull requests, including code, tests and documentation. |

Milestone 2 used the same AI-use level as Milestone 1: **3 — Draft and
verify**.

## AI-assisted work by pull request

| PR | Files / scope | Assigned contributor |
|---|---|---|
| PR-01 | `MILESTONE.md`, `pubspec.yaml`, bootstrap and core configuration | Natnael |
| PR-02 | Asynchronous favourites and reports contracts, providers and tests | Natnael |
| PR-03 | Shared async state widgets, strings and screen updates | Natnael |
| PR-04 | Listing photo, listing card, details screen and theme | Natnael |
| PR-05 | Key-value storage, settings repository and providers | Lammi |
| PR-06 | Async authentication contract, login and registration | Lammi |
| PR-07 | Accessibility changes, manifest and checklists | Lammi |
| PR-08 | Drift database schema and connection | Molalign |
| PR-09 | Drift favourites and listing cache | Molalign |
| PR-10 | Listing drafts and form autosave | Molalign |
| PR-11 | REST service and tests | Miruts |
| PR-12 | Area-statistics REST client, DTO and card | Miruts |
| PR-13 | Firebase startup, Firestore listings and cached repository | Miruts |
| PR-14 | Firestore viewing requests | Miruts |
| PR-15 | Firebase Authentication, profiles and `users` rules | Lelisa |
| PR-16 | Favourites mirror, Firestore reports and security rules | Lelisa |
| PR-17 | Flow tests, README, milestone report and checklists | Lelisa |

The initial drafts were reviewed, executed, adapted and tested by the team.
The project test suite passed 396 tests, and Flutter analysis completed
without issues. Pull request scopes and assigned contributors are listed
above; overall validation is summarized in `MILESTONE.md`.

## Problems found in AI output

Reported issues included limited modularization, duplicated logic, unused
imports, inconsistent structure, test failures and missed requirements. The
affected output was reviewed and corrected.

## Contributor file areas

The following file areas and contributor responsibilities are listed for
Milestone 2.

| Contributor | Documented files |
|---|---|
| Natnael Girmay | `lib/bootstrap.dart`; `lib/core/config/app_config.dart`; `lib/core/localization/state_strings.dart`; `lib/core/state/served_from_cache_provider.dart`; `lib/core/theme/app_theme.dart`; `lib/core/widgets/async_value_view.dart`; `lib/core/widgets/listing_photo.dart`; `lib/core/widgets/offline_banner.dart`; `lib/features/favorites/data/in_memory_favorites_repository.dart`; `lib/features/favorites/domain/favorites_repository.dart`; `lib/features/favorites/presentation/favorites_strings.dart`; `lib/features/favorites/presentation/providers/favorites_providers.dart`; `lib/features/favorites/presentation/screens/favorites_screen.dart`; `lib/features/favorites/presentation/widgets/favorite_button.dart`; `lib/features/listings/presentation/listing_strings.dart`; `lib/features/listings/presentation/screens/listing_detail_screen.dart`; `lib/features/listings/presentation/screens/listing_form_screen.dart`; `lib/features/listings/presentation/screens/listing_map_screen.dart`; `lib/features/listings/presentation/screens/listings_screen.dart`; `lib/features/listings/presentation/screens/viewing_requests_screen.dart`; `lib/features/listings/presentation/widgets/listing_card.dart`; `lib/features/profile/presentation/screens/my_listings_screen.dart`; `lib/features/report/data/in_memory_reports_repository.dart`; `lib/features/report/domain/reports_repository.dart`; `lib/features/report/presentation/moderation_strings.dart`; `lib/features/report/presentation/providers/reports_providers.dart`; `lib/features/report/presentation/screens/moderation_screen.dart`; `lib/features/report/presentation/screens/report_scam_screen.dart`; `lib/features/report/presentation/widgets/report_card.dart`; `lib/main.dart` |
| Lammi Abraham | `lib/bootstrap.dart`; `lib/core/localization/a11y_strings.dart`; `lib/core/storage/in_memory_key_value_store.dart`; `lib/core/storage/key_value_store.dart`; `lib/core/storage/shared_preferences_key_value_store.dart`; `lib/core/storage/storage_providers.dart`; `lib/core/widgets/section_title.dart`; `lib/features/authentication/data/in_memory_authentication_repository.dart`; `lib/features/authentication/domain/authentication_repository.dart`; `lib/features/authentication/presentation/authentication_strings.dart`; `lib/features/authentication/presentation/providers/authentication_providers.dart`; `lib/features/authentication/presentation/providers/selected_language_provider.dart`; `lib/features/authentication/presentation/screens/login_screen.dart`; `lib/features/authentication/presentation/screens/registration_screen.dart`; `lib/features/listings/presentation/providers/listing_providers.dart`; `lib/features/listings/presentation/screens/listing_detail_screen.dart`; `lib/features/listings/presentation/screens/listing_map_screen.dart`; `lib/features/listings/presentation/screens/viewing_requests_screen.dart`; `lib/features/onboarding/data/key_value_onboarding_repository.dart`; `lib/features/onboarding/presentation/providers/onboarding_providers.dart`; `lib/features/profile/data/key_value_settings_repository.dart`; `lib/features/profile/domain/app_settings.dart`; `lib/features/profile/domain/settings_repository.dart`; `lib/features/profile/presentation/providers/app_settings_provider.dart`; `lib/features/profile/presentation/providers/settings_repository_provider.dart`; `lib/features/profile/presentation/screens/account_settings_screen.dart` |
| Molalign Michael | `lib/bootstrap.dart`; `lib/core/database/app_database.dart`; `lib/core/database/database_providers.dart`; `lib/core/database/open_database.dart`; `lib/core/database/open_database_native.dart`; `lib/core/database/open_database_unsupported.dart`; `lib/features/favorites/data/drift_favorites_repository.dart`; `lib/features/favorites/presentation/providers/favorites_providers.dart`; `lib/features/listings/data/drift_listing_draft_repository.dart`; `lib/features/listings/data/drift_listing_local_cache.dart`; `lib/features/listings/data/in_memory_listing_draft_repository.dart`; `lib/features/listings/data/in_memory_listing_local_cache.dart`; `lib/features/listings/domain/listing_draft_repository.dart`; `lib/features/listings/domain/listing_form_draft.dart`; `lib/features/listings/domain/listing_local_cache.dart`; `lib/features/listings/presentation/draft_strings.dart`; `lib/features/listings/presentation/providers/listing_cache_providers.dart`; `lib/features/listings/presentation/providers/listing_draft_providers.dart`; `lib/features/listings/presentation/screens/listing_form_screen.dart` |
| Miruts Gebremeskel | `backend/README.md`; `backend/render.yaml`; `backend/server.js`; `backend/src/app.js`; `backend/src/area-stats.js`; `backend/test/app.test.js`; `lib/bootstrap.dart`; `lib/core/config/app_config.dart`; `lib/core/firebase/firebase_providers.dart`; `lib/core/firebase/firebase_setup.dart`; `lib/core/localization/state_strings.dart`; `lib/features/area_stats/data/area_stat_dto.dart`; `lib/features/area_stats/data/http_area_stats_repository.dart`; `lib/features/area_stats/data/in_memory_area_stats_repository.dart`; `lib/features/area_stats/domain/area_stat.dart`; `lib/features/area_stats/domain/area_stats_exception.dart`; `lib/features/area_stats/domain/area_stats_repository.dart`; `lib/features/area_stats/presentation/area_stats_strings.dart`; `lib/features/area_stats/presentation/providers/area_stats_providers.dart`; `lib/features/area_stats/presentation/widgets/area_average_card.dart`; `lib/features/listings/data/cached_listing_repository.dart`; `lib/features/listings/data/firestore_listing_repository.dart`; `lib/features/listings/data/firestore_viewing_request_repository.dart`; `lib/features/listings/data/listing_firestore_mapper.dart`; `lib/features/listings/data/listing_seeder.dart`; `lib/features/listings/data/viewing_request_firestore_mapper.dart`; `lib/features/listings/presentation/providers/listing_data_providers.dart`; `lib/features/listings/presentation/screens/listing_detail_screen.dart`; `lib/features/listings/presentation/screens/listing_form_screen.dart`; `lib/features/listings/presentation/screens/viewing_requests_screen.dart`; `lib/firebase_options.dart` |
| Lelisa Tesfaye | `lib/bootstrap.dart`; `lib/core/config/app_config.dart`; `lib/features/authentication/data/firebase_authentication_errors.dart`; `lib/features/authentication/data/firebase_authentication_repository.dart`; `lib/features/authentication/data/user_profile_firestore_mapper.dart`; `lib/features/favorites/data/firestore_favorites_remote_data_source.dart`; `lib/features/favorites/data/synced_favorites_repository.dart`; `lib/features/favorites/domain/favorites_remote_data_source.dart`; `lib/features/favorites/presentation/providers/favorites_providers.dart`; `lib/features/listings/data/listing_seeder.dart`; `lib/features/report/data/firestore_reports_repository.dart`; `lib/features/report/data/report_firestore_mapper.dart`; `lib/features/report/presentation/providers/reports_providers.dart`; `test/flows/`; `README.md`; `MILESTONE.md`; `docs/firestore-rules-checks.md` |

## Final integration work disclosure

The final integration work used **Codex (GPT-6), AI-use level 3 — draft,
implement, and verify**. The assistant wrote or changed the following files;
the repository owner remains responsible for reviewing and explaining them.

| File | Change made | How it was checked |
|---|---|---|
| `backend/src/description.js` | Added input validation and a server-side Gemini `generateContent` proxy with safe refusal and error handling. | Backend tests use an injected fake fetch; no real key or live Gemini call was used. |
| `backend/src/app.js` | Added `POST /api/generate-description`, bounded request-body parsing, CORS POST support, and JSON error responses. | Endpoint tests cover success, invalid input, refusal, and missing configuration. |
| `backend/test/app.test.js` | Added endpoint-level HTTP tests using an injected generator. | `cd backend && npm test` passed. |
| `backend/test/description.test.js` | Added Gemini adapter tests using a fake fetch and a non-secret test-only key. | `cd backend && npm test` passed. |
| `lib/features/ai/data/fallback_description_generator.dart` | Added cloud-first generation with local fallback for service failures; refusals remain refusals. | Fallback tests cover remote success, remote failure, and refusal. |
| `lib/features/ai/presentation/providers/ai_description_providers.dart` | Wired the real HTTP generator and local template fallback; closes the HTTP client on provider disposal. | Flutter analyzer and AI/listing-form widget tests passed. |
| `test/features/ai/fallback_description_generator_test.dart` | Added cloud/fallback/refusal unit tests. | Focused Flutter AI tests passed. |
| `backend/README.md` | Documented the endpoint and Render environment variable setup without a key value. | Reviewed against the backend implementation. |
| `README.md` | Updated TA setup, feature list, architecture, and linked real app screenshots for tenant, owner, and admin flows; personal contact values and report identifiers are covered in documentation copies. | Commands and image paths checked against project configuration. |
| `MILESTONE.md` | Added a dated current-status snapshot and marked old test results as historical. | Claims cross-checked against the current source and known command output. |
| `PRIVACY.md` | Added a data-safety table for local, Firebase, REST, and consent-gated Gemini data flows. | Cross-checked against providers and backend behavior. |
| `DECISIONS.md` | Recorded implementation decisions and their reasons. | Cross-checked against current app wiring. |
| `USER_TEST.md` | Recorded team-reported exploratory actions, findings, and fixes with unrecorded participant details made explicit. | Derived from the user's reports; not represented as a controlled usability study. |
| `.github/workflows/ci.yml` | Changed the emulator image to API 35 `google_apis` / `x86_64`. | `git diff --check` passed; a new GitHub Actions run is still required. |
| `presentation.html` | Created a browser-ready overview deck from repository facts and real tenant, owner, and admin app screenshots. | Links and claims checked against the repository. |

### One issue found and corrected

The CI formatting check reported that
`lib/features/ai/presentation/providers/ai_description_providers.dart` would be
changed by `dart format`. The file was formatted with Dart from Flutter
3.47.7; the repository-wide format check then reported 250 files and zero
changes.
