# Kiray Bet — Privacy Notes (Milestone 2 First Pass)

Status key: **Pass** | **In progress** | **Not yet**

Note: This first-pass document describes both currently active storage and planned Milestone 2 backends. Lelisa refreshes the statuses in PR-17 after all data-source PRs are merged.

## Data Collected and Where It Lives

| Data category | Purpose | Storage / Service | Status |
|---|---|---|---|
| Account credentials (email, password) | Sign in and register users | Firebase Auth when configured; otherwise in-memory demo | **In progress** |
| User profile (`name`, `phone`, `role`, `preferredLanguage`) | Account display, editing, and role-based access | Cloud Firestore `users/{uid}` when configured; otherwise in-memory demo | **In progress** |
| Rental listings & viewing requests | Browse, post, edit, and request property viewings | Cloud Firestore (planned PR-13, PR-14) with Drift read cache (planned PR-08, PR-09) | **Not yet** |
| Favourites | Saved listings per signed-in user | Local Drift SQLite database (planned PR-09) mirrored best-effort to Firestore (planned PR-16) | **Not yet** |
| Unfinished listing drafts | Resume incomplete listing forms after restart | Local Drift SQLite database on the device only (planned PR-10) | **Not yet** |
| Reports & moderation records | Flag scam or inaccurate listings for admin review | Cloud Firestore (planned PR-16; currently in-memory fake) | **In progress** |
| App preferences (theme, notifications, language, onboarding-seen, last filter) | Restore user experience across app restarts | Local `SharedPreferences` on the device (PR-05) | **Pass** |
| Area average rent query (`subCity`, `neighbourhood`, `bedrooms`) | Display average rent estimates on listing details | Kiray Bet REST API (`GET /api/area-stats`) — no personal user identifiers sent (planned PR-11, PR-12) | **Not yet** |

## Data Minimization & User Controls

- [ ] **Pass** — No GPS coordinates are read from the device in Milestone 2 ("Near me" is disabled).
- [ ] **Pass** — No camera, gallery, or photo upload permissions are requested in Milestone 2.
- [ ] **Pass** — Area statistics REST requests send only listing location parameters (`subCity`, `neighbourhood`, `bedrooms`), never user IDs, emails, or phone numbers.
- [ ] **Pass** — Admin accounts cannot self-register from the public registration screen.
- [ ] **In progress** — Users can update their own name and phone number from Profile (`ProfileDetailsScreen`) and sign out from Settings; Firebase persistence requires platform configuration.
- [ ] **Not yet** — Final Firestore security rules enforce per-user access to favourites, viewing requests, owner-only listing edits, and admin-only report resolution (PR-16).
- [ ] **Not yet** — Account deletion / data-export instructions documented for final submission.

## Local Storage Notes

- **`SharedPreferences` (active, PR-05):** Stores non-sensitive UI preferences only (`settings.theme_preference`, `settings.notifications_enabled`, `settings.language_code`, `settings.last_filter`, `onboarding.has_seen`). No passwords or tokens are stored here.
- **Drift SQLite (planned, PR-08 to PR-10):** Will store cached public listings, per-user favourite IDs, and local listing drafts on the device. Drafts are cleared on publish or discard.
