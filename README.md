# OPERATION: IRON SHADOW

An offline, story-driven 3D action adventure for Android, built with Godot 4.

## Current source milestone
- Main menu, three operator profiles, settings, pause overlay and operator upgrades
- Five-mission campaign board with unlocks and completion status
- Mission story briefings with character dialogue and saved narrative response choices
- Mission objectives and extraction completion flow
- Mission completion XP rewards and persistent campaign state
- Optional per-mission time challenges with difficulty-scaled countdowns, non-failing time expiry and difficulty-based one-time bonus XP
- Three saved difficulty presets: Easy, Normal and Hard, affecting movement handling, challenge time limits and mission XP rewards
- Mission-end report with elapsed time, difficulty, mission XP, hidden discoveries, optional activities, time-challenge status and a final performance rank
- Persistent achievement system with seven campaign milestones, including all missions, 15 hidden collectibles, 10 optional activities, timed challenge completion and S rank
- Main-menu achievements board showing unlocked and locked milestones with descriptions
- Procedurally generated original menu music, soft city ambience, dynamic rain sound, footsteps and interaction feedback effects; no external audio assets required
- Persistent operator XP, levels and upgrade points
- Mobility, shield capacity and training pulse-range upgrades
- Training drone encounter with abstract pulse interaction
- Mission-specific non-combat NPCs with proximity prompts and short story conversations
- Keyboard E and an on-screen interaction button for touch devices
- Two non-combat story companions accompany the selected operator and follow through the mission district
- Companion identities and visual colors update when the player switches operator
- Procedural companion arm and leg movement with idle sway, walk/run cycles and smooth turning
- Companions briefly pause and face the player when an NPC conversation is shown
- Five separately loaded mission map scenes with distinct layouts, road plans, building placements, landmark structures, palettes and street dressing
- Enterable ground-floor buildings with open doorways, walkable interiors, collision-backed room walls and floors, room dividers, seating, cabinets, shelving, archive props, rugs, ceiling fixtures and readable city information terminals
- Warm/cool interior lighting, building-specific furnishing accents and mission-themed wall notices to make indoor spaces visually distinct
- Proximity-based interior terminal interaction using keyboard E and the mobile interaction HUD
- Expanded street presentation with street-facing building windows, window sills, fog atmosphere, lamp-post props, road-edge markers, crosswalk stripes and sidewalk benches
- Added emissive facade panels and building directory signs, reflective lane studs, painted curb accents, compact sidewalk planters and mission-specific district wayfinding signs
- Added lightweight proximity-triggered cosmetic responses on selected street fixtures: beacon colors shift to a calm green and briefly pulse when the player approaches; no damage, debris or combat interaction is involved
- Mission-aware dynamic weather cycle: clear, cloudy, rain and fog phases
- Lightweight CPUParticles3D rain, gradual fog-density and ambient-light transitions, and changing directional-light intensity
- Continuous day/night cycle with dawn, daylight, sunset and night lighting transitions
- Dynamic sky tint, ambient illumination and directional-light color/intensity throughout the cycle
- Driveable procedural utility transport with enter/exit interaction, keyboard controls and mobile HUD button
- Third-person vehicle camera and lightweight forward/reverse/steering movement
- Two additional campaign chapters: POWER GRID (municipal service check) and SAFE PASSAGE (community route guidance)
- Mission-specific NPC dialogue and story briefings for all five chapters
- Three nearby municipal control panels with visual verified states and keyboard/touch interaction in POWER GRID
- Three randomly selected optional civic activities per mission, including supply checks, public notices, street-light reports and help-point checks
- Optional activity completion grants 35 XP and persists separately for each campaign mission
- Shared interaction priority for mission panels, optional activities and nearby NPCs
- Compact live mission radar showing player position, extraction destination, nearby NPCs, uncollected discoveries and pending control panels
- Toggleable full-screen Greybridge city map with a schematic street grid and live player, destination, NPC, hidden-item and pending-panel markers; open with the CITY MAP button or M key
- Live mission route line and intermediate route dots on the city map, plus five glowing ground-level route beacons guiding the player toward the current extraction destination
- Radar refreshes smoothly during gameplay and clamps off-screen markers to its circular edge
- Three hidden collectible discoveries per mission, with glowing procedural objects, proximity collection and persistent per-mission completion
- Each hidden discovery grants 25 XP and displays a found-state marker
- Shared interaction routing prioritizes mission panels, hidden collectibles, optional activities and nearby NPCs
- Timed city events with temporary district power fluctuations, sequential public route guidance and weather advisories
- Procedural service beacons and warning lights provide visible feedback while each event is active
- City events automatically restore normal lighting and visuals when their short event window ends
- Extraction remains locked until all three POWER GRID panels are checked
- Training drones only appear in the signal-sweep mission
- Three distinct procedural operator silhouettes: KAI's reinforced armour, NOVA's lightweight recon visor/comms kit, and ROOK's support pack and utility pouches
- Operator appearance menu with four outfit colour presets for each of the three characters
- Cosmetic outfit unlocks at operator levels 1, 3, 6 and 10, with locked presets showing their required level
- Selected outfit presets are saved locally and applied to the procedural player character
- Procedural player animation with smoother idle breathing, walking/running gait, arm and leg swings, body lean, and airborne pose transitions
- Android touch joystick, swipe-to-look, jump and camera buttons

## Open the project
1. Install Godot 4.x.
2. Import this repository by selecting the folder containing `project.godot`.
3. Run the project; the main menu opens first.

## Development status
This remains an early source prototype, not a finished game. Mission progression, save/load, encounter, menu, pause flow, weather and day/night effects, and touch layout need Godot editor/runtime validation and mobile layout testing. The five mission entries now load separate procedural map scenes with mission-specific layouts and traversal spaces. These are still lightweight prototype environments and need Godot runtime validation, further art detail, deeper mission mechanics, story scenes, cinematic content, device profiling, and Android export configuration.

## Release policy
No intermediate APKs will be produced. The Android APK is reserved for the final release after the game is complete and has passed build and device checks.

- Proximity-based city object interactions across enterable buildings: doors open/close, interior lights toggle, public information displays activate, elevator indicators update and story plaques reveal district history
- Shared keyboard/touch interaction routing for interactive building objects, with short HUD feedback messages
- Animated interaction feedback for city objects: pulsing floor halos, brief local glow, and smooth scale response when doors, lights, displays, elevator indicators or story plaques are used
- Responsive in-game HUD layout with compact-screen repositioning, consistent dark translucent panels, cyan-accented controls, clearer objective/status typography and animated feedback messages
- Main menu visual refresh with a consistent dark navy and cyan-accented theme, styled panel surfaces and interactive button states, plus compact-screen sizing
- Mission select board redesigned with scrollable mission cards, campaign completion progress, per-mission briefing text, status, XP rewards and start/replay actions
- Settings screen reorganized into scrollable difficulty, graphics and audio cards with contextual descriptions and a live master-volume percentage
- Operator selection redesigned as horizontally scrollable profile cards for KAI, NOVA and ROOK, with their roster descriptions and a clear current-selection state

- Redesigned the in-game pause overlay with a responsive scrollable control panel, current operator/objective summary, prominent resume action, quick graphics/audio settings, live volume percentage and save-before-exit guidance

- Mission completion debrief redesigned with a dimmed full-screen overlay, responsive scrollable report card, prominent final rank, readable performance breakdown and clear return-to-board action


## Final Android APK automation
- Android export preset: `export_presets.cfg` (preset name: `Android`).
- Release-only GitHub Actions workflow: `.github/workflows/final-android-apk.yml`.
- The workflow runs only when a GitHub Release is published and attaches `operation-iron-shadow.apk` to that Release.
- No APK is generated by ordinary pushes; do not publish the final Release until Godot runtime, mission/save, and Android device checks pass.
- CI currently uses a temporary debug signing key for direct installation. Play Store publishing requires a separate private release keystore.

## Android build
The final Android APK is built automatically by GitHub Actions when the `main` branch is updated. The build is also available as a manual workflow dispatch and is attached to published releases.
