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
| AI description inputs (sub-city, neighbourhood, rent, bedrooms, bathrooms, amenities) | Sent to the Kiray Bet backend and then Gemini only after explicit consent; not stored by the app or this backend | Draft a rental description |

## Data-safety table

| Data | Collection/use | Sent to or stored in | Safety and retention notes |
|---|---|---|---|
| Email, name, phone, role | Account creation, sign-in and profile | Firebase Authentication and the user's Firestore profile | Firebase access is controlled by the app's authentication and Firestore rules. The app does not store the account password. |
| Listing text, rent, address, coordinates and photo references | Listing creation, editing and browsing | Firestore; a local Drift cache; picked image files stay in app-local storage | Listing records are protected by Firestore rules. Local cache and picked files are not currently cleared on sign-out. |
| Favourites, drafts, viewing requests and reports | Save, arrange, or moderate listings | Drift and/or Firestore, according to the feature repository | The app uses repository access controls and Firestore rules. Account deletion and full local-data removal are not implemented. |
| Current device location | Only after the user chooses a location action and grants OS permission | Used in the map or listing form; coordinates are saved only when the user saves a listing | No background-location permission is requested. The user can choose a map point or enter coordinates manually. |
| Description form details | Only after the user accepts the consent dialog | Kiray Bet REST backend, then Google's Gemini API | The backend does not persist the request. The app does not send account identity as part of the description request. Gemini-side handling follows Google's API terms; this repository cannot verify provider retention. If the request fails, the local template uses the same input on-device. |
| Area-statistics filters | When opening or filtering area statistics | Kiray Bet REST backend | The service returns statistics and does not persist filter requests in app code. |
| Map tile requests | While viewing the map | OpenStreetMap tile service | Tile requests may reveal network metadata such as IP address to the tile provider. Attribution is displayed on the map. |

## Android permissions

The Android manifest declares these permissions:

| Permission | Purpose |
|---|---|
| `INTERNET` | Connect to Firebase, the REST service, and online map tiles. |
| `CAMERA` | Capture photos for property listings. |
| `ACCESS_FINE_LOCATION` | Obtain precise device location for listing coordinates and map navigation. |
| `ACCESS_COARSE_LOCATION` | Obtain approximate device location when precise location is unavailable or not granted. |

Location is used while the user interacts with the app. The app does not require background location access.

## Checklist

| Check | Status | Evidence |
|---|---|---|
| The app collects only data it needs | Pass | The list above is complete for Milestone 2. No analytics, advertising or crash-reporting SDK is included. |
| Passwords are never stored or logged by the app | Pass | Sign-in and registration go through Firebase Authentication. The profile document has no password field (`user_profile_firestore_mapper_test.dart`). |
| Data is sent over HTTPS | Partly | Production `API_BASE_URL` requires HTTPS; development intentionally uses local emulator/REST HTTP. The live Gemini proxy has not yet been verified after deployment. |
| Access to data is restricted by rules | Pass | `firestore.rules` is role-based and passed the 24 documented Rules Playground checks. |
| Only permissions that are needed are declared | Pass | The Android manifest declares internet, camera, and foreground location permissions for the app's network, photo, and location features. |
| Users can see and edit their profile | Pass | Profile screen (name, phone). |
| Users can delete their account and data | Not implemented | The app does not currently provide account deletion. |
| Data kept on the device is removed on sign-out | Not implemented | The listing cache is not tied to a user, and favourites remain stored per user on the device after sign-out. |
| A privacy policy is available inside the app and in the store listing | Not implemented | No in-app policy or published store policy URL is recorded. |
| The app does not target children | Pass | Accounts are for tenants and house owners (adults). |
| Third-party services are listed | Pass | Firebase Authentication and Cloud Firestore by Google; Gemini API by Google through the Kiray Bet backend; OpenStreetMap tiles. |

## Contact

No support email address is recorded in this document.
