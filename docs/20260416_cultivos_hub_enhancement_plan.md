# Implementation Plan: Cultivos (Crops) Hub

## 1. Overview
The "Cultivos" module is a highly specialized feature serving as both a knowledge library ("Biblioteca") and a focused social/marketplace feed for specific crops (e.g., Aguacate). Based on the audio requirements and visual mockups, this section needs a robust, scalable architecture to support deep, rabbit-hole category navigation while maintaining a highly engaging, premium user interface that adheres to the "Rich Aesthetics" standard.

## 2. Core Objectives

### 2.1 Premium UI & "Rich Aesthetics"
- **Dynamic Header Overview**: A visually wealthy header (`SliverAppBar`) that displays crop statistics (Likes, Followers), elegant typography for the scientific name, and a stylized hexagonal imagery layout.
- **Polished Iconography**: The category and subcategory tiles require custom, detailed icon assets, subtle gradients, and elegant drop shadows that feel tactile and premium rather than flat.
- **Seamless Feed Integration**: A sticky tab system that allows users to seamlessly switch between Community feeds and Marketplace without losing their context.

### 2.2 The "Biblioteca" (Deep Navigation Rabbit Hole)
- **Nested Hierarchies**: Implement a drill-down "rabbit hole" navigation system. Tapping a primary category (e.g., "Nutrición") should elegantly push or reveal a nested grid of subtopics (Suelos, Nitrógeno, Fósforo, etc.).
- **Data-Driven Structure**: The entire nested tree must be powered by the backend. This allows agronomists/admins to endlessly extend categories without requiring app store updates.

### 2.3 Community & Marketplace Fusion
- **Contextual Composer**: A specific input area ("¿Quieres buscar/mostrar algo de aguacate?") that automatically tags new posts with the relevant crop metadata.
- **Tabbed Experiences**: 
  - **Recientes**: Chronological feed of posts related to the crop.
  - **Destacados**: Algorithmic or highest-engagement posts filtering.
  - **Comprar**: Direct integration with the marketplace, instantly filtering products/services relevant to the current crop.

## 3. Architecture Context

### Data Layer
- **`CropModel`**: Stores metadata like crop ID, common name, scientific name, associated stats, and visual assets.
- **`LibraryNodeModel`**: A recursive or parent-child tree model allowing for infinite nesting of categories and sub-categories within a specific crop.
- **`PostModel` Integration**: Ensure posts can be queried efficiently by a `cropId` index.

### Presentation Layer
- **Slivers & Scrolling**: Utilize a `CustomScrollView` approach so the primary categories and header scroll elegantly out of the way, leaving the TabBar pinned to the top while scrolling the feed.
- **Routing**: Manage the "Rabbit hole" category traversal through declarative routing, maintaining a clean back-stack.
