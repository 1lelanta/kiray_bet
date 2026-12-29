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
| Launcher icon and splash screen are branded | Not configured | The default Flutter launcher icon is present. |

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
| Release build is signed with a production key | Not configured | `build.gradle.kts` currently uses the debug signing configuration. |
| `flutter build apk --release` succeeds | Pass | The build completed successfully; release signing remains a separate configuration item. |
| Code shrinking and obfuscation | Not configured | Release obfuscation is not enabled. |
| Minimum Android version works with the Firebase plugins | Pass | The configured Android minimum SDK was checked against the Firebase plugin requirements. |

## Configuration

| Check | Status | Evidence |
|---|---|---|
| Network permission is declared for release | Pass | `uses-permission INTERNET` in the main `AndroidManifest.xml`. |
| REST base URL is set for release builds | Pass | The production build command supplies the verified Render HTTPS URL; `AppConfig` rejects missing, HTTP, and local URLs. |
| Firebase configuration targets the group project | Pass | The Android Firebase configuration is included with the project. |
| Firestore rules are deployed | Pass | The rules passed the 24 documented Rules Playground checks and are deployed. |
| No secrets in the repository | Pass | Firebase client configuration is present; private service credentials are not included. |

## Quality

| Check | Status | Evidence |
|---|---|---|
| `flutter analyze --fatal-infos` is clean | Pass | Analysis completed successfully. |
| `flutter test --coverage` passes | Pass | The Flutter test suite passed. |
| Tested on an Android device | Pass | The primary flows were checked on a device. |
| Accessibility and privacy checklists are complete | Not verified | `ACCESSIBILITY.md` and `PRIVACY.md` contain the current review status. |

## Store listing (final submission)

| Check | Status | Evidence |
|---|---|---|
| Short and long description (English and Amharic) | Not configured | Store listing text is not included in the repository. |
| Screenshots | Not configured | Store screenshots are not included in the repository. |
| Privacy policy URL | Not configured | A privacy policy has not been published. |
| Content rating questionnaire | Not configured | The store content rating questionnaire has not been completed. |
