# OPERATION: IRON SHADOW — Unity 6 migration

## Migration branch
This work is isolated in `unity6-migration`. The original Godot project on `main` is preserved unchanged.

## Engine target
Unity 6 (6000.0 LTS line), Android target. This is a C# port, not an automatic project conversion.

## Seven workstreams
1. Unity project foundation and Android configuration.
2. Third-person operator movement, camera and mobile controls.
3. Main menu, operator selection, HUD, settings and pause UI.
4. Five campaign missions and distinct Greybridge map layouts.
5. Campaign progression, XP, achievements, checkpoints and save slots.
6. NPC conversations, companions, civic interactions, vehicle, radar/map, weather and day/night.
7. Validation, Android performance pass and one final APK export.

## Current implemented foundation
- Unity project version file and C# starter systems.
- Third-person movement and follow camera scripts.
- Campaign save/progression data foundation.
- Unity Editor menu command that generates a starter Greybridge scene.

## Important status
This is the beginning of the migration, not a completed port. Existing GDScript and Godot scenes have not been converted yet. The editor scene generator must be run in Unity 6 and validated. The original project remains available on `main`.

## Next porting order
Port the existing Godot systems in dependency order: settings and save data; player and camera; mission/campaign director; HUD and menus; map generation; NPC/companion/interactions; vehicle and environment systems. Replace Godot APIs with Unity components and test each subsystem before moving on.

## Release rule
Do not produce intermediate APKs. Produce a final APK only after the Unity project imports, builds, runs, and passes Android checks.
