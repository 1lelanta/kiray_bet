# Kiray Bet — implementation decisions

## 1. Keep screens behind repository interfaces

**Decision:** Flutter screens read and write through Riverpod providers and
repository contracts. Firebase, Drift, HTTP, SharedPreferences, and in-memory
implementations are selected in providers and `bootstrap.dart`.

**Reason:** The same app flows can run with production services, development
emulators, or fakes in tests without putting storage and network details in
widgets.

## 2. Use Drift for durable local data and SharedPreferences for small settings

**Decision:** Store cached listings, favourites, and form drafts in Drift;
store simple preferences such as language, theme, and onboarding state in
SharedPreferences.

**Reason:** Listings and user-created records need structured queries and
restart persistence. Small key/value preferences do not need a relational
schema.

## 3. Separate development and production Android flavours

**Decision:** Development uses its own Android application ID, local REST
service, and Firebase Auth/Firestore emulators. Production uses the production
application ID, real Firebase, and a required HTTPS REST base URL.

**Reason:** Development testing should not write into production services, and
production builds must not silently fall back to localhost or emulator hosts.

## 4. Keep the Gemini key on the backend and ask before sending listing details

**Decision:** The app sends description inputs only after the consent prompt.
The Node backend holds `GEMINI_API_KEY`, validates the request, and proxies it
to Gemini. The local description template remains available when the service
fails. A Gemini refusal is not bypassed by the fallback.

**Reason:** A key embedded in a mobile binary can be copied. The form details
are personal user-entered content, so the app asks before sending them off the
device. Local fallback keeps drafting available during network or service
outages.

## 5. Preserve manual map selection when GPS cannot be used

**Decision:** The map supports choosing a point directly and filtering by
sub-city, alongside the permission-gated “Near me” action.

**Reason:** Tenants should still be able to search an area when permission is
denied or device location services are unavailable.
