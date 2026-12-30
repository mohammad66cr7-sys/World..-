# Final APK Release Checklist — OPERATION: IRON SHADOW

Date: 2026-12-30
Repository: `mohammad66cr7-sys/World..-`
Branch: `main`

## Release rule
Create exactly one APK, after the project passes the checks below. Do not create intermediate or test APK artifacts.

## Current blockers
- `export_presets.cfg` is not present in the repository.
- Godot 4.3 editor/import/parser validation has not been run.
- The project has not been launched and played in Godot.
- The mission and save/load changes have not passed runtime round-trip tests.
- Android export templates and signing setup are not confirmed.
- No target Android device/OS has been selected for final installation and smoke testing.

## Required pre-export checks
1. Open the repository in Godot 4.3 and allow the project to import.
2. Resolve every parser, resource, and scene error shown by the editor.
3. Run the main menu and each of the five mission scenes.
4. Verify mission completion, unlock progression, pause/resume, and report screens.
5. Verify three manual save slots and the auto slot, including mid-mission Drone Sweep and Power Grid resume.
6. Verify legacy save fallback and invalid/missing save handling.
7. Check touch controls and screen layout on the chosen Android device.
8. Check performance, memory use, thermal behavior, and visual smoothness on that device.

## Android export setup
- Install the matching Godot 4.3 Android export templates.
- Configure an Android export preset in Godot.
- Choose and verify a unique application ID/package name and version metadata.
- Configure signing locally. Keep keystore files and passwords private; do not commit them to GitHub or paste passwords into chat.
- Confirm the intended APK architecture and minimum Android version against the actual target device.

## Final artifact
Only after all checks pass:
- Export one final APK.
- Install that exact APK on the target device.
- Launch it, play through a representative mission, test save/load, and verify relaunch.
- Record the final APK version, build date, and test result.
- Do not claim release readiness if any required check remains unverified.

## Current status
Stage 6 preparation is documented, but final APK creation is blocked until Godot runtime validation and Android export/signing setup can be performed in a real Godot environment. No APK has been created.
