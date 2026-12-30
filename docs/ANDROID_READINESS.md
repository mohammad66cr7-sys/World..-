# Android Readiness — OPERATION: IRON SHADOW

Audit date: 2026-12-30
Repository: `mohammad66cr7-sys/World..-`
Branch: `main`

## Confirmed project configuration
- Godot project feature declaration: Godot 4.3.
- Rendering method: GL Compatibility for desktop and mobile.
- Viewport baseline: 1280 × 720, with `canvas_items` stretch mode.
- First-run graphics quality default: Medium. Existing saved graphics settings take precedence.
- Android-oriented source optimizations are recorded in the finalization audit.

## Android export preparation — added to GitHub
- Root-level `export_presets.cfg` now defines an Android APK preset named `Android`.
- Package ID: `com.mohammad.ironshadow`.
- APK output path: `build/operation-iron-shadow.apk`.
- ARMv7 and ARM64 architectures are enabled.
- `.github/workflows/final-android-apk.yml` builds only when a GitHub Release is published.
- The workflow relocates the image's Godot export templates/config into the active home directory and sets the Android Java SDK path, then imports project resources, exports a debug-signed APK for direct installation, checks that the APK exists and is a valid ZIP, then attaches it to the published GitHub Release.
- Signing credentials are generated temporarily in the CI runner; no keystore or password is committed to the repository.
- No APK has been created by this setup commit.

## Validation still required
- The workflow has not yet been executed; the first final Release run will reveal any CI/export configuration issues.
- Godot editor import and project parse validation have not been completed in a real Godot runtime.
- No Godot gameplay playtest has been completed.
- Mission progression, save/load round-trip, and Android device behavior still require runtime testing.
- No Android device FPS, memory, thermal, touch-control, or screen-layout measurements are available.
- The generated APK will use a debug signing key for direct installation. A separate private release keystore would be required for a Play Store production release.
- Target Android device and OS version are not yet specified.

## Release trigger and no-intermediate-APK policy
- The workflow is triggered only by publishing a GitHub Release; ordinary pushes do not create APKs.
- Do not publish a release until the game has passed the required runtime and device checks.
- This preserves the project owner's request: no intermediate/test APKs, only the final APK.

## Current conclusion
GitHub's final-release APK pipeline and Android preset are now committed. APK generation is intentionally waiting for a final published Release and is not yet validated. The source remains a prototype until Godot runtime and device checks pass.
