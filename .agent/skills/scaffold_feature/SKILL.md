---
name: scaffold_feature
description: Scaffolds a new feature with Model, Repository, and UI following project standards.
---

# Scaffold Feature Skill

This skill automates the creation of a vertical feature slice in Mykywa Mobile.

## Usage
Run this skill when you want to add a new domain entity (e.g., "Product", "Comment", "Notification").

## Steps

1.  **Context Gathering**:
    *   Identify the **Feature Name** (PascalCase, e.g., `Notification`).
    *   Identify fields (optional, or infer from context).

2.  **File Generation**:
    *   **Model**: Create `lib/models/{feature_name_snake}_model.dart`.
        *   Must use `@JsonSerializable()`.
        *   Must include `id`, `createdAt`.
        *   Must adhere to `json_annotation` standards.
    *   **Repository**: Create `lib/repositories/{feature_name_snake}_repository.dart`.
        *   Must use `CollectionReference<{FeatureName}Model>`.
        *   Must verify auth state before writes.
    *   **UI**: Create `lib/features/{feature_name_snake}/{feature_name_snake}_screen.dart`.
        *   Must use `StreamBuilder` connected to the Repository.
        *   Must follow "Rich Aesthetics" (custom colors, avoiding defaults).

3.  **Registration**:
    *   Remind user to run: `flutter pub run build_runner build --delete-conflicting-outputs`.

## Example Structure
If Feature = "Task":
- `lib/models/task_model.dart`
- `lib/repositories/task_repository.dart`
- `lib/features/task/task_screen.dart`
