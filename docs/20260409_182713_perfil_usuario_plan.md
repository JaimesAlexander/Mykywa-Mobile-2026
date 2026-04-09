# Implementation Plan: User Profiles

## 1. Data Layer (`lib/models/`)
-   **`UserModel` Verification & Update:**
    -   Ensure `UserModel` encompasses all fields displayed in the designs (e.g., bio, location, followersCount, followingCount, isVerified, profileImageUrl, coverImageUrl).
    -   **Constraint:** Must use `json_annotation` and `json_serializable`.
    -   **Action:** Run `flutter pub run build_runner build --delete-conflicting-outputs` after any modifications to the model.

## 2. Data Access Layer (`lib/repositories/`)
-   **Repository Implementation (`UserRepository` or `ProfileRepository`):**
    -   Implement `Stream<UserModel> getUserStream(String uid)`: For real-time updates of profile stats (followers, following) ensuring `StreamBuilder` can be used in the UI.
    -   Implement interaction logic: `Future<void> followUser(String targetUid)` / `unfollowUser(String targetUid)`.
    -   Implement current user edits: `Future<void> updateProfile(...)`.
    -   **Constraint:** Absolutely NO Firestore DB logic or references inside UI widgets.

## 3. UI Layer & Architecture (`lib/features/profile/`)
-   **Core Reusable Widgets (`lib/features/profile/presentation/widgets/`):**
    -   `ProfileHeaderWidget`: Manages the Avatar, Cover Photo, Bio, and Display Name.
    -   `ProfileStatsWidget`: Standardized layout for counts (Followers, Following, Posts) matching the designated typography.
    -   `ProfileActionsWidget`:
        -   Condition A (Current User): Renders "Edit Profile", "Share Profile" etc.
        -   Condition B (Other User): Renders "Follow/Unfollow", "Message" buttons.
-   **Target Screens (`lib/features/profile/presentation/pages/`):**
    -   `UserProfileScreen` (Current User view).
    -   `OtherUserProfileScreen` (Other User view).

## 4. Rich Aesthetics & Styling Requirements (CRITICAL)
Based on the project's Global Rules, the coding agent MUST execute the following visually extracted features:
-   **Typography:** Do NOT use default fonts. Extract font weights and specific hierarchies straight from the provided `.png` references (e.g., bold for stats, regular but distinct weight for bio). Use the project's custom text theme.
-   **Colors & Gradients:** Extract exact HEX codes or required gradients directly from the mockup images. Do NOT fall back on generic `Colors.grey` or `Colors.blue`. Use dynamic `ColorScheme` where applicable, but override to achieve exact brand parity.
-   **Motion & Feedback:**
    -   Apply `Hero` animations for profile picture transitions if navigated from another screen.
    -   Incorporate visual feedback (splash, scale) on action buttons like "Follow".
    -   Implement smooth scrolling such as `SliverAppBar` / sticky headers if the design implies a scrollable integrated area beneath the profile header.
