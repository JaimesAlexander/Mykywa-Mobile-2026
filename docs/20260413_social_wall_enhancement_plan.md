# Implementation Plan: Social Wall (Muro) Enhancements

## 1. Overview
The current social wall requires a massive upgrade in terms of UI/UX, functionality, and "Rich Aesthetics" to align with top-tier social media platforms like X (Twitter). The goal is to make the feed beautiful, engaging, and highly interactive.

## 2. Core Objectives

### 2.1 UI/UX Overhaul & "Rich Aesthetics"
- **Redesigned Feed**: Modernized typography, layout, and spacing. Posts must feel distinct but cohesive, utilizing high-quality shadows and color schemes.
- **Smart Media Display**: Images should not take up the entire screen haphazardly. Implement structural constraints (max-height, consistent aspect ratios), rounded corners, and a clean gallery view.
- **Fluid Animations**: Include micro-animations for interactions (e.g., Lottie animations for reactions, smooth hero transitions for expanding media). 

### 2.2 Post Creation Upgrades
- **Media Attachments**: Support for uploading and previewing PDF documents.
- **Audio Voice Notes**: In-app audio recording specifically for posts, featuring a sleek visual playback waveform.
- **Emojis**: Seamless emoji integration during text entry within the composer.

### 2.3 Rich Interactions
- **Reactions**: Expand beyond a standard "Like". Introduce an interactive reaction tray (e.g., Fire, Heart, Thumbs Up, Laughing) that triggers animated feedback.
- **Sharing**: Rebuild the share experience to include customized integrations for:
  - WhatsApp
  - X (Twitter)
  - Telegram
  - Direct "Copy Link" to the exact post

### 2.4 Post Management
- **Creator Controls**: Allow post creators the ability to delete their own content securely via the options menu.

## 3. Architecture & Data Model Adjustments

### Data Layer
- **Post Model Update**:
  - Extend models to support granular reaction tracking (a map or subcollection of interaction types).
  - Add fields identifying unique media types (`pdf`, `audio`, `image_gallery`) along with their respective metadata.
- **Storage Strategy**:
  - Ensure organized buckets/folders for different media types (audio vs docs vs images).

### Security
- **Firestore Rules**: Validate that authors have explicit deletion rights (`request.auth.uid == resource.data.authorId`).
- **Storage Rules**: Validate payload boundaries and file types for PDFs and Audio prior to upload.
