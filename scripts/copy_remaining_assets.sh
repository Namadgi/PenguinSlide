#!/bin/bash
# Copy remaining game assets from Google Drive to project directory.
# Google Drive for Desktop can be slow - run this script and be patient.
# Usage: bash scripts/copy_remaining_assets.sh

GDRIVE="/Users/rleidl/Library/CloudStorage/GoogleDrive-robert.leidl@gravityfusion.com/.shortcut-targets-by-id/1hevUGols5I2lWE2qWyc0vd6eIatGsw2E/Game Design Assets/penguin_slide"
ASSETS="/Users/rleidl/Games/PenguinSlide/assets"

echo "Copying remaining assets from Google Drive..."
echo "(This may take a few minutes due to cloud sync)"

# --- Ice Shield pickup animations (folder has leading space) ---
echo "[1/8] Ice Shield pickup animations..."
for f in ice_shield_01 ice_shield_02 ice_shield_03 ice_shield_04; do
  cp "$GDRIVE/power_ups_anim/ ice_shield_anim/${f}.png" "$ASSETS/images/powerups/ice_shield/" 2>/dev/null && echo "  ✓ $f" || echo "  ✗ $f"
done

# --- Active powerup animations ---
echo "[2/8] Active powerup animations..."
for type_dir in "ice_shield_active_anim" "fish_magnet_active_anim" "rocket_boost_active_anim" "slow_motion_active_anim"; do
  type_name="${type_dir%_anim}"
  target_dir="$ASSETS/images/powerups/$type_name"
  # Try with and without leading space (ice_shield has leading space)
  for prefix in "" " "; do
    for i in 01 02 03 04; do
      src="$GDRIVE/power_ups_anim/${prefix}${type_dir}/${type_name}_${i}.png"
      if [ -f "$src" ]; then
        cp "$src" "$target_dir/" && echo "  ✓ ${type_name}_${i}"
      fi
    done
  done
done

# --- Background images ---
echo "[3/8] Background images..."
for f in background background_1 background_2 snow_particles; do
  cp "$GDRIVE/background/${f}.png" "$ASSETS/images/backgrounds/" 2>/dev/null && echo "  ✓ $f" || echo "  ✗ $f"
done

# --- Background parallax layers ---
echo "[4/8] Background parallax layers..."
for f in sky_gradient iceberg_layer path_layer snow_layer snow_particles; do
  cp "$GDRIVE/background_assets/${f}.png" "$ASSETS/images/backgrounds/layers/" 2>/dev/null && echo "  ✓ $f" || echo "  ✗ $f"
done

# --- Main menu UI ---
echo "[5/8] Main menu UI assets..."
for f in main_background logo best_score play_button settings_button how_to_play_button; do
  cp "$GDRIVE/main_screen_assets/${f}.png" "$ASSETS/images/ui/main/" 2>/dev/null && echo "  ✓ $f" || echo "  ✗ $f"
done

# --- Play screen (HUD) UI ---
echo "[6/8] Play screen UI assets..."
for f in main_background pause_button score; do
  cp "$GDRIVE/play_screen_assets/${f}.png" "$ASSETS/images/ui/play/" 2>/dev/null && echo "  ✓ $f" || echo "  ✗ $f"
done

# --- Continue (pause) screen UI ---
echo "[6b/8] Continue screen UI assets..."
for f in continue_background continue_button pause_button score; do
  cp "$GDRIVE/continue_screen_assets/${f}.png" "$ASSETS/images/ui/continue/" 2>/dev/null && echo "  ✓ $f" || echo "  ✗ $f"
done

# --- Game over screen UI ---
echo "[7/8] Game over screen UI assets..."
for f in game_over_background logo_game_over best_score score retry_button menu_button; do
  cp "$GDRIVE/game_over_screen_assets/${f}.png" "$ASSETS/images/ui/game_over/" 2>/dev/null && echo "  ✓ $f" || echo "  ✗ $f"
done

# --- Logo ---
echo "[7b/8] Logo assets..."
cp "$GDRIVE/logo/logo.png" "$ASSETS/images/logo/" 2>/dev/null && echo "  ✓ logo.png"
cp "$GDRIVE/logo/logo_1.png" "$ASSETS/images/logo/" 2>/dev/null && echo "  ✓ logo_1.png"
cp "$GDRIVE/logo/logo.svg" "$ASSETS/images/logo/" 2>/dev/null && echo "  ✓ logo.svg"
cp "$GDRIVE/logo/logo_1.svg" "$ASSETS/images/logo/" 2>/dev/null && echo "  ✓ logo_1.svg"

# --- Audio ---
echo "[8/8] Audio files..."
for f in bdm_gameplay combo_up fish_collect game_over highscore jump land obstacle_hit powerup_activate powerup_collect slide ui_click; do
  cp "$GDRIVE/audio/${f}.mp3" "$ASSETS/audio/" 2>/dev/null && echo "  ✓ $f" || echo "  ✗ $f"
done

echo ""
echo "=== Summary ==="
echo "Total PNG files: $(find "$ASSETS" -name '*.png' | wc -l | tr -d ' ')"
echo "Total MP3 files: $(find "$ASSETS" -name '*.mp3' | wc -l | tr -d ' ')"
echo "Total SVG files: $(find "$ASSETS" -name '*.svg' | wc -l | tr -d ' ')"
echo "Done!"
