# Privacy notes

Status values: **Pass**, **Partly**, **Not implemented**, or **N/A**.

## What the app handles

| Data | Where it is stored | Purpose |
|---|---|---|
| Name, email address, phone number | Firebase Authentication and `users/{uid}` in Cloud Firestore | Account, contacting owners and tenants |
| Password | Firebase Authentication only (the app never stores it) | Sign in |
| Role (tenant, owner, admin), preferred language | `users/{uid}` in Cloud Firestore | Role-based screens, language |
| Listings: title, description, rent, address, coordinates, photo references | Cloud Firestore, cached on the device (Drift) | Browsing and offline reading |
| Favourites | Device (Drift), mirrored to Cloud Firestore | Saved listings, offline access |
| Viewing requests and reports | Cloud Firestore | Arranging visits, moderation |
| Theme, language, notification preference, last filter, "onboarding seen" | Device (SharedPreferences) | Remember choices |
| Area and bedroom filter values sent to the statistics service | Sent to the REST service; not stored by the app | Average rent in the area |

## Checklist

| Check | Status | Evidence |
|---|---|---|
| The app collects only data it needs | Pass | The list above is complete for Milestone 2. No analytics, advertising or crash-reporting SDK is included. |
| Passwords are never stored or logged by the app | Pass | Sign-in and registration go through Firebase Authentication. The profile document has no password field (`user_profile_firestore_mapper_test.dart`). |
| Data is sent over HTTPS | Partly | Firebase uses HTTPS. The REST service is configured for local emulator access at `http://10.0.2.2:8080`; a production HTTPS endpoint is not configured. |
| Access to data is restricted by rules | Pass | `firestore.rules` is role-based and passed the 24 documented Rules Playground checks. |
| Only permissions that are needed are requested | Pass | The current app requests `INTERNET`. Location and camera features are not included in the current release scope. |
| Users can see and edit their profile | Pass | Profile screen (name, phone). |
| Users can delete their account and data | Not implemented | The app does not currently provide account deletion. |
| Data kept on the device is removed on sign-out | Not implemented | The listing cache is not tied to a user, and favourites remain stored per user on the device after sign-out. |
| A privacy policy is available inside the app and in the store listing | Not implemented | No in-app policy or published store policy URL is recorded. |
| The app does not target children | Pass | Accounts are for tenants and house owners (adults). |
| Third-party services are listed | Pass | Firebase (Authentication, Cloud Firestore) by Google; the group-hosted REST service. |

## Contact

No support email address is recorded in this document.
