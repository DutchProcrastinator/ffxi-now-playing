# DECISIONS.md — Architecture Decision Log

- [2026-12-30] The copy submitted to Windower is BSD 3-clause, as their repository requires; this repository stays GPL-3.0. Credits AI and the FFXIV Orchestrion plug-in (only its now-playing part; no music replacing) — the owner asked.
- [2026-12-30] The music instruction is `0x5C` with a slot byte of exactly 0 or 1. Accepting `0x80`/`0x81` read references to constant 92 as music: in the real files all such matches were operand lists.
- [2026-12-29] A reload during a cutscene orders packets by their 16-bit sequence number, within half a round of the zone packet. An event more than 32768 packets after arrival is not found, and the title is then the arrival's or the zone's.
- [2026-12-29] An event ID is shared by every actor in a scene: if the named actor's script has no music, the others' scripts are used. May show a title for an unrelated event with the same ID.
- [2026-12-29] Cutscene titles come from the zone's event file (opcode `0x5C`, slots 0 and 1), found by searching the script's bytes, not running it. Several tracks are all shown; the zone's own songs are left out when there are others. Replaces the "can't be detected" note below.
- [2026-12-29] No music (track 0, or MountMuzzle's silence) shows as "None" instead of hiding the text — the owner's choice.
- [2026-12-29] The title stays up in cutscenes, although their own music can't be detected — the owner's choice.
- [2026-12-29] Font, color and outline copy the BarFiller XP bar (replaces the black outline) — the owner asked for the same font.
- [2026-12-29] The saved position is the middle of the text (`center`), so title length doesn't move it. A position from 1.1 or older is not converted: drag once.
- [2026-12-29] The old title stays up while zoning — the owner asked for no blinking.
- [2026-12-29] A reload restores the zone's songs from `data/state.txt` (since 1.11 one `data/state_<player ID>.txt` per character, as clients share the folder), not from the last `0x05F` alone: that may be from an earlier zone, and packets give no dependable order across zones.
- [2026-12-29] Following MountMuzzle is a setting (`mountmuzzle`): an add-on can't tell whether another one is loaded.
- [2026-12-29] Draggable on-screen text, not chat messages — the owner's choice.
- [2026-12-29] The track is worked out from packets `0x00A` and `0x05F` and the character's status, with names from Windower's `res/music.lua`.
- [2026-12-29] Transparent background with a thin black outline around the letters — the owner asked for no background.
