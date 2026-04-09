# Implementation Plan: Cultivos Feature

## 1. Overview
The Cultivos (Crops) feature is the next major phase of the Mykywa Mobile application. This feature allows users to view crops and their associated pests (plagas). Crucially, the system must allow platform "experts" to add and manage this data directly through the mobile app. To meet "Rich Aesthetics" guidelines, the UI must match the provided Adobe XD designs and walkthrough videos precisely, integrating modern typography, custom colors, and micro-animations.

**Strict Requirement**: There must be NO hardcoded data in the application frontend. All content will flow from Firebase (Firestore) and Firebase Storage. Demo data will be seeded directly into the backend for development and testing.

## 2. Architecture & Design

### 2.1 Firebase Backend schema
We will structure Firestore with the following top-level collections:
- **`cultivos`**: Stores details about each crop.
  - `id` (String)
  - `name` (String)
  - `description` (String)
  - `imageUrl` (String - linked to Firebase Storage)
  - `createdAt` (Timestamp)
  - `createdByUserId` (String - linking to an Expert)
- **`plagas`**: Stores details about crop pests.
  - `id` (String)
  - `cultivoId` (String - reference to parent Crop, or array if multiple)
  - `name` (String)
  - `symptoms` (String)
  - `treatment` (String)
  - `imageUrl` (String)
- **`storage`**: 
  - `cultivos_images/`
  - `plagas_images/`

### 2.2 Security Rules
- **Reads**: Allowed for all authenticated users.
- **Writes/Deletes**: Allowed ONLY for users whose auth profile marks them as role = 'expert' or 'admin'.

### 2.3 App Project Structure
The code will be organized in a modular structure within the existing boundaries:
```
lib/
├── models/
│   ├── cultivo.dart        # Uses json_serializable
│   └── plaga.dart          # Uses json_serializable
├── repositories/
│   ├── cultivos_repository.dart  # Handles Firestore collections ('cultivos')
│   └── plagas_repository.dart    # Handles Firestore collections ('plagas')
└── features/
    └── cultivos/
        ├── screens/
        │   ├── cultivos_list_screen.dart
        │   ├── cultivo_detail_screen.dart
        │   ├── plagas_screen.dart
        │   ├── expert_add_cultivo_screen.dart  # Form for experts
        │   └── expert_add_plaga_screen.dart    # Form for experts
        └── widgets/
            ├── cultivo_card.dart               # UI component matching references
            └── plaga_item_tile.dart            # UI component matching references
```

## 3. Data Flow & State Management
- **Fetching Data**: We will utilize `StreamBuilder` widgets wrapped over repository methods (e.g., `_cultivosRepository.streamCultivos()`) to naturally fetch and reactively update the UI when the underlying Firestore data changes.
- **Creating Data**: The Expert UI forms will rely on simple async/await methodologies to upload images to Firebase Storage first, retrieve the download URL, and subsequently save the new document map via the Repository layer.

## 4. UI/UX "Rich Aesthetics" Execution
- **Layout**: Utilize `CustomScrollView` and `SliverAppBar` for detailed screens to provide responsive image headers that collapse gracefully.
- **Components**: The UI elements (cards, list tiles) should use `Hero` animations to transition from list imagery. to detail imagery. Provide subtle `InteractiveViewer` or scaling animations on tap interactions to fulfill the motion requirement.
- **Typography & Colors**: Strict adherence to the `ColorScheme` generated from the primary seed color in `app_theme.dart`.

## 5. Development Strategy
1. **Mock Backend Setup**: Use Firebase Emulator or live dev DB and insert 3 Crops and 3 Plagas directly into the database as demo records.
2. **Model & Repo Configuration**: Set up `.g.dart` generated files and configure data translation layers out of and into Firebase.
3. **Read Workflows**: Develop the UI consuming the real-time StreamBuilders so dev teams can see exact outcomes.
4. **Write Workflows**: Complete the Expert adding utilities to prove round-trip viability.
