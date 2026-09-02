# MouseFinder

MouseFinder is a lightweight World of Warcraft addon that draws a clear, customizable circle around your mouse cursor so it’s easier to spot in busy encounters, while streaming, or when recording. It replaces the previous WeakAura-based solution with a small, dependency-free addon.

- Language: Lua
- License: GNU GPL v3.0
- Repo: https://github.com/KaviiaVT/MouseFinder

## Features
- Draws a circle around the mouse cursor.
- Lightweight and dependency-free.
- Customizable size, color, and alpha (transparency).
- Line thickness set in pixels, independent of the circle diameter.
- In-game options panel (Escape > Options > AddOns > MouseFinder), including a colour picker.
- Optional combat-only mode.

## Installation
1. Download or clone this repository.
2. Place the `MouseFinder` folder into your World of Warcraft `Interface/AddOns/` folder:
   Interface/AddOns/MouseFinder/
3. Start WoW or run `/reload` in-game.
4. Enable the addon in the AddOn list on the character select screen or in-game.

### Upgrading from 1.1 or earlier
- Fully exit and restart the game rather than using `/reload`. 1.2 adds a second Lua
  file (`options.lua`), and WoW builds an addon file list at startup, so a reload alone
  will not pick it up.
- If you update by copying files over an existing install rather than replacing the
  folder, delete the leftover `Media/Circle_White.tga`. Nothing references it from 1.2
  onward; it is harmless, just dead weight.
- Your settings carry across automatically on first load. `startAlpha` becomes
  `opacity`, the dead `alwaysVisible` and `hollow` keys are cleared, and line thickness
  is derived from your existing circle size so the ring keeps the width it had.
- The circle draws about 7% larger at the same Circle size setting. The old texture had
  padding baked into it, so the setting always drew a circle smaller than the number
  suggested. It is accurate now; lower the size by ~7% to match exactly how it looked.

## Usage overview

### Options panel
Typing `/mf` with no arguments opens the options panel. You can also reach it through
Escape > Options > AddOns > MouseFinder, or by searching the options window.

The panel exposes every setting: Enabled, Only in combat, Circle size, Line thickness,
Opacity, and a Circle colour button that opens the standard colour picker.

### Slash commands
The addon registers two slash commands:
- `/mousefinder`
- `/mf`

Every setting is available both in the panel and as a slash command; the two stay in
sync, so changing one immediately updates the other.

When the addon loads it initializes saved settings in `MouseFinderDB` and the circle
appears immediately, following the cursor.

## Command reference (full syntax)

- `/mf` or `/mousefinder` with no arguments
  - Opens the in-game options panel.

- `/mf toggle`
  - Description: Toggle the addon on/off (controls `enabled`).
  - Effect: Flips the enabled state, shows or hides the circle, and saves to `MouseFinderDB.enabled`.
  - Example: `/mf toggle`
  - Example chat output: `MouseFinder enabled: true`

- `/mf combat`
  - Description: Toggle combat-only mode on/off (controls `onlyCombat`).
  - Effect: When on, the circle is hidden unless you are in combat. Saves to `MouseFinderDB.onlyCombat`.
  - Example: `/mf combat`
  - Example chat output: `MouseFinder onlyCombat: true`

- `/mf size N`
  - Description: Set the diameter (size) of the circle in pixels (integer).
  - Arguments: `N` — integer (e.g., `64`, `128`, `256`).
  - Effect: Updates `MouseFinderDB.circleSize`.
  - Example: `/mf size 256`
  - Example chat output: `MouseFinder circleSize: 256`

- `/mf thickness N`
  - Description: Set the width of the ring in pixels (`lineThickness`).
  - Arguments: `N` — integer, typically 1-30.
  - Effect: Updates `MouseFinderDB.lineThickness`. The thickness is absolute, so it
    stays the same whether the circle is 20 px or 200 px across.
  - Example: `/mf thickness 8`
  - Example chat output: `MouseFinder lineThickness: 8`
  - If the line is half the circle size or more, the hole closes and you get a solid dot.

- `/mf alpha N`
  - Description: Set the circle's alpha (opacity).
  - Arguments: `N` — number between 0 (invisible) and 1 (fully opaque).
  - Effect: Updates `MouseFinderDB.opacity` and applies it immediately.
  - Example: `/mf alpha 0.8`
  - Example chat output: `MouseFinder opacity: 0.8`

- `/mf color r g b`
  - Description: Set the circle color using RGB components (each 0–1 float).
  - Arguments: `r` `g` `b` — numbers between 0 and 1. (e.g., `1 0 0` for red, `0 1 0` for green)
  - Effect: Updates `MouseFinderDB.color` and applies the color immediately.
  - Example: `/mf color 1 0 0` (sets color to red)
  - If you prefer 0–255 values, convert by dividing by 255 (e.g., `255 128 0` -> `1 0.50196 0`).
  - Usage error message: `Usage: /mf color r g b  (values 0-1)`
  - The options panel colour picker is usually easier than this command.

- Unknown args
  - Prints usage: `/mf  (opens options) | toggle | combat | size N | thickness N | alpha N | color r g b`

## Defaults
These are the defaults applied on first run (or if a saved variable is missing):

- enabled: true
- onlyCombat: false
- circleSize: 50
- lineThickness: 5
- opacity: 1.0
- color: {1, 1, 1} (white)

Note: `startAlpha` was renamed to `opacity` in 1.2. The old name came from a fade mode
that never shipped and had only ever meant opacity; your saved value is carried across
automatically on first load. The dead `alwaysVisible` and `hollow` keys, removed in 1.1,
are also cleared from saved variables at that point.

## Saved variables
- Saved table name: `MouseFinderDB` (stored in your SavedVariables file for this addon).
- Location: `WTF/Account/<AccountName>/SavedVariables/MouseFinder.lua` (or `SavedVariables` in the character or account folder depending on your WoW client setup).
- Changes done via the options panel or slash commands are persisted to `MouseFinderDB`.

## Examples
- Toggle the addon on/off:
  - `/mf toggle`
- Only show the circle while in combat:
  - `/mf combat`
- Make the circle 128 pixels across:
  - `/mf size 128`
- Give it a thicker line without changing its size:
  - `/mf thickness 10`
- Make the circle orange (approx) using 0–1 floats:
  - `/mf color 1 0.5 0`
- Make the circle slightly transparent:
  - `/mf alpha 0.6`

All changes apply immediately; no `/reload` is required.

## Limitations & notes
- The ring is drawn as a filled disc (`Media/Disc_White.tga`) with a circular hole punched
  through it by a mask texture (`Media/Hole_Mask.tga`). The disc is the frame size and the
  mask is the inner diameter, which is what lets thickness be set in absolute pixels.
  Both textures are generated from the circle equation, so they are exactly round.
- Because the mask is what forms the inner edge, replacing the media with hand-drawn art
  will work but only if both files keep the same geometry.
- The circle is drawn at the `TOOLTIP` frame strata, so it sits above most of the UI.

## Development & Contributing
- Contributions, bug reports, and feature requests are welcome. Please open an issue or a pull request.
- If you add features, keep saved-variable keys backward-compatible where possible.
- The two textures in `Media/` are generated, not hand-drawn. Run `perl tools/gen_shapes.pl`
  to regenerate them; see the header comment for parameters. Do not edit them by hand.
- All configuration changes should go through the `Set()` helper in `mouse_finder.lua`, which persists the value and re-applies it in one step. This is what keeps the options panel and slash commands in sync.
- When changing the code, keep the interface simple and document any new slash commands in this README.

## Troubleshooting
- If the circle does not appear:
  - Ensure the addon is enabled in the AddOns list.
  - Check that "Enabled" is ticked in the options panel, and that "Only in combat" is not unexpectedly on.
  - Run `/reload`.
  - Verify `MouseFinderDB` saved variables (remove or rename to reset to defaults).
- If chat shows usage errors for a command, double-check argument format (e.g., color uses 0–1 floats).

## Changelog
- 2026-09-01 — Derive line thickness from the saved circle size when upgrading, so
               existing users keep the ring width they had. Without this anyone on
               circleSize 256, the 1.0 default, would have dropped from a 25px line
               to the 5px default.

- 2026-09-01 — Renamed the `startAlpha` saved variable to `opacity`, migrating the
               existing value on load. Cleared the dead `alwaysVisible` and
               `hollow` keys from saved variables.
               Textures are now generated by `tools/gen_shapes.pl` and tracked in
               git; added .gitattributes so line-ending conversion cannot corrupt
               them.

- 2026-09-01 — Replaced the hand-drawn ring texture with generated geometry. The old
               art was 4% out of round and its line varied 29.5% in width; both are
               now exact.
               Line thickness is a new setting, in absolute pixels, independent of
               circle size. The ring is a masked disc rather than a fixed image, so
               thickness and diameter are set separately at runtime.
               Media/Circle_White.tga is replaced by Disc_White.tga + Hole_Mask.tga.

- 2026-09-01 — Updated for WoW 12.1.0 (Interface 120100).
               Added an in-game options panel built on the modern Settings API,
               including a colour picker for the circle colour.
               Fixed `/mf toggle`, which previously saved the setting but never
               actually hid the circle.
               Removed the `alwaysVisible` and `hollow` settings, which were stored
               but had no effect. `/mf always` is replaced by `/mf combat`.
               Cursor position now uses `GetEffectiveScale`, fixing placement at
               non-default UI scales.

- 2026-01-26 — Update initial Circle size to be smaller (default: circleSize = 50)
               Removed .vs directory from files and added .gitignore
               Made default circle thicker for better visibility

- 2026-01-01 — Initial public release (defaults: alwaysVisible = true, circleSize = 256, white color, alpha = 1.0).

## License
This project is licensed under the GNU General Public License v3.0 (GPL-3.0). See `LICENSE` for details.
