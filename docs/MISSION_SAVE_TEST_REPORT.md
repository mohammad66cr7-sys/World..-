# Mission & Save-System Test Report — Stage 5

Audit date: 2026-12-30
Repository: mohammad66cr7-sys/World..-
Branch: main

## Test method and limits

This pass is a source-level control-flow and data-contract review of the mission, campaign, checkpoint, progression, story, achievement, cosmetics, and save-slot scripts. It is not a Godot runtime test. No save files were created in a running game, no mission was played, and no APK was built.

## Static checks completed

| Area | Static result |
|---|---|
| Campaign inventory | Five mission IDs are defined in Campaign. |
| Mission scene routing | All five mission IDs have matching scene paths in MissionMapLoader. |
| Mission completion gates | Drone Sweep requires three training drones; Power Grid requires three panels; other missions complete at extraction. |
| Campaign unlock progression | Completing a mission advances the unlocked mission count; already-completed mission IDs return zero reward. |
| Checkpoint persistence | Player position, rotation, objective-completed flag, operator, difficulty, and active mission ID are written by GameProgress. |
| Save slot inventory | Three manual slots and one auto slot are defined. |
| Save slot contents | Slot snapshots include campaign, progression, cosmetics, achievements, story, collectibles, and optional activities files, plus selected checkpoint fields. |
| Save-slot menu | Save, load, delete actions are wired; load changes to the gameplay scene after a successful slot load. |
| Autosave | Gameplay requests an auto-slot save on its periodic timer and when the progress-save function runs. |

## Finding requiring correction or an explicit design decision

### Mission sub-progress is not preserved on Continue

The current checkpoint snapshot stores the player position and a single objective-completed boolean, but it does not store mission-specific counters or challenge elapsed time. MissionDirector.start_mission() resets drone and panel counters and mission elapsed time. Therefore, resuming an incomplete Drone Sweep or Power Grid mission can restart those objective counters, and the time challenge can restart as well.

This is a source-level finding, not a runtime reproduction. It should be addressed before treating mission resume as fully tested. The separate collectible and optional-activity managers have their own saved files, which are included in save-slot snapshots.

## Runtime validation still required

The following cannot be confirmed from source inspection alone:
- Godot parsing/import and successful scene startup for each mission.
- Actual completion flow and mission-board unlock behavior during play.
- Real save/load round trips for each of the three manual slots and the auto slot.
- Correct restoration of player position, operator, difficulty, XP, upgrades, story choices, outfits, achievements, collectibles, and activities.
- Behavior with a missing, invalid, or damaged save file.
- Android interruption/resume behavior and storage permission/platform behavior.

## Stage 5 conclusion

Static review of the five mission routes and save-system wiring is complete. Stage 5 is NOT runtime-verified. The mission sub-progress persistence gap above remains open and should be fixed before final release validation. No APK was created.
