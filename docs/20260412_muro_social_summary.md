# El Muro — Social Experience Redesign

**Date:** April 12, 2026
**Branch:** `april9-profile-impl`
**Build:** `app-release.apk` (v0.2.0+2)

---

## Overview

Complete redesign of the community feed ("El Muro") into a Twitter-style social experience with real-time interactions, comments, sharing, and a polished post creation flow.

---

## New Features

### 1. Real-Time Like System
- Firestore subcollection pattern: `posts/{postId}/likes/{userId}`
- Atomic toggle via Firestore transactions (no double-likes)
- `StreamBuilder<bool>` for instant UI feedback
- Animated bounce on tap

### 2. Comment System
- **CommentSheet** — modal bottom sheet with live comment stream
- **PostDetailScreen** — full-screen post view with all comments
- Pinned input bar with send button
- Auto-increments `commentCount` on the post document

### 3. Share / Repost
- **SharePostDialog** — bottom sheet with optional comment + original post preview
- Creates a new post with `sharedPostId` linking to original
- Increments `shareCount` on the original post via batch write

### 4. Author Resolution
- **UserCacheService** — singleton that batch-fetches `UserModel` by UID list
- Uses Firestore `whereIn` with 30-item batch limit
- Eliminates N+1 query problem for feed rendering

### 5. PostCard Rewrite
- Real author name + avatar from Firestore
- Working like, comment, and share buttons with live counts
- Hashtag chips (yellow) below author header
- Three-dot menu: Guardar, Copiar enlace, Reportar
- Animated bounce on all action buttons

### 6. CreatePostScreen Redesign
- Yellow gradient header with centered user avatar
- "Publicar" button in header
- Hashtag chip picker with `#` toggle and 15 suggested agriculture tags
- Clean borderless text input
- Circular Camera + Photos media buttons
- Firebase Storage upload with `LinearProgressIndicator`
- Auto-extracts inline `#hashtags` via regex

---

## Files Changed

| File | Action |
|------|--------|
| `lib/models/post_model.dart` | Updated — added `hashtags`, `commentCount`, `shareCount`, `sharedPostId` |
| `lib/models/post_model.g.dart` | Regenerated via `build_runner` |
| `lib/repositories/post_repository.dart` | Rewritten — like toggle, share, comment count |
| `lib/services/user_cache_service.dart` | **New** — batch user fetcher + cache |
| `lib/features/community/post_card.dart` | Rewritten — full social interactions |
| `lib/features/community/community_screen.dart` | Rewritten — author resolution, navigation |
| `lib/features/community/comment_sheet.dart` | **New** — modal comment bottom sheet |
| `lib/features/community/post_detail_screen.dart` | **New** — full-screen post + comments |
| `lib/features/community/create_post_screen.dart` | Rewritten — mockup-matching UI |
| `lib/features/community/share_post_dialog.dart` | **New** — share/repost confirmation |
| `firestore.rules` | Updated — like subcollection, admin writes |
| `firestore.indexes.json` | Updated — comments composite index |
| `storage.rules` | Deployed to Firebase |

---

## Firebase Changes Deployed

- **Firestore Rules** — like subcollection read/write, relaxed post update for counters, admin user creation
- **Firestore Indexes** — `comments` composite index (`postId ASC` + `createdAt ASC`)
- **Storage Rules** — authenticated uploads to `/crops/`, `/users/`, `/posts/`, `/products/`, `/pests/`

---

## Suggested Agriculture Hashtags

Cosecha, Poscosecha, Polinizacion, Propiedades industriales, Podas, Metodo de cosecha, Tiempo de cosecha, Aspectos ambientales, Fertilizacion, Riego, Plagas, Suelos, Organico, Ganaderia, Proteccion

---

## Data Model Changes

```dart
// PostModel — new fields (all have defaults, backwards-compatible)
final List<String> hashtags;     // default: []
final int commentCount;          // default: 0
final int shareCount;            // default: 0
final String? sharedPostId;      // default: null
```

---

## What's Next

- [ ] Test full social flow on device: create post, like, comment, share, unlike
- [ ] Verify seed data works with new admin role
- [ ] Update `ProfilePostCard` to use new interaction system
- [ ] Add "Promocionar" button (future premium feature)
- [ ] Implement hashtag filtering/search in feed
- [ ] Add notification system for likes/comments/shares
