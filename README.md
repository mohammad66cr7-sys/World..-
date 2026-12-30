# OPERATION: IRON SHADOW

An offline, story-driven 3D action adventure for Android, built with Godot 4.

## Current source milestone
- Godot 4 project configuration and 3D test scene
- Third-person movement and first/third-person camera toggle foundation
- Android touch joystick, swipe-to-look, jump, and camera buttons
- Procedural low-poly city block and first mission objective flow
- Procedural articulated character with idle, locomotion, and airborne pose animation
- Three selectable character profiles: Vanguard, Recon, and Support
- Character appearance changes through a shared visual/animation controller
- On-screen character selection buttons and keyboard shortcuts 1, 2, and 3

## Character profiles
The three profiles currently share the same movement and animation logic and differ in their prototype color palette. Distinct models, equipment, voice, and gameplay abilities are future work.

## Open the project
1. Install Godot 4.x.
2. Import this repository by selecting the folder containing `project.godot`.
3. Run the main scene.

## Development status
This is an early source prototype, not a finished game. The character models are procedural placeholders. The current source still needs Godot editor/runtime validation, detailed character art, polished animation assets, full campaign content, audio, save data, device profiling, and Android export configuration.

## Release policy
No intermediate APKs will be produced. The Android APK is reserved for the final release after the game is complete and has passed build and device checks.
