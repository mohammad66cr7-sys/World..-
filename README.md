# OPERATION: IRON SHADOW

An offline, story-driven 3D action adventure for Android, built with Godot 4.

## Current source milestone
- Godot 4 project configuration and 3D test scene
- Third-person movement and first/third-person camera toggle foundation
- Android touch joystick, swipe-to-look, jump, and camera buttons
- Procedural low-poly city block with road, sidewalks, buildings, windows, and street debris
- First mission objective flow and on-screen mission HUD
- Reusable procedural character visual with articulated limbs
- Procedural idle, walk/run gait, and airborne pose animation foundation

## Open the project
1. Install Godot 4.x.
2. Import this repository by selecting the folder containing `project.godot`.
3. Run the main scene.

## Development status
This is an early source prototype, not a finished game. The character is currently a procedural placeholder, not a finished realistic rigged model. Its motion is generated in GDScript and still needs Godot editor/runtime validation. Three-character selection, polished imported animation assets, full campaign content, audio, save data, device profiling, and Android export configuration remain planned.

## Controls
- WASD / arrow keys: move
- Shift: run
- Mouse: look around
- Space: jump
- V: switch camera mode

## Release policy
No intermediate APKs will be produced. The Android APK is reserved for the final release after the game is complete and has passed build and device checks.
