# Release checklist

This checklist records the current release configuration and verification
status.

Status values: **Pass**, **Not configured**, **Not verified**, or **N/A**.

## Identity

| Check | Status | Evidence |
|---|---|---|
| Application ID is final | Pass | `com.kiraybet.kiray_bet` (`android/app/build.gradle.kts`). Changing it later also means a new Firebase app registration. |
| Display name is correct | Pass | Android label and iOS display name are "Kiray Bet". |
| Version and build number are set | Pass | `1.0.0+1` in `pubspec.yaml`. |
| Launcher icon and splash screen are branded | Pass | Branded Android launcher and splash assets are checked in under `android/app/src/main/res`. |

## Build

Android flavor commands:

```bash
~/flutter-3.47.7/bin/flutter build apk --debug --flavor development --dart-define=FLAVOUR=development
~/flutter-3.47.7/bin/flutter build apk --debug --flavor production --dart-define=FLAVOUR=production --dart-define=API_BASE_URL=https://kiray-bet-vtb7.onrender.com
~/flutter-3.47.7/bin/flutter build apk --release --flavor production --dart-define=FLAVOUR=production --dart-define=API_BASE_URL=https://kiray-bet-vtb7.onrender.com
```

Production builds require an HTTPS `API_BASE_URL`; there is no production
default, and local hosts are rejected by `AppConfig`.

| Check | Status | Evidence |
|---|---|---|
| Release build is signed with a production key | Pass | Flutter 3.47.7 built the production APK using the validated local key configuration. The signing file is ignored by Git. |
| Production release APK builds | Pass | `app-production-release.apk` built with the command above (71.5 MB). |
| Code shrinking and obfuscation | Not configured | Release obfuscation is not enabled. |
| Minimum Android version works with the Firebase plugins | Pass | The configured Android minimum SDK was checked against the Firebase plugin requirements. |

## Configuration

| Check | Status | Evidence |
|---|---|---|
| Network permission is declared for release | Pass | `uses-permission INTERNET` in the main `AndroidManifest.xml`. |
| REST base URL is set for release builds | Pass | The production build command supplies the verified Render HTTPS URL; `AppConfig` rejects missing, HTTP, and local URLs. |
| Firebase configuration targets the group project | Pass | The Android Firebase configuration is included with the project. |
| Firestore rules are checked in the emulator | Pass | `cd rules_test && npm test` passed both Reports `get` and `list` tests. Remaining rule cases are in the manual checklist. |
| No secrets in the repository | Pass | Firebase client configuration is present; private service credentials are not included. |

## Quality

| Check | Status | Evidence |
|---|---|---|
| `flutter analyze --fatal-infos` is clean | Pass | Flutter 3.47.7 completed with no issues. |
| `flutter test --coverage` passes | Pass | 527 tests passed; line coverage is 90.0% excluding generated files. |
| Development integration test passes | Pass | Flutter 3.47.7 completed browse, detail, compare, create/edit and restart persistence on the development flavor. |
| Backend tests pass | Pass | `cd backend && npm test` completed 13 tests. |
| Accessibility and privacy checklists are complete | Not verified | `ACCESSIBILITY.md` and `PRIVACY.md` contain the current review status. |

## Store listing (final submission)

| Check | Status | Evidence |
|---|---|---|
| Short and long description (English and Amharic) | Not configured | Store listing text is not included in the repository. |
| Screenshots | Not configured | Store screenshots are not included in the repository. |
| Privacy policy URL | Not configured | A privacy policy has not been published. |
| Content rating questionnaire | Not configured | The store content rating questionnaire has not been completed. |
