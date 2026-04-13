# Tasks: Social Wall (Muro) Enhancements

## Phase 1: Data Models & Backend Prep ✅
- [x] Update `PostModel` to support new attachment types (`audio`, `pdf`).
- [x] Update `PostModel` to support rich reactions (e.g., reaction counters for Fire, Heart, etc.).
- [x] Update Firebase Firestore rules to allow post deletion only by the author.
- [x] Update Firebase Storage rules for audio and PDF uploads.
- [x] Add reaction subcollection rules to Firestore.
- [x] Deploy all rules to Firebase.

## Phase 2: Post Creation (The Composer) ✅
- [x] Redesign the "What are you thinking?" input area for "Rich Aesthetics".
- [x] Implement Audio Recording feature (UI for recording, visualizing, and playing back before posting).
- [x] Implement PDF file picking and basic preview generation.
- [x] Integrate Emoji picker into the text input.
- [x] Refine image uploading to handle constraints, gallery generation, and compression.
- [x] Add bottom toolbar with colored media buttons (image, camera, mic, PDF, emoji).
- [x] Add character counter (500 limit) in toolbar.

## Phase 3: Feed UI & Aesthetics Upgrade ✅
- [x] Redesign individual Post Cards using modern UI patterns (card shadows, rounded corners, proper margins).
- [x] Implement "Smart Layout" for attached images (constrained heights, rounded preview).
- [x] Implement PDF layout block within the feed.
- [x] Implement inline Audio Player UI with progress bar visualization.
- [x] Hashtags rendered as yellow pill badges.

## Phase 4: Interactions (Reactions & Sharing) ✅
- [x] Implement the interactive Reaction tray (long-press to reveal emoji: Fire, Heart, ThumbsUp, Laughing).
- [x] Add micro-animations (scale bounce on tap, elastic overlay reveal).
- [x] Build the new Share Bottom Sheet featuring custom icons for: WhatsApp, X (Twitter), Telegram, Copy Link, More.
- [x] Integrate platform-specific deep-linking/sharing logic (url_launcher for WhatsApp/X/Telegram, Clipboard for copy, share_plus for native).
- [x] In-app repost option retained in share sheet.

## Phase 5: Post Management ✅
- [x] Update the `...` options menu on posts.
- [x] Add "Delete Post" button (visible only to the post's author).
- [x] Implement the deletion pipeline with confirmation dialog.
- [x] Wire delete into CommunityScreen with author check.
