# Comprehensive Restructuring and Fix Plan: UI Overhaul & Data Fetching

## Current Situation Analysis
Based on the visual comparison between the current application state (BlueStacks screenshots) and the target designs (PNG files), as well as an examination of the source code, there are two major issues:

1. **Severe UI Divergence**: The current implementation of `CommunityScreen`, `CropScreen`, `ProfileScreen`, and `MarketplaceScreen` uses generic Material scaffoldings (standard `AppBar`, basic list/grid layouts) that completely fail to meet the required "Rich Aesthetics" defined in the provided Adobe XD/PNG mockups. The mockups dictate custom headers, floating search elements, specific card styling, horizontal scroll areas, and a deeply customized menu layout.
2. **Data Fetching Failures**: 
   - **Muro (Community) & Marketplace ("No se pudo cargar")**: The `StreamBuilder` encounters errors (`snapshot.hasError`). Given the current Firestore rules (`allow read: if true`), this is likely caused by a missing Firebase Composite Index, a network restriction on the emulator, or severely malformed data lacking the `.orderBy('createdAt')` fields.
   - **Cultivos ("No hay cultivos aún")**: Returns an empty state. The database likely possesses no `crops` collection or the user lacks privileges to see them if rules were updated recently.
   - **Perfil (Infinite Spinner)**: The `getUserStream(uid)` finds no corresponding document internally causing an infinite `ConnectionState.waiting` or `user == null` state. This means the registration flow isn't properly initializing user profile documents in Firestore.

## Action Plan

### Stage 1: Data Connectivity and Seeding (Fixing the Empty Screens)
1. **Investigate Database**: Determine if the `posts`, `crops`, `users`, and `products` collections actually contain data.
2. **Fix Profile Creation**: Update `AuthService` registration to explicitly create the `/users/{uid}` document with default fields to prevent the infinite spinner in the Profile view.
3. **Handle Missing Data Gracefully**: Modify the `fromFirestore` converters to handle missing fields (like `createdAt`) which might be causing silent streaming crashes. Ensure default fallback values exist.

### Stage 2: UI Overhaul to Match PNG Mockups
1. **Muro (Community)**
   *   *Remove* the generic AppBar.
   *   *Implement* the custom top area showing the user profile picture, welcome text, and the specialized input box ("¿Qué estás pensando?") as a floating or card-based element per `Muro - 1.png`.
   *   *Implement* story/status headers if they exist in the mockup.
   *   *Restyle* post cards to have full-width rich imagery, proper padding, and the exact iconography specified.
2. **Cultivos (Crops)**
   *   *Implement* the specific search & filter pill layout at the top.
   *   *Restyle* the grid items to match the precise card shadow, image aspect ratio, typography, and corner radius specified in `cultivo.png`.
3. **Perfil (User Profile)**
   *   Replace generic list tiles and tabs with the dynamic header structure seen in `Perfil del usuario - Vista usuario.png`.
   *   Implement the hexagonal or specific avatar styling, stats layout, and customized action buttons.
4. **Main Menu / Navigation**
   *   *Discard* the standard Material BottomNavigationBar.
   *   *Implement* a custom floating or highly styled nav bar to match the `Menú - 2.png` design, honoring the specific active/inactive icon colors and shapes.

## Execution Task
With your approval on this plan, the next step is to sequentially go screen by screen: first fixing the data stream layer so it actually outputs data, and then rewriting the Widget trees to perfectly mirror the PNG mockups.
