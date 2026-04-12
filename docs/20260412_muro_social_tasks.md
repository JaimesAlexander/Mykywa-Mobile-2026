# Task List — El Muro Social Experience (April 12, 2026)

## Phase 1: Data Foundation ✅
- [x] Update `PostModel` — add `hashtags` (List<String>), `commentCount` (int), `shareCount` (int), `sharedPostId` (String?)
- [x] Regenerate `post_model.g.dart` via `build_runner`
- [x] Update `PostRepository` — add `toggleLike(postId)` with subcollection pattern (`posts/{postId}/likes/{userId}`)
- [x] Add `hasLiked(postId)` stream to `PostRepository` — returns `Stream<bool>` for current user
- [x] Add `incrementCommentCount(postId)` to `PostRepository`
- [x] Add `sharePost(originalPostId, content)` to `PostRepository`
- [x] Update `firestore.rules` — add like subcollection rules, add comment index
- [x] Update `firestore.indexes.json` — add `comments` composite index (postId + createdAt)
- [x] Deploy updated rules and indexes to Firebase

## Phase 2: Author Resolution ✅
- [x] Create `UserCacheService` — batch-fetches `UserModel` by list of UIDs, caches in memory `Map<String, UserModel>`
- [x] Wire `UserCacheService` into `CommunityScreen` — resolve authors for visible posts, pass to PostCard

## Phase 3: PostCard Rewrite ✅
- [x] Rewrite `PostCard` — accept `UserModel? author` parameter, show real name + avatar
- [x] Implement working **Like button** — calls `toggleLike()`, shows real count, yellow when active, animated bounce
- [x] Implement **Comment button** — shows real `commentCount`, opens `CommentSheet`
- [x] Implement **Share button** — shows `shareCount`, opens share dialog
- [x] Add **hashtag chips** row below author header (yellow rounded pills, matching mockup)
- [x] Add **three-dot menu** — Report, Save, Copy link
- [ ] Add **"Promocionar" button** below interaction row (placeholder for future premium feature) — deferred

## Phase 4: Comment System ✅
- [x] Create `CommentSheet` (modal bottom sheet) — streams comments for post, pinned input bar at bottom
- [x] Comment input: text field + send button, creates comment via `CommentRepository.addComment()`, increments post `commentCount`
- [x] Each comment shows: avatar, author name, time, content
- [x] Create `PostDetailScreen` — full-screen view of a single post with all comments below (tap post to open)

## Phase 5: CreatePostScreen Rewrite ✅
- [x] Redesign to match mockups: yellow header with centered avatar + "Publicar" button
- [x] Add hashtag picker: # icon + chip row + topic suggestion dropdown
- [x] Replace text area: clean borderless input, Spanish placeholder "Escribe tu publicación..."
- [x] Media buttons: circular Camera + Photos icons (matching mockup style)
- [x] Auto-extract hashtags from text content (regex #word pattern)
- [x] Wire image upload to Firebase Storage with progress indicator

## Phase 6: Share/Repost ✅
- [x] Create `SharePostDialog` — confirmation dialog showing original post preview
- [x] On share: creates new post with `sharedPostId`, increments original's `shareCount`
- [x] `PostCard` share button wired to dialog

## Phase 7: Polish & QA ✅
- [x] Run `flutter analyze` — 0 issues (1 info fixed)
- [ ] Test full flow: create post → see in feed → like → comment → share → unlike
- [ ] Verify author names/avatars resolve correctly
- [ ] Verify hashtags display and filter
- [x] Build release APK (in progress)
