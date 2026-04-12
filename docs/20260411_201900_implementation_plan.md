# Implementation Plan — April 11, 2026

## Context
The UI redesign is complete and all screens compile/build cleanly. However, live testing on BlueStacks reveals:
- **Community feed and Crops show "No se pudo cargar"** — Firestore streams return errors (likely missing composite indexes for `orderBy('createdAt')` queries, or empty collections with no seed data run).
- **Login screen** lacks "Remember me" toggle and Google Sign-In button.
- **Profile** needs full wiring to pull live authenticated user data.
- **No version tracking** — every build should increment a version number.

## Architecture Decisions

### 1. Version System
- Bump `pubspec.yaml` from `1.0.0+1` to `0.2.0+2` (pre-release, second build).
- Convention: `major.minor.patch+buildNumber`. Increment `buildNumber` on every APK. Increment `minor` for feature batches.

### 2. Firestore Data Fix (Root Cause)
The Firestore queries use `orderBy('createdAt', descending: true)` which requires Firestore **composite indexes** when combined with collection-level reads. On first deploy, these indexes don't exist automatically.

**Solution:** Deploy `firestore.indexes.json` with the required indexes:
- `posts`: `createdAt` descending
- `products`: `createdAt` descending  
- `crops`: `name` ascending (already simple, shouldn't need index)
- `posts` filtered by `authorId` + `createdAt` descending (for user profile posts)
- `products` filtered by `sellerId` + `createdAt` descending (for user products)

Also add a **Retry** button on error states so users can reload without restarting the app.

### 3. Remember Me
- Add `shared_preferences` dependency.
- On login, if "Remember me" is checked, persist email to local storage.
- On next app launch, pre-fill the email field.
- Firebase Auth already persists the auth session by default (user stays logged in) — the "remember me" specifically saves the email for convenience.

### 4. Google Sign-In
- `google_sign_in` package is already in `pubspec.yaml`.
- `AuthService.signInWithGoogle()` already implemented.
- Just needs the UI button on `LoginScreen` — a white "Continuar con Google" button with Google icon below the login form.

### 5. Profile Wiring
- The `ProfileScreen` already uses `StreamBuilder<UserModel?>` from `ProfileRepository.getUserStream(uid)`.
- The profile screen shows spinner ("No has iniciado sesion") if `AuthService().currentUser?.uid` is null — this is correct behavior for unauthenticated state.
- Need to verify the profile screen loads correctly once authenticated, and that `EditProfileScreen` saves changes back to Firestore.

### 6. Seed Data Execution
- The hidden debug button (transparent `bug_report` icon top-right of login screen) runs `SeedService().seedDemoData()`.
- This populates: 2 users, 2 posts, 1 product, 1 schedule, 1 consultation, 6 crops, 6 pests.
- After seeding, the feeds should populate.
- Alternative: call `SeedService().seedDemoData()` automatically on first login if collections are empty.

## Risk Assessment
- **Firestore indexes**: If indexes aren't deployed via Firebase CLI, queries will fail with `FAILED_PRECONDITION`. The app needs to handle this gracefully (it already does with error states).
- **Google Sign-In on emulator**: May fail on BlueStacks if Google Play Services aren't configured. The app should catch and show an error.
- **shared_preferences on first install**: Returns null — must handle with defaults.

## Build Sequence
1. Fix data layer (indexes + seed + retry)
2. Add version tracking
3. Add "Remember me" + Google Sign-In to login
4. Verify profile end-to-end
5. Run `flutter analyze`
6. Build `0.2.0+2` release APK
