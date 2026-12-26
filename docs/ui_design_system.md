# Summer Nights: UI Design System

Design tokens, color palettes, typography, and component specifications for *Summer Nights*.

---

## 1. Color Palette
* **Primary Accents:** Deep Gold `Color(1.0, 0.75, 0.15, 1.0)`, Bright Yellow `Color(1.0, 0.85, 0.2, 1.0)`.
* **Secondary Accents:** Cyan `Color(0.2, 0.8, 1.0, 1.0)`, Water Blue `Color(0.1, 0.65, 0.95, 1.0)`.
* **Hazard & Alert:** Amber Stack Warning `Color(1.0, 0.75, 0.2, 0.95)`, Overtime Crimson `Color(1.0, 0.22, 0.22)`.
* **Shields:** Boss Cyan `Color(0.2, 0.8, 1.0, 0.9)`, Golden Drone `Color(1.0, 0.82, 0.18, 0.95)`.
* **Atmospheric:** Rainstorm Cyan `Color(0.4, 0.85, 1.0)`, Lunar Silver `Color(0.85, 0.95, 1.0)`, Coronal Ultraviolet `Color(0.95, 0.35, 1.0)`, Prominence Magenta `Color(1.0, 0.20, 0.90)`.
* **Backgrounds:** Global Modal `Color(0.02, 0.01, 0.05, 0.96)`, Dark Panel `Color(0.05, 0.02, 0.1, 0.85)`, Dimmed HUD Plate `Color(0.03, 0.02, 0.06, 0.82)` (inner recessed plates `0.88`).
* **Controller:** Gold (Pause), Lime (Weapons), Cyan (Ice), Orange (Power Up), Magenta (Mode).

## 2. Corner Radii (Even Scale: 0 / 2 / 4 / 8 / 16px)
* **0px:** Standard buttons (Main Menu, Pause, Dialogs, Back, Retry) and keyboard/controller focus rings.
* **2px:** Micro telemetry pips (Aero-Weather Capsule 5x16 pips) and keycap legend chips.
* **4px:** Retro Flat Plates, Badges, Cards (Meters, Perks, Stats, Toasts, Codex, Achievements, Progress Bar tracks & fills).
* **8px:** Global menu modal frames (2px gold border) and BrokenBorder dynamic canvas items.
* **16px:** Radial panels (Weapon Wheel).

## 3. Typography
* **English (EN):** `Kenney Future.ttf` (Headers), `Inter-Medium.ttf` (Body).
* **Korean (KR):** `Galmuri11.ttf` (Universal KR font).
* **Outlines:** 2–3px black outlines with drop shadows.

## 4. UI Components

### Global Menus
* **Layering:** Modal menus render at `z_index = 50`. Transitions use `z_index = 100`.
* **Frames:** 2px gold border `Color(1.0, 0.85, 0.2, 0.4)` with 8px radius and 24px screen margin.
* **Layout:** Left-aligned 96px margin (except centered Win/End/Lose). 24px vertical separation.

### Resource Meters
* **Plates:** 38x38 dark plates (4px radius, 1px border) with 24px screen margins. Ready/full Catastrom, Celestial, and Ice plates play a 60-frame (`10×6`, `1.00s` @ 60fps) Rive rounded-square pulse aura (`assets/ui/vfx/meter_ready_sheet.png`) tinted per state (skipped under Reduce Motion).
* **Gauges:** 200x24 with 10px rounded corners.
  * *Water:* Blue fill; red pulse below 20%.
  * *Ice Burst:* Cyan-frost fill with notch dividers and counter.
  * *Power Up:* Shared gauge (Purple Catastrom or Cyan Celestial) with texture assignment guards preventing redundant redraws.

### Telemetry & Combat Badges
* **Unified Aero-Weather Capsule:** 172x44px plate at `y = 92px` (`offset_bottom = 136px`, bottom-aligned with Drone HUD; 4px radius, 1px border, dimmed `0.82` bg `Color(0.03, 0.02, 0.06, 0.82)` matching Drone HUD). Centered HBox (6px gap): vector arrow (`◀`/`▶`/`●`, 14px), 16px knots readout (`19 KTS` / `CALM`), 3-pip gauge (5x16px), 1x20px divider, and 22x22px weather icon. Flashes Cyan `Color(0.2, 0.85, 1.0, 0.95)` with 1.12x scale pop, 1.25x arrow bounce, and directional 48-frame (`4×12`, `0.80s` @ 60fps) Rive gust ripple (`assets/ui/vfx/gust_ripple_sheet.png`, skipped under Reduce Motion).
* **Boss & Drone Telemetry Plate:** Centered plate at `y = 88px` (4px radius, 1px gold border, dimmed `0.82` obsidian-violet bg with `0.88` recessed plates). Horizontally centered `[ ACTIVE DRONES ]` kicker tag and numeric count (`6/6`), 24x24px pip wells (`0.85` bg) with 24-frame (`6×4`, `0.40s` @ 60fps) Rive hexagonal shatter bursts (`assets/ui/vfx/drone_shatter_sheet.png`, cyan on pip break, gold `1.45×` on shield collapse), 1px vertical divider, and clean bottom-dividerless silhouette.
* **Weapon Plate:** Bottom-left 44px plate at 24px margin with recessed 38x38px icon frame (4px radius, 1px gold border) and 26x26px icon.

### Popup Notifications (Toasts)
* **Form Factor:** Cyberpunk Arcade Plates (4px radius, 1px accent border, softened shadow, dimmed `0.82` bg `Color(0.03, 0.02, 0.06, 0.82)` with recessed `0.88` icon plate).
* **Audio Routing:** All toasts, popups, and modal chimes strictly route to the dedicated `SFX_UI` audio bus.
* **Alerts (380x72px):** Right-docked with 3.5s depletion bar, 0.45s slide-fade, staggered exit, and subtle 36-frame (`4×9`, `0.60s` @ 60fps) Rive right-to-left glint sweep (`assets/ui/vfx/alert_sweep_sheet.png`, dimmed opacity, skipped under Reduce Motion).
* **Popups (500x72–88px):** Centered popups for Achievements, Buffs, and New High Score records sliding from `y = -100` to `y = 24.0` / `106.0` (with dynamic vertical stacking).
* **Icon Plate:** Recessed 40x40px plate with 26x26 vector icon and clipped 48-frame (`8×6`, `0.80s` @ 60fps) Rive burst sprite sheet (`assets/ui/vfx/toast_burst_sheet.png`) tinted to accent color behind top-center popups (skipped when Reduce Motion is enabled).
* **Crosshair Hit Burst:** 18-frame (`6×3`, `0.30s` @ 60fps) Rive hit-marker + shockwave burst (`assets/ui/vfx/hit_burst_sheet.png`) tinted Gold on parries and Cyan on shield breaks (skipped under Reduce Motion).
* **Typography:** 10px kicker tag, 14px header title, 12px description.

### Buttons (StyleBoxFlat)
* **Size:** Minimum `280x52` (or `160x44` in dual clusters), font `22px` (or `16–17px`), `0px` radius.
* **States:** Normal (40% black, 2px gold border), Hover (20% gold), Pressed (40% gold), Focus (2px gold ring, strict 0px radius).
* **Juice (`UIJuice.gd`):** 1.03x hover scale, 0.97x press bounce, -18dB audio ticks, and 36-frame (`3×12`, `1.15s` Sine In-Out) Rive single-bar diagonal sheen (`assets/ui/vfx/btn_glint_sheet.png`) looping calmly while hovered/focused with soft exit fade (skipped on perk cards, buttons `<80×24px`, and under Reduce Motion).

### Interactive Elements
* **Weapon Wheel:** 6 slices, 12px gap, 3D previews, stat bars, crit multipliers, and 60-frame (`10×6`, `1.00s` @ 60fps) Rive rotating lock-on ring (`assets/ui/vfx/wheel_lockon_sheet.png`) following hovered unlocked slices (gold/cyan; skipped under Reduce Motion).
* **Drafting Screen:** 3-card deal entrance with rarity badges, `[ MAX ROLL! ]` highlights, stack warning badges, and 48-frame (`4×12`, `0.80s` @ 60fps) Rive card glint (`assets/ui/vfx/card_glint_sheet.png`, gold loop on `[ MAX ROLL! ]`, rarity-tinted entrance sweep on others; skipped under Reduce Motion).
* **Achievement Cards:** 700x100 cards (4px radius, 64x64 icon plate, concentric progress bars) with staggered Rive gold glint sheen (`assets/ui/vfx/card_glint_sheet.png`) on unlocked cards (skipped under Reduce Motion).
* **Settings Screen:** Symmetrical 4x2 arcade modal (880px width, 32px title, hairline divider, 410x38px rows). Left column: Audio (Music/SFX) & Controls (Sensitivity/Vibration). Right column: Display (Fullscreen/Reduce Motion) & System (LangPlate ENG|KOR, Gold Skin). Full gamepad navigation.
* **Controls Screen:** 880px arcade modal (`z_index = 50`, 8px radius frame, 24px margins). Interactive 880x46px toggle pill (Keyboard vs Xbox) with animated sliding gold highlight, dual SVG layouts, real-time key isolation shaders (`isolate_color_pulse.gdshader`), grouped category legends, and 280x44px Back button.
* **Pause Menu:** 280px vertical column (16px gap, 44px buttons). Quitting triggers Abandon Run confirmation card (440x180px, 8px radius, 2px gold border, YES/NO with NO default focus).
* **Title Screen:** Symmetrical horizontal split (840x400) with 340px vertical divider, twin 144x52 stats cards, mode buttons, and 45-frame (`5×9`, `1.50s` @ 30fps, `4.5s` cycle) Rive ambient sheen (`assets/ui/vfx/title_sheen_sheet.png`) clipped directly to the `SUMMER`/`NIGHTS` title glyphs (skipped under Reduce Motion).
* **Timer Glide Intro:** Center countdown (`scale 1.6x`, 2.5s hold) glides (0.85s) into top-right anchor.
* **Overtime HUD:** Pulsing crimson `[ OVERTIME ]` badge, red score burn feedback, and bankruptcy recap subtitle.
* **Victory Recap ("SUMMER'S OVER"):**
  * *Title:* Single-line 56px EN / 50px KR Cyber Gold with 10px shadow outline.
  * *Subtitle:* 14px EN / 15px KR off-white with 2px outline.
  * *Divider:* Twin 48x1.5px amber hairlines flanking 11px diamond symbol `◇` with calm looping gold Rive halo pulse (`toast_burst_sheet.png`, `0.85×`, skipped under Reduce Motion).
  * *Milestone Tag:* 12px EN / 13px KR Neon Cyan with 4px shadow outline.
  * *Telemetry Grid (344px):* Levels Cleared (`6 / 6`), Clear Time (`MM:SS`), Final Score climax (22px EN / 19px KR Cyber Gold).
  * *Buttons (344px):* Dual 160x44px buttons (`[ PLAY AGAIN ]`, `[ MAIN MENU ]`) with 24px gap.

### Boot Splash
* **Mode:** Launches in fullscreen with dark background `Color(0.02, 0.01, 0.05, 1)`.
* **Sequence:** Monochrome Godot logo with gold lettering, progressively tracing 2px border over 3.0s.

## 5. Procedural Expressions & Effects
* **Sun Face:** 128x128 procedural texture with 4px outline.
* **Overtime Shock:** Contracted pill eyes, arched brows, open jaw, and temple sweat droplet.
* **Coronal Halo:** Additive coronal glow and heat ripples (`god_rays.gdshader`).
* **Post-Processing:** `retro_postprocess.gdshader` on Layer 0 (behind HUD Layer 10).
* **Retro Filters:** Retro Colors, Dithering, PS1 Shading, Heatwave 1984.
* **Celestial Beach Clouds:** Procedural low-poly clouds at Sun depth (Z = -38) with toon lighting synced to sky color.
