# Finalization audit — OPERATION: IRON SHADOW

This file tracks the eight requested completion areas. A source change is not considered verified until the GitHub validation workflow passes; mobile performance and touch behavior still require testing on a real Android device.

## 1. Final graphics
- Existing procedural city, facade details, lighting, operator visuals, weather, and vehicle visuals are retained.
- Remaining: review visual consistency across all five mission environments and tune low-end rendering after device profiling.

## 2. Map variety
- The campaign contains five missions: Training Sector, Signal Sweep, Evacuation Route, Power Grid, and Safe Passage.
- Remaining: verify that each mission has a distinct route, landmark set, lighting/weather treatment, and objective flow in runtime.

## 3. Vehicles
- Three visual configurations are present: Field Transport, Recon Runner, and Tech Response.
- Fixed vehicle throttle direction so forward input moves forward and reverse input uses the reverse speed cap.
- Remaining: validate collision behavior, steering, camera, wheel visuals, and mobile controls in runtime.

## 4. Characters and companions
- Three operator profiles and profile-based companion groups are present.
- Existing follow, idle/walk/run, and dialogue-attention behavior is retained.
- Remaining: runtime-check companion pathing, spacing, animation transitions, and mission-specific interactions.

## 5. Mobile controls
- The mobile control node registers in the `mobile_controls` group and emits joystick movement.
- Vehicle entry/exit now clears stale steering and touch input.
- Remaining: test simultaneous joystick/look touches, screen aspect ratios, button reachability, and vehicle driving on Android.

## 6. Game content
- Five campaign missions, story dialogue, progression, achievements, collectibles, and side activities are present.
- Remaining: play through every mission and verify objective completion, rewards, unlocks, and return-to-menu flow.

## 7. Optimization
- Existing optimization work includes reduced rain particles, shorter shadow distance, fewer interior lights, less frequent NPC proximity scans, and lower-cost decorative lighting.
- Remaining: profile frame time and memory on an actual low-end Android device; do not claim a stable frame rate without measurement.

## 8. Saving
- Progress and campaign save routines now report file-write failures instead of silently ignoring them.
- Manual save slots preserve campaign, progression, cosmetics, achievements, story, and related config data.
- Remaining: test new game, autosave/checkpoint, manual save, load, overwrite, delete, and interrupted-write recovery.

## Release gate
- No test APKs are to be produced.
- Do not create the final APK until source validation passes and the eight areas above have been runtime-checked.
- A successful headless validation is not proof of smooth performance or correct touch behavior on a physical phone.
