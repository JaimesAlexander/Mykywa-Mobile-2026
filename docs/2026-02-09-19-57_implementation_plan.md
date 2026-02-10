# Enable Web Preview & Documentation Plan

## Goal
Enable the user to preview the app via a web browser (since emulator is heavy) and archive all project documentation to the `docs/` folder as per project standards.

## Proposed Steps
1.  **Web Build**: Run `flutter build web --release` to generate a static web version of the app.
    - *Note*: `flutter run -d chrome` might be too heavy or fail without Chrome installed/configured. A static build is safer to serve.
2.  **Serve Web Build**: Provide instructions (or a script) to serve the built web app locally (e.g., using `python -m http.server` or `dhttpd`).
3.  **Archive Documentation**:
    - Move current artifacts (`task.md`, `implementation_plan.md`, `walkthrough.md`, `transfer_instructions.md`) to `docs/` with timestamp prefix (e.g., `2026-02-09-19-55_build_verification_task.md`).

## Verification Plan
1.  **Automated**: Verify `build/web/index.html` exists after build.
2.  **Manual**: User opens the served URL in their browser.
