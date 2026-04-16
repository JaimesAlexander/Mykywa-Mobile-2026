# Cultivos (Crops) Hub Enhancement — Summary

**Date:** April 16, 2026
**Branch:** `april12-muro-impl`

---

## What Changed

Transformed the crops section from a simple detail view into a full-featured "Hub" experience. Each crop now has its own social feed, marketplace, and knowledge library with infinite drill-down navigation.

---

## New Capabilities

### 1. Crop Hub Screen
- Premium hero header with full-bleed crop image and gradient overlays
- Scroll-linked opacity animation — hero image fades as user scrolls up
- Live stat chips (Posts, Likes, Seguidores) with glassmorphism-style containers
- `NestedScrollView` architecture for seamless sliver-to-tab-body scrolling

### 2. Biblioteca (Knowledge Library)
- Horizontal scrolling category row with gradient-tinted tile cards
- Default categories (Planta, Nutricion, Plagas, Agua, Suelos, Cosecha) when Firestore has no data
- Firestore-powered `LibraryCategoryModel` with `parentId` for infinite nesting
- "Rabbit hole" subcategory drill-down: tapping a category pushes a new screen with 3-column grid of children
- Recursive navigation — each subcategory can have its own children
- Shimmer loading states for categories and subcategory grids
- Empty state with contextual messaging

### 3. Contextual Feed (3 Tabs)
- **Recientes**: Chronological feed of posts with `cropId` filter, uses existing `PostCard`
- **Destacados**: Top posts sorted by likes count
- **Comprar**: 2-column product grid with price badge, product/service type label
- Sticky `SliverPersistentHeader` tab bar with green accent indicator
- Shadow appears on tab bar when content scrolls underneath

### 4. Crop Post Composer
- Contextual composer widget: "¿Quieres compartir algo de {cropName}?"
- Edit icon + camera quick-action button
- White card with subtle shadow

### 5. Data Model Updates
- `CropModel`: Added `heroImageUrl`, `followers`, `likesCount` fields
- `PostModel`: Added `cropId` field for crop-scoped post queries
- `ProductModel`: Added `cropId` field for crop-scoped marketplace queries
- `LibraryCategoryModel`: New model — `id`, `parentId`, `cropId`, `title`, `iconUrl`, `iconEmoji`, `description`, `sortOrder`

---

## Files Changed / Created

| File | Action | Description |
|------|--------|-------------|
| `lib/features/crops/crop_hub_screen.dart` | **New** | Complete hub: header, biblioteca, feed tabs, marketplace |
| `lib/features/crops/crop_screen.dart` | Updated | Navigates to CropHubScreen instead of CropDetailScreen |
| `lib/models/crop_model.dart` | Updated | Added `heroImageUrl`, `followers`, `likesCount` |
| `lib/models/crop_model.g.dart` | Updated | Serialization for new fields |
| `lib/models/post_model.dart` | Updated | Added `cropId` field |
| `lib/models/post_model.g.dart` | Updated | Serialization for `cropId` |
| `lib/models/product_model.dart` | Updated | Added `cropId` field |
| `lib/models/product_model.g.dart` | Updated | Serialization for `cropId` |
| `lib/models/library_category_model.dart` | **New** | Recursive tree model for biblioteca |
| `lib/repositories/crop_repository.dart` | Updated | Added library category, crop feed, and product queries |

---

## Firestore Collections Used

| Collection | Purpose |
|------------|---------|
| `crops` | Crop documents with new hub stat fields |
| `library_categories` | Nested category tree: `cropId` + `parentId` for hierarchy |
| `posts` | Filtered by `cropId` for crop-scoped feeds |
| `products` | Filtered by `cropId` for crop marketplace |

### Required Firestore Indexes
- `posts`: composite index on `cropId` + `createdAt` (descending)
- `posts`: composite index on `cropId` + `likes` (descending)
- `products`: composite index on `cropId` + `createdAt` (descending)
- `library_categories`: composite index on `cropId` + `parentId` + `sortOrder`
- `library_categories`: composite index on `parentId` + `sortOrder`

---

## Architecture Notes

- **NestedScrollView** is used so the header, biblioteca, and composer scroll away while the tab bar pins at top
- **Scroll-linked fade** on the hero image uses a `ScrollController` listener with opacity clamping
- **Default categories** are rendered when the Firestore `library_categories` collection has no documents for the crop — this avoids an empty state on first launch
- **Recursive drill-down** is implemented by pushing new `_SubCategoryScreen` instances, each querying children by `parentId`
- **LibraryCategoryModel.isRoot** getter checks if `parentId` is null or empty

---

## What's Next

- [ ] Seed Firestore with library categories for popular crops (Aguacate, Café, etc.)
- [ ] Wire the CropPostComposer to open CreatePostScreen with pre-set `cropId`
- [ ] Add "Seguir" (follow) button for crops with Firestore `crop_follows` subcollection
- [ ] Implement content articles within leaf library categories
- [ ] Add crop search within the hub
- [ ] Integrate with notifications for crop-specific activity

