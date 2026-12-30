# Kiray Bet

Kiray Bet is a Flutter app for finding and managing rental homes in Addis
Ababa. Tenants browse, filter, favourite and request viewings; owners publish
and manage listings; administrators moderate reports.

Milestone 2 adds local persistence, a REST service for area statistics, and
Firebase Authentication and Cloud Firestore.

## Features

- **Roles:** tenant, owner and administrator, with role-based navigation and route protection.
- **Tenants:** browse, filter and sort, listing details with the **average rent in the area**, favourites that work offline, viewing requests, reporting a listing.
- **Owners:** publish and edit listings (an unfinished form is saved as a draft), update availability, accept or decline viewing requests.
- **Administrators:** review and resolve reports, hide listings.
- **Offline:** listings you opened are kept on the device and shown with an "offline" banner when there is no connection. Settings, language, theme and the last filter survive a restart.
- **Localization:** English and Amharic.

## How the data is stored

| Data | Where | Behind |
|---|---|---|
| Accounts, sign-in | Firebase Authentication | `AuthenticationRepository` |
| Profiles | Cloud Firestore `users/{uid}` | `AuthenticationRepository` |
| Listings | Cloud Firestore `listings`, copy on the device (Drift) | `ListingRepository`, `ListingLocalDataSource` |
| Viewing requests | Cloud Firestore `viewingRequests` | `ViewingRequestRepository` |
| Reports | Cloud Firestore `reports` | `ReportsRepository` |
| Favourites | Drift on the device, mirrored to Cloud Firestore | `FavoritesRepository` |
| Listing drafts | Drift | `ListingDraftRepository` |
| Area statistics | REST service in `backend/` | `AreaStatsRepository` |
| Theme, language, notifications, onboarding, last filter | SharedPreferences | `SettingsRepository`, `OnboardingRepository` |

Every repository has an in-memory implementation. The app uses it when the
real data source is not available (tests, the web build, a project that is not
configured), so the app always starts.

`lib/bootstrap.dart` is the composition root: it opens the data sources and
passes them to the app as provider overrides.

## Requirements

- **Flutter 3.47.7** is the course toolchain. The validation commands below were run with Flutter 3.47.7.
- An emulator, simulator or phone. Use an Android emulator for the REST service (see below).
- **Node 18 or newer** only if you want to run the REST service yourself.
- Internet access: the app talks to the group's Firebase project.

## Run the app

```bash
git clone https://github.com/1lelanta/kiray_bet.git
cd kiray_bet
flutter pub get
flutter run
```

The Android Firebase configuration is included in the repository. Console
access is not required for routine app startup, but sign-in uses the configured
Firebase project. If Firebase is unavailable, the app uses in-memory
implementations for supported repositories (see `docs/firebase-setup.md`).

### Demo accounts

| Role | Email | Password |
|---|---|---|
| Tenant | `tenant@kiray.demo` | `demo123` |
| Owner | `owner@kiray.demo` | `demo123` |
| Admin | `admin@kiray.demo` | `demo123` |

With Firebase the accounts live in the group's Firebase project (created as
described in `docs/firebase-setup.md`). With in-memory data the same three
accounts exist automatically.

### The area statistics service

```bash
cd backend
npm start            # http://localhost:8080
```

On the **Android emulator** the app reaches it at `http://10.0.2.2:8080`,
the default value of `AppConfig.apiBaseUrl`. A phone or hosted service requires
`API_BASE_URL` to be set to the actual service endpoint using a Dart define.

When the service is unavailable, the area card on Listing details displays an
error and a retry action. Other features use their configured data sources.
See `backend/README.md`.

### Debug Firestore seeding

Debug seeding is available for a new, empty Firebase project. It requires
`SEED_FIRESTORE=true` and `SEED_OWNER_ID` set to the Firebase Auth UID of the
owner account. The UID is specific to the configured project.

## Validation commands

```bash
flutter pub get
find lib test -name '*.dart' ! -name '*.g.dart' ! -name '*.freezed.dart' -print0 | xargs -0 dart format --output=none --set-exit-if-changed
flutter analyze --fatal-infos
flutter test --coverage
flutter test integration_test/app_test.dart --flavor development --dart-define=FLAVOUR=development
cd backend && npm test
cd ../rules_test && npm ci && npm test
cd .. && flutter build apk --release --flavor production --dart-define=FLAVOUR=production --dart-define=API_BASE_URL=https://kiray-bet-vtb7.onrender.com
```

- Drift tests use the SQLite library on the host. Linux requires `libsqlite3-dev` (available through `sudo apt install libsqlite3-dev`); Windows requires `sqlite3.dll` on `PATH`; macOS includes the library.
- Generated files (`*.g.dart`, `*.freezed.dart`) are committed. Model or database-table changes use `dart run build_runner build --delete-conflicting-outputs`.
- Firestore Reports `get` and `list` rules have automated emulator tests in `rules_test/`; remaining rule cases are in `docs/firestore-rules-checks.md`.

## Project structure

```text
lib/
├── bootstrap.dart          # composition root: opens the data sources
├── app.dart, main.dart
├── core/
│   ├── config/             # AppConfig (REST base URL, seeding switches)
│   ├── database/           # Drift database and its connection
│   ├── firebase/           # Firebase start-up and providers
│   ├── state/              # shared flags (offline cache)
│   ├── router/, theme/, localization/, formatters/, validation/
│   └── widgets/            # AsyncValueView, OfflineBanner, ...
└── features/
    ├── authentication/  area_stats/  favorites/  listings/
    ├── onboarding/      profile/     report/
    └── feature directories contain domain/, data/ and presentation/ layers
backend/                    # REST service (Node, no dependencies)
firestore.rules             # security rules
test/                       # unit, widget, accessibility and flow tests
docs/                       # Firebase setup and Firestore rules checks
```

Each feature has `domain/` (models and repository contracts), `data/`
(implementations) and `presentation/` (providers and screens).

## Documents

| File | Content |
|---|---|
| `MILESTONE.md` | Milestone 1 and Milestone 2 report |
| `AI_USAGE.md` | How AI tools were used |
| `RELEASE.md`, `PRIVACY.md`, `ACCESSIBILITY.md` | Release, privacy and accessibility status |
| `docs/firebase-setup.md` | Creating and connecting the Firebase project |
| `docs/firestore-rules-checks.md` | The 24 checks for the security rules |

## Limitations

- Live GPS and real camera/gallery uploads are not implemented. AI listing descriptions use a consent-gated generator with preview and explicit apply. Listing photos remain placeholders.
- A favourite removed while offline comes back at the next sync.
- A user who opens the app offline with no cached profile appears signed out until the connection returns.
- Notification settings do not deliver notifications.
- Drift persistence runs on Android, iOS and desktop; the web build uses in-memory data.

## Troubleshooting

| Problem | What to do |
|---|---|
| `flutter pub get` says the Dart SDK is too old | Use Flutter 3.47.7; check `environment: sdk:` in `pubspec.yaml` |
| The app logs `Firebase is not available` | Firebase native configuration may be absent or invalid; setup details are in `docs/firebase-setup.md`. |
| The area card shows an error | The REST service may be unavailable or `API_BASE_URL` may not point to the service. |
| Sign-in cannot reach the server | The device or emulator may not have network access. |
| Listings are empty in a new Firebase project | Debug seeding requires `SEED_FIRESTORE=true` and the owner account UID in `SEED_OWNER_ID`. |
