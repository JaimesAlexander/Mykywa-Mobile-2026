# El Muro: The Social Heart of Mykywa
## Implementation Plan — April 12, 2026

> "People don't want to use social media. They want to feel something."
> The best feeds aren't feeds — they're conversations.

---

## The Vision

Right now El Muro is a bulletin board. Posts go up, nobody interacts, nothing comes back. We're going to turn it into a **living conversation** — the way Twitter feels when you're in the middle of something real.

Three principles:
1. **Posting should feel effortless** — like texting a friend, not filling out a form
2. **Every post should invite a response** — likes, comments, shares, reactions
3. **People should see people** — real names, real faces, real timestamps

---

## What Exists Today (The Problem)

| Component | Current State | Problem |
|---|---|---|
| **PostModel** | `id, authorId, content, imageUrl, videoUrl, topicId, likes, createdAt` | No comments count, no shares count, no reaction types. Likes is a dumb integer — no tracking who liked |
| **PostCard** | Shows "Usuario" hardcoded, no author lookup. Interactions are fake — local toggle only, no Firestore write | Nothing actually works. Tapping like doesn't persist. Comment count is hardcoded "6" |
| **CreatePostScreen** | Basic textarea + image picker. English placeholder text. No hashtag system, no topic selection | Doesn't match mockups at all. No user avatar. No hashtag chips. No category dropdown |
| **PostRepository** | `addPost()`, `likePost()` (naive increment), `getGlobalFeed()` | No unlike. No proper like subcollection. No comment count. No share functionality |
| **CommentModel/Repo** | Exists but **never used anywhere** — zero UI for comments | Dead code. No comment screen, no comment button wired |

---

## Architecture Decisions

### 1. Proper Like System (Subcollection)
The current `likePost()` does a blind increment — users can like infinitely. We need a **subcollection pattern**:
- `posts/{postId}/likes/{userId}` — one document per user
- Like = create doc. Unlike = delete doc.
- Like count derived from subcollection size (or cached on post doc via Cloud Function / client-side transaction)
- This gives us: who liked, toggle state, prevent double-likes

### 2. Comment Count on Post
Store `commentCount` on the PostModel. Increment atomically when a comment is added. This avoids counting the entire comments subcollection on every post render.

### 3. Share = Repost
A share creates a new post document with `sharedPostId` pointing to the original. The UI renders it as a quote-tweet style card-within-card. `shareCount` on the original post increments.

### 4. Author Lookup Cache
Instead of fetching each author's UserModel per post (N+1 query), we'll:
- Batch-fetch unique author IDs from the visible posts
- Cache in a local `Map<String, UserModel>` 
- Pass author data down to PostCard

### 5. Reactions (Phase 2 — Future)
Twitter/Facebook style reaction picker (love, fire, leaf, lightbulb). For now, we ship with like/unlike only — simple, fast, shippable. Reactions can layer on top later without schema changes.

---

## Data Model Changes

### PostModel (updated)
```dart
class PostModel {
  final String id;
  final String authorId;
  final String content;
  final String? imageUrl;
  final String? videoUrl;
  final String? topicId;
  final List<String> hashtags;      // NEW — extracted hashtag strings
  final int likes;
  final int commentCount;           // NEW
  final int shareCount;             // NEW
  final String? sharedPostId;       // NEW — if this is a repost
  final DateTime createdAt;
}
```

### Firestore: `posts/{postId}/likes/{userId}`
```
{
  "createdAt": Timestamp
}
```

### Firestore Rules Addition
```
match /posts/{postId}/likes/{userId} {
  allow read: if true;
  allow create, delete: if isAuthenticated() && request.auth.uid == userId;
}
```

---

## UI Design (Matching Mockups)

### PostCard Redesign
From the mockups (Post.png, Post con me gusta activo.png, Muro.png):

```
┌─────────────────────────────────┐
│ [Avatar]  Author Name      •••  │
│           hace 14 minutos       │
│                                 │
│ #Aguacate #SolucionAguacate     │  ← yellow hashtag chips
│                                 │
│ Lorem ipsum dolor sit amet...   │
│                                 │
│ ┌─────────────────────────────┐ │
│ │      [Post Image]           │ │
│ └─────────────────────────────┘ │
│                                 │
│ 👍 2    📷 10    💬 6           │  ← like, photos, comments
│                                 │
│ [  ★  Promocionar  ]           │  ← promote button (premium)
└─────────────────────────────────┘
```

**Action bar redesign** — three actions evenly spaced:
- **Like** (thumb_up) — toggleable, yellow when active, persists to Firestore
- **Share** (share/repost icon) — opens share sheet or creates repost
- **Comment** (chat_bubble) — opens comment bottom sheet

### CreatePostScreen Redesign (Matching Hacer publicacion mockups)
```
┌─────────────────────────────────┐
│ ←        [Avatar]      Publicar │  ← yellow header
│                                 │
│ # [Ciruela ×] [Cosecha ×]   ▼  │  ← hashtag chip row
│                                 │
│ ┌─ Topic Suggestions ────────┐  │
│ │ #Método de cosecha         │  │
│ │ #Tiempo de cosecha         │  │
│ │ #Aspectos ambientales      │  │
│ └────────────────────────────┘  │
│                                 │
│ Write your post here...         │  ← free-form text area
│                                 │
│                                 │
│    [📷 Cámara]  [🖼 Fotos]     │  ← circular icon buttons
└─────────────────────────────────┘
```

### Comment Bottom Sheet (Matching Ver comentarios mockups)
```
┌─────────────────────────────────┐
│ 933 me gusta   41 comentarios   │  ← stats header
│─────────────────────────────────│
│ [Avatar] Alejandra Soto         │
│          [🎵 Audio message]     │  ← future: voice notes
│          27 me gusta            │
│                                 │
│ [Avatar] Verna Price    1 hora  │
│          [🖼 🖼 🖼]             │  ← image grid in comment
│          45 me gusta            │
│─────────────────────────────────│
│ [Write a message...]    [Send]  │  ← input bar pinned to bottom
└─────────────────────────────────┘
```

---

## File Changes Map

| File | Action | Description |
|---|---|---|
| `lib/models/post_model.dart` | MODIFY | Add `hashtags`, `commentCount`, `shareCount`, `sharedPostId` fields |
| `lib/models/post_model.g.dart` | REGENERATE | Run `build_runner` after model change |
| `lib/repositories/post_repository.dart` | MODIFY | Add `toggleLike()`, `hasLiked()`, `sharePost()`, `incrementCommentCount()` |
| `lib/features/community/post_card.dart` | REWRITE | Real author lookup, working like/comment/share buttons, hashtag chips, proper counts |
| `lib/features/community/create_post_screen.dart` | REWRITE | Match mockup: avatar header, hashtag picker, topic suggestions, camera/photos buttons |
| `lib/features/community/comment_sheet.dart` | NEW | Bottom sheet with comment list + input bar |
| `lib/features/community/share_post_dialog.dart` | NEW | Repost/share confirmation dialog |
| `lib/features/community/post_detail_screen.dart` | NEW | Full post view with all comments (tapping a post opens this) |
| `firestore.rules` | MODIFY | Add rules for `posts/{postId}/likes/{userId}` subcollection |
| `firestore.indexes.json` | MODIFY | Add index for `comments` by `postId` + `createdAt` |

---

## Risk Assessment

- **build_runner**: Modifying PostModel requires regenerating `.g.dart`. Must run `flutter pub run build_runner build --delete-conflicting-outputs`
- **Existing seed data**: The seeded posts don't have `hashtags`, `commentCount`, `shareCount` fields. The model must handle missing fields with defaults.
- **Author lookup N+1**: Fetching UserModel for each post author could be slow. The batch-fetch approach mitigates this.
- **Firestore reads**: Each like check (`hasLiked`) is a read per post. For 20 posts that's 20 reads. Acceptable for MVP, optimize with local cache later.
