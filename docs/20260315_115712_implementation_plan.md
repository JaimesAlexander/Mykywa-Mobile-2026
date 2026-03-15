# Implementation Plan: Mykywa Mobile to Backend Integration

## Context
The user has developed a mobile frontend architecture (`Mykywa Mobile`) configured for Flutter. The goal is to fully connect this mobile application to an *already structurally existent* web application and backend in Firebase. The finalized deliverable must result in a testable APK equipped with "Rich Aesthetics" referencing the hundreds of visual assets (`Assets/Mykywa Mobile`).

## Proposed Changes

### Phase 1: Firebase Bootstrapping & Configuration
Your Flutter app already contains packages and boilerplate, but needs its FlutterFire CLI connections locked-in.
- **Action**: Run `flutterfire configure` to explicitly bind the Android/iOS bundle IDs to the production Firebase project.
- **Verification**: Ensure `google-services.json` is safely stored in `android/app/` and check initialization inside `main.dart` -> `await Firebase.initializeApp(...)`.

### Phase 2: Structural Data Alignment
We need zero discrepancies between the Web App's Firestore schema and the Mobile App's expectations.
- **Action**: Review your Web App's database structure. In the Flutter App, inspect `lib/models/`. Every data model (User, Post, Product, etc.) must utilize `@JsonSerializable()` to guarantee type-safe transfers.
- **Action**: If Models are updated, we must run:
  > `flutter pub run build_runner build --delete-conflicting-outputs`
- **Action**: Replace any mocking currently inside `lib/repositories/` with actual `FirebaseFirestore.instance.collection(...)` calls.

### Phase 3: Core Features - Backend Mapping
The UI directories map perfectly to your intended feature structure. We will implement streams to populate them:
- `lib/features/auth/`: Transition to real `FirebaseAuth.instance.signInWithCredential()` using `google_sign_in`. Manage state via an `AuthService`.
- `lib/features/community/` & `lib/features/marketplace/`: Feed `StreamBuilder` widgets using your new Repositories to handle real-time pagination, likes, and purchases.
- `lib/features/notifications/` & `lib/features/ai/`: Link explicitly to your deployed Cloud Functions / Genkit implementations using HTTPS callables (`FirebaseFunctions.instance.httpsCallable()`).

### Phase 4: Validating "Rich Aesthetics"
Your global rule mandates "Rich Aesthetics". No generic blue/red UIs. Before wrapping up integration for each screen:
- **Action**: Look at the corresponding UI image within `Assets/Mykywa Mobile`.
- **Action**: Apply modern typography (e.g., Google Fonts like Inter/Poppins), curated custom colors tied to a `ColorScheme.fromSeed(...)`, and micro-animations for user feedback (Hero image transitions natively in Flutter, maybe incorporating `lottie` if animations are defined).

### Phase 5: APK Build Delivery
With backend connections real and the UI polished:
- **Action**: Ensure `/web` platform folders don't trigger unresolved UI build errors. Check `firestore.rules` and `storage.rules` from mobile.
- **Action**: Ensure project compiles without linting errors using `flutter analyze`.
- **Action**: Execute `flutter build apk --release` to generate the fat APK for your team to test.

## User Review Required
> [!IMPORTANT]
> **To proceed with development (since I have only planned so far), please explicitly approve this roadmap.** 
> Questions: 
> 1. Do you have the Firebase project ID available to run the FlutterFire config link?
> 2. Are the assets in `Assets/Mykywa Mobile` named systematically so I can look up specific feature designs (e.g., "Marketplace_Screen_1.png")? 
