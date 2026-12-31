# Development roadmap

## Milestone 1 — Foundation
- [x] Godot project structure and basic 3D test scene
- [x] Character movement and camera perspective toggle foundation
- [x] First mission objective framework and mission HUD
- [x] Virtual touch joystick, touch-drag camera look, jump and camera toggle
- [ ] Responsive layout and in-engine touch validation
- [ ] Godot editor/runtime validation

## Milestone 2 — Vertical slice
- [x] Procedural compact city block and character placeholder
- [x] Three selectable character profiles
- [x] Main menu, settings and pause menu
- [x] Local campaign save and checkpoint position
- [x] Training drone encounter and abstract pulse interaction
- [x] Player shield, XP, levels and operator upgrades
- [x] Campaign mission board with five mission entries
- [x] Mission unlocks, completion status and XP rewards
- [x] Mission objective and extraction flow
- [ ] Godot editor/runtime validation of mission flow and mobile UI
- [x] Five separate mission map scenes with unique road layouts, building placement, landmark structures and district dressing
- [ ] Expand each mission map with unique traversal routes, encounter beats and authored set pieces
- [x] Expanded procedural street dressing, street-facing facade windows, lamp posts, crosswalks, road-edge markers and benches
- [x] Add enterable ground-floor interiors with open doorways, walkable rooms, collision and basic furnishings
- [x] Add readable city information terminals inside buildings with proximity interaction
- [x] Expand interiors with room zoning, seating, storage props, rugs, ceiling fixtures and mission-themed notices
- [x] Add lightweight per-building interior lights and distinct warm/cool ambience
- [x] Add facade neon panels, illuminated building labels, road reflectors, curb paint, sidewalk planters and district signage
- [x] Add safe proximity-based cosmetic environment responses with one-time beacon color changes and brief visual pulses
- [x] Add proximity-based building object interactions: doors, interior lights, public displays, elevator indicators and story plaques
- [x] Add smooth visual feedback to city interactions with pulsing halos, local light flashes and object response animation
- [x] Refresh in-game HUD styling with responsive compact-screen layout, readable status panels and clearer touch interaction buttons
- [x] Refresh main menu panels and controls with consistent visual styling and compact-screen sizing
- [x] Redesign mission select as responsive scrollable cards with briefing summaries, locked/available/completed states, XP rewards and campaign progress
- [x] Reorganize settings into responsive scrollable cards for difficulty, graphics quality and master volume, with explanatory text and live volume feedback
- [x] Redesign operator selection as scrollable KAI, NOVA and ROOK profile cards with descriptions and selected-state feedback
- [x] Refresh in-game pause menu with responsive scrolling, mission/operator context, quick settings and save-before-exit guidance
- [ ] Replace remaining prototype geometry with detailed art assets
- [x] Upgrade the procedural utility vehicle with layered bodywork, glass, all-terrain wheels, lighting and roof equipment
- [x] Add operator field-tech details, illuminated status panel, wrist scanners and boots

## Milestone 3 — Campaign systems
- [x] Improved procedural player idle, walk/run, and airborne movement animation
- [x] Character-specific procedural silhouettes, armour profiles, visors, backpacks and utility details
- [ ] Character-specific voices and gameplay abilities
- [x] Mission story briefings, character dialogue and saved narrative response choices
- [ ] Multi-scene branching dialogue and story cinematics
- [x] Mission-specific NPCs, proximity interaction, dialogue prompts and mobile interaction button
- [x] Two story companions follow the selected operator with distance-aware movement
- [x] Procedural companion idle, walking and running animation with smooth turns
- [x] Companions briefly pause and acknowledge the player during NPC dialogue
- [ ] Expanded NPC behaviors and encounter variety
- [x] Operator outfit colour presets, level-based cosmetic unlocks and persistent selections
- [ ] Expanded save slots

## Milestone 4 — Content and polish
- [x] Add POWER GRID and SAFE PASSAGE campaign chapters with briefings, NPCs and district landmarks
- [x] Proximity-based control panel interaction with keyboard and touch HUD input
- [x] POWER GRID objective progress and extraction gate for all three verified panels
- [x] Randomized optional civic activities with saved completion and XP rewards
- [x] Shared proximity interaction routing for panels, side activities and NPCs
- [x] Timed dynamic city events with power fluctuations, route guidance and weather advisories
- [x] Three mission-specific hidden collectibles with XP rewards and persistent discovery state
- [x] Live circular mission radar with player, destination, NPC, collectible and control-panel markers
- [x] Toggleable full-screen city map with live mission markers and keyboard/touch controls
- [x] Live destination route line, intermediate map dots and five 3D ground route beacons
- [x] Optional timed mission challenges with countdown display and one-time bonus XP for timely completion
- [x] Difficulty presets affect challenge duration, mission XP rewards and movement handling
- [x] End-of-mission performance report with time, XP, discoveries, optional activities and final rank
- [x] Responsive mission debrief screen with prominent rank, structured performance details and a clear return-to-board action
- [x] Persistent achievement tracking and main-menu achievement board with seven unlockable milestones
- [ ] Additional missions and environments
- [x] Mission-aware dynamic weather cycle with clear, cloudy, rain and fog phases
- [x] Continuous day/night cycle with dawn, daylight, sunset and night transitions
- [x] Driveable utility transport prototype with enter/exit and mobile interaction
- [x] Procedural audio layer with menu music, city ambience, rain, footsteps and interaction effects
- [ ] Accessibility and localization
- [ ] Performance profiling and asset-size budget

## Milestone 5 — Release preparation
- [ ] Android export templates and signing setup
- [ ] Internal validation (no intermediate APK delivery)
- [ ] Fix crashes and performance issues
- [ ] One final APK build after the full game is complete

The 5–8 hour campaign and 300–600 MB target are goals, not verified outcomes.


## Visual polish pass — 2026-12-31
- [x] Added architectural roofline caps, facade ribs and illuminated district panels across mission buildings.
- [x] Added low-cost, shadow-free street glow fixtures to improve night readability.
- [x] Refined operator idle motion and added illuminated scanner readouts as fictional non-combat field equipment.
- [ ] Verify the latest changes with the Godot headless validation workflow and device testing.
