# OPERATION: IRON SHADOW — Unity 6 migration

## Migration branch
Work is isolated in `unity6-migration`. The original Godot project on `main` remains preserved.

## Engine target
Unity 6 (6000.0.35f1), Android target. This is a C# port, not an automatic project conversion. The Unity Input System package is declared in `Packages/manifest.json`.

## Workstreams
1. Unity project foundation and Android configuration.
2. Third-person operator movement, camera and mobile controls.
3. Main menu, operator selection, HUD, settings and pause UI.
4. Five campaign missions and distinct Greybridge map layouts.
5. Campaign progression, XP, achievements, checkpoints and save slots.
6. NPC conversations, companions, civic interactions, vehicle, radar/map, weather and day/night.
7. Validation, Android performance pass and one final APK export.

## Implemented in this branch
- Unity version file and initial C# project structure.
- Input System package declaration.
- CharacterController movement with keyboard and touch movement input.
- Independent left-side movement and right-side camera-look touch zones; lower-right touch zone requests a jump.
- Third-person follow camera with touch orbit.
- Five mission definitions and a mission runtime for interaction-gated objectives.
- Campaign save data, mission unlock checks, selected mission, one-time mission XP rewards and operator level calculation.
- Editor menu command to generate a starter Greybridge scene with player, camera, lighting and game systems.

## Not yet complete
- The five mission spaces, actual objective props/beacons, mission board, UI, operator selection and complete HUD are not yet ported.
- NPCs, companions, civic interactions, vehicle, radar/map, weather and day/night are not yet ported.
- The scene builder has not been run by Unity Editor in this environment. No Unity C# compilation, runtime/device test or Android export has been verified.
- Android Player Settings, signing, performance profiling and a licensed Unity CI build are still outstanding.

## Validation and release
Do not produce intermediate APKs. A final APK can be claimed ready only after the Unity project imports, compiles, runs on an Android target and passes release checks. Unity licensing and Android build prerequisites must be configured before CI can build it.
