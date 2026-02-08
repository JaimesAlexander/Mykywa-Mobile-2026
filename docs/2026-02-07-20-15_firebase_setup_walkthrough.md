# Mykywa Mobile - Setup Walkthrough

## Overview
We have successfully initialized **Mykywa Mobile** with the following stack:
- **Frontend**: Flutter (Android/iOS)
- **Backend**: Firebase (Auth, Firestore, Storage, Hosting)
- **AI**: Genkit (Node.js/TypeScript on Cloud Functions)

## Project Structure
- `lib/`: Flutter code (Main app logic)
- `android/`, `ios/`: Native configurations (linked to Firebase)
- `functions/`: Node.js backend for Genkit
- `firebase.json`: Firebase service configuration

## How to Run

### 1. Run the Mobile App
You can run the app on an emulator or physical device:
```bash
flutter run
```
*Note: Make sure an Android Emulator or iOS Simulator is running.*

### 2. Run the Backend (Genkit)
To test the AI flows locally:
```bash
cd functions
npm run shell
# In the shell:
# menuSuggestionFlow("pizza")
```

### 3. Deploy to Firebase
To deploy your backend and hosting:
```bash
firebase deploy
```

## Verification Scenarios
1. **App Launch**: The app should launch and show "Mykywa Mobile - Genkit Test".
2. **Genkit Call**: Enter a food item in the text field and press "Ask Genkit". It should call the cloud function and return a menu suggestion.
