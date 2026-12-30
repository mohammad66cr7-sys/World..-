# OPERATION: IRON SHADOW

An offline, story-driven 3D action adventure for Android, built with Godot 4.

## Current source milestone
- Main menu with new operation and continue operation
- Three selectable character profiles: Vanguard, Recon, and Support
- Settings menu with difficulty, graphics quality, and master volume
- Settings saved locally using a ConfigFile
- Persistent campaign progress and checkpoint position
- Automatic progress saving at regular intervals and when objectives complete
- Resume from the saved checkpoint and objective state
- New operation clears the previous campaign save
- In-game pause overlay with resume and save-and-return actions
- Quick graphics and master-volume controls available while paused
- HUD identifies the currently selected operator
- Procedural city block, mission objective flow, and animated procedural character placeholder
- Android touch joystick, swipe-to-look, jump, and camera buttons

## Open the project
1. Install Godot 4.x.
2. Import this repository by selecting the folder containing `project.godot`.
3. Run the project; the main menu opens first.

## Development status
This is an early source prototype, not a finished game. Save/load, menu, pause flow, settings and touch layout still need Godot editor/runtime validation and mobile layout testing. The character models are procedural placeholders. Enemy balancing, full campaign content, detailed art, audio, device profiling, and Android export configuration remain planned.

## Release policy
No intermediate APKs will be produced. The Android APK is reserved for the final release after the game is complete and has passed build and device checks.
