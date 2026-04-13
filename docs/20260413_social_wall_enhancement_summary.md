# Social Wall (Muro) Enhancement — Summary

**Date:** April 13, 2026
**Branch:** `april12-muro-impl`
**Build:** `app-release.apk` (125.3MB)

---

## What Changed

A full-stack upgrade to the community feed, transforming it from a basic post list into a rich social media experience with reactions, voice notes, document sharing, and platform-native sharing.

---

## New Capabilities

### 1. Rich Reactions (replaces simple Like)
- Long-press any post to reveal a floating emoji tray
- 4 reaction types: 🔥 Fuego, ❤️ Me encanta, 👍 Me gusta, 😂 Jaja
- Emojis scale up on tap with animated labels
- Elastic spring animation on overlay reveal
- Firestore subcollection: `posts/{postId}/reactions/{userId_type}`
- Real-time stream shows your active reaction per post

### 2. Voice Notes (Audio Recording)
- Record audio directly in the composer via bottom toolbar mic button
- Live waveform visualization while recording (custom `CustomPainter`)
- Pulsing red dot indicator with duration timer
- Preview playback before publishing
- Uploaded to Firebase Storage as `.m4a`
- Inline audio player in feed: orange play/pause button, progress bar, timestamps

### 3. PDF Document Attachments
- Pick PDF files from device storage via `file_picker`
- Preview card in composer showing file name
- Red-themed PDF block in feed with document icon
- Uploaded to Firebase Storage with 10MB limit

### 4. Emoji Keyboard
- Full emoji picker toggled from bottom toolbar
- Search functionality ("Buscar emoji...")
- Branded with Mykywa yellow accent colors
- Inserts directly into post text at cursor position

### 5. Platform Share Sheet
- 5 share destinations: WhatsApp, X (Twitter), Telegram, Copy Link, Native "More"
- Each with branded circular icon and deep link integration
- WhatsApp: `wa.me` intent with encoded text
- X: `x.com/intent/tweet` with post content
- Telegram: `t.me/share/url` with encoded text
- Copy: clipboard with success snackbar
- Native: system share sheet via `share_plus`
- In-app repost option retained below share icons

### 6. Post Deletion (Author Controls)
- "Eliminar" option appears in three-dot menu only for the post author
- Confirmation dialog before deletion
- Removes document from Firestore

### 7. Redesigned Composer
- Bottom toolbar with 5 colored media buttons (Gallery, Camera, Mic, PDF, Emoji)
- Character counter (500 limit) with color-coded warning (grey → orange → red)
- Header redesigned: X close button, inline avatar, white "Publicar" pill button
- Upload progress bar with rounded corners

### 8. Feed UI Polish
- PostCards now use card-style layout with shadows and 16px rounded corners
- Hashtags rendered as yellow pill badges
- Avatar shadow accent
- Divider line between content and interaction bar
- Smart image display with 14px rounded corners and max-height constraint

---

## Files Changed / Created

| File | Action | Description |
|------|--------|-------------|
| `lib/models/post_model.dart` | Updated | Added `audioUrl`, `pdfUrl`, `pdfName`, `reactions` map |
| `lib/models/post_model.g.dart` | Updated | Hand-written to match new fields |
| `lib/repositories/post_repository.dart` | Updated | Added `toggleReaction()`, `activeReaction()` stream |
| `lib/features/community/create_post_screen.dart` | Rewritten | Full composer with emoji, audio, PDF, toolbar |
| `lib/features/community/post_card.dart` | Rewritten | Modern card UI, audio/PDF blocks, reaction button |
| `lib/features/community/reaction_tray.dart` | **New** | Floating reaction overlay with animated emojis |
| `lib/features/community/share_post_dialog.dart` | Rewritten | Platform share icons + in-app repost |
| `lib/features/community/post_detail_screen.dart` | Updated | Reaction button, audio/PDF blocks |
| `lib/features/community/community_screen.dart` | Updated | Delete confirmation, author check |
| `firestore.rules` | Updated | Reaction subcollection rules |
| `storage.rules` | Updated | Audio + PDF file type rules |
| `pubspec.yaml` | Updated | Added 6 new packages |

---

## New Packages

| Package | Version | Purpose |
|---------|---------|---------|
| `emoji_picker_flutter` | 4.4.0 | Emoji keyboard in composer |
| `record` | 6.2.0 | In-app audio recording |
| `audioplayers` | 6.6.0 | Audio playback (composer preview + feed player) |
| `file_picker` | 8.1.0 | PDF file selection from device |
| `share_plus` | 10.1.0 | Native system share sheet |
| `url_launcher` | 6.3.2 | Deep links to WhatsApp, X, Telegram |

---

## Firebase Rules Deployed

### Firestore
- Reaction subcollection: `posts/{postId}/reactions/{reactionId}`
  - `create`: authenticated + `userId` matches auth
  - `delete`: authenticated + `userId` matches auth
- Post delete: `authorId == request.auth.uid`

### Storage
- New file type functions: `isAudioFile()`, `isPdfFile()`
- New size function: `isUnder10MB()`
- Posts path accepts: images (5MB), video (50MB), audio (10MB), PDF (10MB)

---

## Architecture Notes

- **Reactions** use a subcollection pattern similar to likes: `posts/{postId}/reactions/{userId_type}`, with a counter map on the post document updated via Firestore transactions
- **Audio waveform** is generated from random amplitudes during recording (not actual audio data analysis) — visually representative, not scientifically accurate
- **Emoji picker** is prefixed as `emoji.EmojiPicker` to avoid name collision with `google_fonts` `Config` class
- **Share deep links** use HTTPS URLs that redirect to app stores if native apps aren't installed

---

## What's Next

- [ ] Test full flow on device: record audio → post → play in feed
- [ ] Test PDF upload and display
- [ ] Test all 4 reaction types
- [ ] Test share to WhatsApp, X, Telegram
- [ ] Test post deletion
- [ ] Add notification system for reactions/comments
- [ ] Implement hashtag filtering/search in feed
- [ ] Add "Promocionar" button (future premium feature)
