# Task Checklist: User Profiles

> **Critical Note to Coding Agent (Claude Code):** Do not proceed with coding until you have visually analyzed the PNG assets provided in `20260409_182713_perfil_usuario_walkthrough.md`. Use your vision tools/context to read those specific paths.

## Phase 1: Visual Analysis & Architecture Scaffold
- [x] **Analyze Assets:** Process the 12 provided image paths visually to extract the exact color harmony, typography sizes/weights, iconography styles, and layout dimensions.
- [x] **Verify `UserModel`:** Check `lib/models/` for existing `UserModel`. Expand it with required fields (bio, followers, stats, cover URL, etc.) using `json_serializable`.
- [x] **Build Models:** Execute `flutter pub run build_runner build --delete-conflicting-outputs` in the terminal to generate necessary model files.
- [x] **Scaffold Repositories:** Ensure data-access layer files exist (e.g. `ProfileRepository`) in `lib/repositories/` containing `Stream` methods for real-time Firebase profile data.

## Phase 2: Shared UI Components
- [x] **Create `ProfileHeaderWidget`:** Implement the cover image and avatar layout. Apply appropriate border-radius, strokes, and box-shadows exactly as shown in the designs.
- [x] **Create `ProfileStatsWidget`:** Implement the metrics row, meticulously applying the specific typography scale and spacing observed in the assets.
- [x] **Create `ProfileActionButton`:** Implement a reusable, highly-styled button component that supports different variants (Primary for 'Follow', Secondary for 'Edit'). Ensure touch feedback and accurate corner radiuses are present.

## Phase 3: Screen Assembly
- [x] **Build `OtherUserProfileScreen`:** Assemble the shared components. Connect UI to the `StreamBuilder` mapped from the Repository to fetch the target user's data. Implement 'Follow' status logic and dynamic button states.
- [x] **Build `UserProfileScreen` (Current User):** Assemble the shared components for the authenticated user, hooking up edit profile flows and personal stats.
- [x] **Implement Sub-Views (Content Tabs/Grid):** Add the lower section of the profile screen, aligning flawlessly with the tabbed layouts or content grids shown in the specific design mockups.

## Phase 4: Review against Global Rules
- [x] **Strict "Rich Aesthetics" Check:** Ensure ABSOLUTELY NO default Flutter styling remains. Double-check all hex codes, gradients, paddings, and font families against the source images.
- [x] **Architecture Check:** Confirm 0 Firestore calls or database logic exist inside the presentation / UI layer.
