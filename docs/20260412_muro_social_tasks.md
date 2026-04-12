# Task List — El Muro Social Experience (April 12, 2026)

## Phase 1: Data Foundation
- [ ] Update `PostModel` — add `hashtags` (List<String>), `commentCount` (int), `shareCount` (int), `sharedPostId` (String?)
- [ ] Regenerate `post_model.g.dart` via `build_runner`
- [ ] Update `PostRepository` — add `toggleLike(postId)` with subcollection pattern (`posts/{postId}/likes/{userId}`)
- [ ] Add `hasLiked(postId)` stream to `PostRepository` — returns `Stream<bool>` for current user
- [ ] Add `incrementCommentCount(postId)` to `PostRepository`
- [ ] Add `sharePost(originalPostId, content)` to `PostRepository`
- [ ] Update `firestore.rules` — add like subcollection rules, add comment index
- [ ] Update `firestore.indexes.json` — add `comments` composite index (postId + createdAt)
- [ ] Deploy updated rules and indexes to Firebase

## Phase 2: Author Resolution
- [ ] Create `UserCacheService` — batch-fetches `UserModel` by list of UIDs, caches in memory `Map<String, UserModel>`
- [ ] Wire `UserCacheService` into `CommunityScreen` — resolve authors for visible posts, pass to PostCard

## Phase 3: PostCard Rewrite
- [ ] Rewrite `PostCard` — accept `UserModel? author` parameter, show real name + avatar
- [ ] Implement working **Like button** — calls `toggleLike()`, shows real count, yellow when active, animated bounce
- [ ] Implement **Comment button** — shows real `commentCount`, opens `CommentSheet`
- [ ] Implement **Share button** — shows `shareCount`, opens share dialog
- [ ] Add **hashtag chips** row below author header (yellow rounded pills, matching mockup)
- [ ] Add **three-dot menu** — Report, Save, Copy link
- [ ] Add **"Promocionar" button** below interaction row (placeholder for future premium feature)

## Phase 4: Comment System
- [ ] Create `CommentSheet` (modal bottom sheet) — streams comments for post, pinned input bar at bottom
- [ ] Comment input: text field + send button, creates comment via `CommentRepository.addComment()`, increments post `commentCount`
- [ ] Each comment shows: avatar, author name, time, content, like count
- [ ] Create `PostDetailScreen` — full-screen view of a single post with all comments below (tap post to open)

## Phase 5: CreatePostScreen Rewrite
- [ ] Redesign to match mockups: yellow header with centered avatar + "Publicar" button
- [ ] Add hashtag picker: # icon + chip row + topic suggestion dropdown
- [ ] Replace text area: clean borderless input, Spanish placeholder "Escribe tu publicación..."
- [ ] Media buttons: circular Camera + Photos icons (matching mockup style)
- [ ] Auto-extract hashtags from text content (regex #word pattern)
- [ ] Wire image upload to Firebase Storage with progress indicator

## Phase 6: Share/Repost
- [ ] Create `SharePostDialog` — confirmation dialog showing original post preview
- [ ] On share: creates new post with `sharedPostId`, increments original's `shareCount`
- [ ] `PostCard` renders shared posts as quote-tweet style (nested card)

## Phase 7: Polish & QA
- [ ] Run `flutter analyze` — 0 issues
- [ ] Test full flow: create post → see in feed → like → comment → share → unlike
- [ ] Verify author names/avatars resolve correctly
- [ ] Verify hashtags display and filter
- [ ] Build release APK
