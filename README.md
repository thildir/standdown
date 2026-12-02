# Standdown - PvP flag countdown

A small movable box that counts down your PvP flag. It shows only while a timer is running, so you can see when you are clear.

Made for **WoW Forever** (interface 16001). No dependencies. Uses LibSharedMedia fonts if another addon already provides them.

## Install

1. [Download the latest release](https://github.com/thildir/standdown/releases) and unzip it.
2. Put the `Standdown` folder in `World of Warcraft\_forever_\Interface\AddOns\`.
3. Restart the game. A new addon only loads when the game starts; `/reload` is not enough.

## Use

Type `/standdown` or go to **Options → AddOns → Standdown**. There you can set:

- Lock (untick to drag the box with the mouse)
- Position X and Y
- Text size (the box grows with the text)
- Font (the game's own, plus LibSharedMedia fonts if you have them)
- Background opacity

Each value has a slider, a box where you can type an exact value (press Enter), and its own Reset button. **Reset all** puts everything except Lock back to the defaults, so you can see where the box ends up.

| Command | What it does |
|---|---|
| `/standdown` | Open the options. |
| `/standdown move` | Unlock the box so you can drag it, or lock it again. A dummy box is shown if no timer is running. |
| `/standdown reset` | Put the box back in the default place. |
| `/standdown help` | Show the list of commands. |

The text is red while the timer runs and turns green for the last minute. The box hides itself when you have no timer.

## Notes

- The box reads the game's own PvP timer (`GetPVPTimer`), so it follows whatever sets your flag.
- If it does not appear while you have a timer, please open an issue with your game version and the error from BugSack, if any.

## AI disclosure

This addon was written with help from AI (Claude by Anthropic).

## License

MIT, see `LICENSE`.
