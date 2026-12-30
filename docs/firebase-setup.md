# Firebase setup for the group project

One person creates the project; everybody else is added as an editor.
Everything below works on the free Spark plan. 

## 1. Create the project

1. Firebase console → *Add project* (turn Google Analytics off).
2. *Build → Authentication → Get started → Sign-in method → Email/Password → Enable*.
3. *Build → Firestore Database → Create database* → production mode, any region.
4. *Project settings → Users and permissions*: add the other members as **Editor**.

## 2. Connect the app

```bash
npm install -g firebase-tools
dart pub global activate flutterfire_cli
firebase login
flutterfire configure --project=<your-firebase-project-id>
```

The app initializes Firebase from the native platform configuration. Commit
the generated Android `google-services.json` and iOS `GoogleService-Info.plist`
files; they identify the Firebase project and are not admin credentials. The
Android Google Services Gradle plugin is already configured. Until a native
Firebase configuration is present, the app logs the initialization error and
continues with the in-memory authentication demo. Firebase is not wired for
web yet.

The production Android config is the registered `com.kiraybet.kiray_bet` app.
The development flavor uses the same project metadata with its `.dev` package
identity and connects Auth and Firestore to local emulators; do not point the
development flavor at production services.

## 3. Publish the rules

```bash
firebase deploy --only firestore:rules --project=<your-firebase-project-id>
```

The rules in `firestore.rules` are part of the app. Deploy them again every
time the file changes.

## 4. Create the demo accounts

Without Firebase configuration, the app uses the seeded in-memory demo
accounts. With Firebase configured, create the tenant and owner accounts once
through the app's *Create account* screen. The admin must be created by hand:

| Account | How |
|---|---|
| Tenant | Create through the app or Auth emulator. |
| Owner | Create through the app or Auth emulator. |
| Admin | An authorized Firebase operator provisions this account. |

**Admin account (by hand):**

1. *Authentication → Users → Add user*: create the admin account using credentials supplied privately by the authorized project owner. Copy the *User UID*.
2. *Firestore → Start collection* `users` → document ID = that UID, with the fields
   `name` (string) `Demo Admin`, `email` (string) `admin@kiray.demo`,
   `phone` (string) `+251900000003`, `role` (string) `admin`,
   `preferredLanguage` (string) `en`, `createdAt` (timestamp) now.

The console is not limited by the security rules, which is why an admin can be
created there but not from the app.

## 5. Check it

- Sign in as the tenant, close the app completely and open it again: you are
  still signed in (the session is restored at start-up).
- Switch the phone to airplane mode and try to sign in: the app says it could
  not reach the server.
- In *Firestore*, the `users` document of the tenant has no password field.

## Good to know

- A user who is signed in but opens the app without a connection and without a
  cached profile is shown as signed out until the connection is back.
- The current Firestore rules include role-aware checks for the app's
  collections and have emulator tests under `rules_test/`. Review rule changes
  and run those tests before deployment; prototype rules are not a substitute
  for a production security review.
- Test rule changes in the Firebase console's *Rules playground* before
  deployment.
