# Mykywa Mobile - Backend Architecture Plan

## Goal
Design and implement the logic and data structures for **Authentication**, **Database**, **Storage**, and **AI** to support the **Mykywa Mobile** scheduling application.

## 1. Authentication (`firebase_auth`)
**Objective**: Secure user identity and manage roles (User vs. Admin/Instructor).
*   **Providers**: Google Sign-In, Email/Password.
*   **Status**: 
    *   [x] `AuthService` implemented.
    *   [x] `LoginScreen` implemented.
    *   [ ] Android SHA-1 Configuration (Pending Build).

## 2. Firestore Database (`cloud_firestore`)
**Objective**: Store structured data for users, schedules, and bookings.
*   **Schema**:
    *   `users/{userId}`: `role`, `profile`
    *   `schedules/{scheduleId}`: `title`, `startTime`, `instructorId`, `capacity`
    *   `bookings/{bookingId}`: `userId`, `scheduleId`, `status`
*   **Status**:
    *   [x] Security Rules Deployed.
    *   [x] Data Models Created (`UserModel`, `ScheduleModel`, `BookingModel`).
    *   [x] Repositories Implemented (`UserRepository`, `ScheduleRepository`).

## 3. Realtime Database (`firebase_database`)
**Objective**: Low-latency sync (e.g., chat, live status).
*   **Status**:
    *   [x] Initialized.
    *   [x] Security Rules Configured (Auth required).
    *   [ ] Console Instance Creation Required.

## 4. Cloud Storage (`firebase_storage`)
**Objective**: Store user-generated content.
*   **Structure**: `avatars/`, `class_images/`
*   **Status**:
    *   [x] Security Rules Deployed.

## 5. Hosting (`firebase_hosting`)
**Objective**: Serve the web version of the app.
*   **Status**: 
    *   [x] Configured. 
    *   [x] Web Support Enabled.
    *   [ ] Deployment Pending (Web Build).

## 6. Genkit AI (`functions`)
**Objective**: Add intelligence to the scheduling platform.
*   **Flows**: 
    *   `menuSuggestionFlow` (POC) - Existing.
    *   [x] `smartScheduleAssistant` Implemented.
*   **Status**: Backend scaffolding ready. Frontend UI Integrated.

## Next Steps
- Final Verification.
