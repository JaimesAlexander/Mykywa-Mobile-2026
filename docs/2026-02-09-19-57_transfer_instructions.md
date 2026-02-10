# Moving Mykywa Mobile to Another Machine

Since the current machine has trouble running the emulator/IDE simultaneously, you can move the project to another machine with Android Studio installed.

## 1. Preparing the Project for Transfer

To minimize the file size and avoid conflicts, exclude build artifacts.

### Option A: Zip the folder (Manual)
Zip the `Mykywa Mobile` folder, but **exclude** these folders if possible (or delete them before zipping):
- `build/`
- `.dart_tool/`
- `.idea/`
- `android/.gradle/`

### Option B: Use Git (Recommended)
If you have Git on the new machine:
1.  Commit all changes on this machine.
2.  Push to a remote repository (GitHub/GitLab).
3.  Clone on the new machine.

## 2. Setting Up on the New Machine

1.  **Install Flutter**: Ensure the new machine has Flutter installed and configured (`flutter doctor`).
2.  **Open Project**: Open the `Mykywa Mobile` folder in Android Studio (or VS Code).
3.  **Get Dependencies**:
    - Run `flutter pub get` in the terminal, or click "Pub get" in the IDE.
4.  **Run the App**:
    - Select your emulator or physical device.
    - Run `main.dart`.

## 3. Trouble Shooting
- If you see dependency errors, try `flutter clean` then `flutter pub get`.
- Ensure the `google-services.json` (Firebase config) is present in `android/app/`.
