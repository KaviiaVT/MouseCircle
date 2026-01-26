# MouseFinder

MouseFinder is a lightweight World of Warcraft addon that draws a clear, customizable circle around your mouse cursor so it’s easier to spot in busy encounters, while streaming, or when recording. It replaces the previous WeakAura-based solution with a small, dependency-free addon.

- Language: Lua
- License: GNU GPL v3.0
- Repo: https://github.com/KaviiaVT/MouseFinder

## Features
- Draws a circle around the mouse cursor.
- Lightweight and dependency-free.
- Customizable size, color, and alpha (transparency).
- Option to keep the circle always visible or controlled by combat state (saved variables).
- Uses a texture in the `Media/` folder.

## Installation
1. Download or clone this repository.
2. Place the `MouseFinder` folder into your World of Warcraft `Interface/AddOns/` folder:
   Interface/AddOns/MouseFinder/
3. Start WoW or run `/reload` in-game.
4. Enable the addon in the AddOn list on the character select screen or in-game.

## Usage overview
The addon registers two slash commands:
- `/mousefinder`
- `/mf`

Type `/mf` or `/mousefinder` followed by a subcommand to configure the addon.

When the addon loads it initializes saved settings in `MouseFinderDB`. If `alwaysVisible` is enabled (default), the circle will appear immediately and follow the cursor.

## Command reference (full syntax)

- `/mf toggle`
  - Description: Toggle the addon on/off (controls `enabled`).
  - Effect: Flips the enabled state and saves it to `MouseFinderDB.enabled`.
  - Example: `/mf toggle`
  - Example chat output: `MouseFinder enabled: true`

- `/mf always`
  - Description: Toggle always-visible mode on/off (controls `alwaysVisible`).
  - Effect: If turned on, the circle is shown persistently and follows the cursor. Saves to `MouseFinderDB.alwaysVisible`.
  - Example: `/mf always`
  - Example chat output: `MouseFinder alwaysVisible: true`

- `/mf size N`
  - Description: Set the diameter (size) of the circle in pixels (integer).
  - Arguments: `N` — integer (e.g., `64`, `128`, `256`).
  - Effect: Updates `MouseFinderDB.circleSize`.
  - Example: `/mf size 256`
  - Example chat output: `MouseFinder circleSize: 256`

- `/mf color r g b`
  - Description: Set the circle color using RGB components (each 0–1 float).
  - Arguments: `r` `g` `b` — numbers between 0 and 1. (e.g., `1 0 0` for red, `0 1 0` for green)
  - Effect: Updates `MouseFinderDB.color` and applies the color immediately.
  - Example: `/mf color 1 0 0` (sets color to red)
  - If you prefer 0–255 values, convert by dividing by 255 (e.g., `255 128 0` -> `1 0.50196 0`).
  - Usage error message: `Usage: /mf color r g b  (values 0-1)`

- `/mf alpha N`
  - Description: Set the circle's alpha (opacity).
  - Arguments: `N` — number between 0 (invisible) and 1 (fully opaque).
  - Effect: Updates `MouseFinderDB.startAlpha` and applies alpha immediately.
  - Example: `/mf alpha 0.8`
  - Example chat output: `MouseFinder startAlpha: 0.8`

- `/mf` or `/mousefinder` with no/unknown args
  - Prints usage: `/mf toggle | always | size N | color r g b | alpha N`

## Defaults
These are the defaults applied on first run (or if a saved variable is missing):

- enabled: true
- alwaysVisible: true
- onlyCombat: false
- circleSize: 256
- startAlpha: 1.0
- color: {1, 1, 1} (white)
- hollow: false

Note: `onlyCombat` and `hollow` exist in the saved data defaults but are not exposed via slash commands in the current version. They can be toggled/edited directly in the saved variables file (`MouseFinderDB`) or by adding a small config change to the addon.

## Saved variables
- Saved table name: `MouseFinderDB` (stored in your SavedVariables file for this addon).
- Location: `WTF/Account/<AccountName>/SavedVariables/MouseFinder.lua` (or `SavedVariables` in the character or account folder depending on your WoW client setup).
- Changes done via slash commands are persisted to `MouseFinderDB`.

## Examples
- Toggle the addon on/off:
  - `/mf toggle`
- Keep the circle visible or hide when toggled:
  - `/mf always`
- Make the circle 128 pixels across:
  - `/mf size 128`
- Make the circle orange (approx) using 0–1 floats:
  - `/mf color 1 0.5 0`
- Make the circle slightly transparent:
  - `/mf alpha 0.6`

After changing persistent settings you can use `/reload` to ensure full UI update, but most changes (color, alpha, size) apply immediately.

## Limitations & notes
- There is no in-game graphical options panel in the current release; configuration is via slash commands or editing `MouseFinderDB`.
- `onlyCombat` exists but currently has no dedicated slash command; the code checks `onlyCombat` if `alwaysVisible` mode is used (circle will hide outside combat if `onlyCombat = true`).
- The addon uses the texture at `Media/Circle_White.tga`. You can replace or add media if you want a different appearance.

## Development & Contributing
- Contributions, bug reports, and feature requests are welcome. Please open an issue or a pull request.
- If you add features, keep saved-variable keys backward-compatible where possible.
- When changing the code, keep the interface simple and document any new slash commands in this README.

## Troubleshooting
- If the circle does not appear:
  - Ensure the addon is enabled in the AddOns list.
  - Run `/reload`.
  - Verify `MouseFinderDB` saved variables (remove or rename to reset to defaults).
- If chat shows usage errors for a command, double-check argument format (e.g., color uses 0–1 floats).

## Changelog
- 2026-01-26 — Update initial Circle size to be smaller (default: circleSize = 50)
               Removed .vs directory from files and added .gitignore
               Made default circle thicker for better visibility

- 2026-01-01 — Initial public release (defaults: alwaysVisible = true, circleSize = 256, white color, alpha = 1.0).

## License
This project is licensed under the GNU General Public License v3.0 (GPL-3.0). See `LICENSE` for details.
