# TASKS.md — Project State & Continuity Tracker

## Current Focus
- Windower review of https://github.com/Windower/Lua/pull/2627.

## Immediate Next Steps
- None.

## Active Bugs / Blockers
- None.

## Bug hunt leads (2026-12-30, unproven)
- A zone with battle music 0 shows "None" in fights; what the game plays then is not checked.
- A script is cut off at the next event's start; jumps into other code are not followed.
- Not covered: real packet parsing (needs Windower's `pack`; the field names were compared with `libs/packets/fields.lua`), MountMuzzle's `custom` muzzle in-game.
- A cutscene status without a new event packet would reuse the last event's titles; no such case is known.
- Checked without findings: all 299 real event files parse without errors, fishing statuses match `res/statuses.lua`, the settings library reloads each character's section at login.

## Recently Completed
- [2026-12-30] Checked in-game (the owner): 1.11 writes the character's state file and the title stays after a reload (one client; two at once not checked).
- [2026-12-30] README screenshot, cropped to the title only.
- [2026-12-30] Checked in-game (the owner): "None" in a zone with no music, fight music during a fight, then "None" again.
- [2026-12-30] 1.11: one state file per character, so another client can't overwrite it (stand-in Windower only).
- [2026-12-30] 1.10: fixed titles that never play in scripts where plain data looked like the music instruction (checked against all real event files, not in-game).
- [2026-12-30] Checked in-game (the owner): following MountMuzzle while riding, also after a reload.
- [2026-12-29] Checked in-game (the owner): look, zoning, position, titles (zone, night, solo and trust fights, riding, Mog House) and a reload in a cutscene. This replaces the "not yet checked" notes below for those.
- [2026-12-29] 1.9: fixed a reload during a cutscene taking an older menu or event, also after the packet counter wraps (not checked in-game).
- [2026-12-29] 1.8: a cutscene title checked in-game (matched); temporary log removed.
- [2026-12-29] 1.7: cutscene music found in any actor's script for the event; cutscene log (not yet checked in-game).
- [2026-12-29] 1.6: cutscene titles from the event files (not yet checked in-game).
- [2026-12-29] 1.5: fixed a wrong title after a reload when MountMuzzle had rewritten or injected a music change (not yet checked in-game).
- [2026-12-29] 1.4: shows "None" where there is no music (not yet checked in-game).
- [2026-12-29] 1.3: XP bar's text style, title shown in cutscenes (not yet checked in-game).
- [2026-12-29] 1.2: text stays up while zoning, position is its middle (not yet checked in-game).
- [2026-12-29] 1.1: fixed wrong titles after a reload, while crafting or sitting, and with MountMuzzle (not yet checked in-game).
- [2026-12-29] Initialized project scaffold and repository.
- [2026-12-29] Add-on written, with a transparent background (tested with a stand-in Windower).
