from pathlib import Path
import sys
ROOT = Path(__file__).resolve().parents[1]
errors = []
def read(path):
    target = ROOT / path
    if not target.is_file():
        errors.append(f'Missing file: {path}')
        return ''
    return target.read_text(encoding='utf-8')
campaign = read('scripts/campaign.gd')
loader = read('scripts/mission_map_loader.gd')
city = read('scripts/city_block.gd')
mobile = read('scripts/mobile_controls.gd')
player = read('scripts/player_controller.gd')
vehicle = read('scripts/vehicle_manager.gd')
companions = read('scripts/companion_manager.gd')
progress = read('scripts/game_progress.gd')
slots = read('scripts/save_slot_manager.gd')
main = read('scripts/main.gd')
settings = read('scripts/game_settings.gd')
mission_ids = ['training_sector', 'drone_sweep', 'evac_route', 'power_grid', 'safe_passage']
for mission_id in mission_ids:
    if f'"id":"{mission_id}"' not in campaign: errors.append(f'Campaign mission missing: {mission_id}')
    if f'"{mission_id}": "res://scenes/maps/' not in loader: errors.append(f'Map route missing: {mission_id}')
    scene_path = f'scenes/maps/{mission_id}.tscn'
    scene = read(scene_path)
    if f'mission_id = "{mission_id}"' not in scene: errors.append(f'Map scene mission_id mismatch: {scene_path}')
    if f'"{mission_id}":' not in city: errors.append(f'Map-specific city layout missing: {mission_id}')
checks = {
    'narrow-screen mobile control layout': 'size.x < 520.0' in mobile and 'camera_center = Vector2(size.x - 76.0, size.y - 218.0)' in mobile,
    'mobile group registration': 'add_to_group("mobile_controls")' in mobile,
    'player joystick connection': 'mobile_controls.movement_changed.connect(_on_mobile_movement)' in player,
    'player look connection': 'mobile_controls.look_changed.connect(_on_mobile_look)' in player,
    'vehicle joystick connection': 'mobile_controls.movement_changed.connect(_on_mobile_movement)' in vehicle,
    'three vehicle configurations': all(x in vehicle for x in ['FIELD TRANSPORT', 'RECON RUNNER', 'TECH RESPONSE']),
    'companion movement animation': all(x in companions for x in ['_animate_companion', 'walk_amount', 'run_amount']),
    'mission progress snapshot': 'mission_state: Dictionary = {}' in progress and 'config.set_value("progress", "mission_state", GameProgress.mission_state.duplicate(true))' in (ROOT / 'scripts/save_slot_manager.gd').read_text(encoding='utf-8'),
    'manual and auto save slots': 'MANUAL_SLOT_COUNT := 3' in slots and 'AUTO_SLOT_ID := 4' in slots,
    'mission state in save slots': 'mission_state' in slots,
    'autosave interval': 'AUTOSAVE_INTERVAL := 12.0' in main,
    'settings validation': all(x in settings for x in ['"easy", "normal", "hard"', '"low", "medium", "high"']),
}
for label, passed in checks.items():
    if not passed: errors.append(f'Check failed: {label}')
if errors:
    print('PROJECT AUDIT FAILED')
    for error in errors: print(f'- {error}')
    sys.exit(1)
print('PROJECT AUDIT PASSED')
print(f'- {len(mission_ids)} campaign/map routes checked')
print(f'- {len(checks)} cross-system checks passed')
