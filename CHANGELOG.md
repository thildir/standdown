# Changelog

## 0.2.0 - 2026-12-02
- Options panel in Options → AddOns → Standdown: lock, position X/Y, text size, font and background opacity.
- Each value has a slider, a box for typing an exact value and its own Reset button.
- Reset all puts everything except Lock back to the defaults.
- Fonts: the game's own, plus LibSharedMedia-3.0 fonts if another addon provides the library. No new dependency.
- `/standdown` opens the options. `/standdown move` unlocks or locks the box. `/standdown reset` is unchanged. `/standdown help` lists the commands.
- The lock state is now saved between sessions.
- Your box position from 0.1.x is kept.
- README: link to the releases page.

## 0.1.1 - 2026-12-01
- Install notes: restart the game after installing; `/reload` does not load a new addon.
- The release zip now includes the license.

## 0.1.0 - 2026-12-01
- First release.
- A small movable box that counts down your PvP flag (`PvP 4:32`).
- Shown only while a flag timer is running. Turns green for the last minute.
- `/standdown` lists the commands: `unlock`, `lock` and `reset`.
- A dummy box is shown while the box is unlocked and no timer is running.
