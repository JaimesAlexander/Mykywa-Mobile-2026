# Tasks: Cultivos (Crops) Hub Implementation

## Phase 1: Data Modeling & Backend Prep
- [x] Define the `CropModel` class (fields for title, scientific name, stats, and hero image URLs) with JSON serialization.
- [x] Define the `LibraryCategoryModel` (fields: id, parentId, cropId, title, iconUrl) to support infinite nesting.
- [x] Update `PostModel` and `ProductModel` models to include indexed `cropId` references.
- [x] Create `CropRepository` for handling data fetching and nested category tree resolution.

## Phase 2: Layout Shell & The Header
- [x] Construct the `CropHubScreen` framework using `CustomScrollView` and slivers.
- [x] Implement the `CropHeaderSliver`: Build the layout featuring the crop's dynamic stats, title stack, and hexagonal image placeholder.
- [x] Implement smooth scroll-linked animations (fading the hero image as the user scrolls up).

## Phase 3: The "Biblioteca" (Library Categories)
- [x] Build the primary horizontal category row (e.g., Planta o cultivo, Nutrición, Plagas, Agua).
- [x] Implement the secondary navigation screen/view for the "rabbit hole". When a primary category is tapped, load the sub-category grid.
- [x] Construct the high-fidelity `LibrarySubCategoryGrid` (matching the 4x3 mockup for elements like N, P, K, Ca).
- [x] Apply "Rich Aesthetics" to the category cards: subtle inner shadows, glowing active states, and cached high-res icons.

## Phase 4: Contextual Feed & Tabs
- [x] Implement a sticky `SliverPersistentHeader` containing the `TabBar` (Recientes, Destacados, Comprar).
- [x] Build the `CropPostComposer` UI widget specifically tailored for the crop context.
- [x] Wire up the "Recientes" and "Destacados" `TabBarViews` using `StreamBuilder` and the established `PostCard` widget.
- [x] Wire up the "Comprar" `TabBarView` to query and display relevant marketplace items.

## Phase 5: Polish & Final Integration
- [x] Introduce Hero animations when navigating from the master crops list into the `CropHubScreen`.
- [x] Ensure all nested library navigation handles loading states smoothly with custom shimmer effects.
- [x] Verify tab switching and deep scrolling behave flawlessly without jank.
