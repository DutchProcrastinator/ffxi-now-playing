# HANDOFF.md

## Completed
- Moved the add-on from the Windower folder into this repository, with a test and project notes.
- 1.1: five wrong-title bugs fixed, with tests. Copied to the installed folder.
- 1.4: shows "None" where there is no music.
- 1.5: a reload no longer re-applies an old music change over MountMuzzle's. Copied to the installed folder. It assumes `last_incoming` returns the server's own packet (not checked in-game).

## Current State
- 1.6: cutscene titles from the event files (file ID `5820 + zone`, or `84735 + zone` from zone 256; checked for all zones). Copied to the installed folder.
- On `main`, pushed to GitHub. 1.6 showed "None" in a cutscene in-game (the owner).
- 1.7: takes the music from any actor's script under the event ID (reproduced with the real zone 82 files), Copied to the installed folder. The log of a real cutscene (zone 82, event 203) confirmed this was the cause: the named actor has no script. The owner confirmed the title matched.
- 1.8: the temporary event log is removed. Copied to the installed folder.
- 1.9: a reload during a cutscene ignores events older than the zone packet and handles the sequence counter wrapping (stand-in Windower only). Copied to the installed folder.
- The installed copy is `Windower4/addons/nowplaying/` in the Lumoria prefix (`/mnt/Games/Lumoria/pfx/drive_c/`). It is a copy: after a change, copy `nowplaying/nowplaying.lua` there and run `//lua reload nowplaying`.
- 1.10: a slot byte of `0x80`/`0x81` is no longer read as music (537 scripts in the real files showed titles they never set). Stand-in Windower and real event files only. Copied to the installed folder.

- 1.11: the zone songs are kept in `data/state_<player ID>.txt`, one per character. Stand-in Windower only. Copied to the installed folder; an old `data/state.txt` is no longer read.

## Next Step
- The owner checked look, position, titles and a cutscene reload in-game. Left: a README screenshot (`TASKS.md`), waiting for a `//screenshot png` from the game (the existing ones hide the text). They are in `Windower4/screenshots/` in the Lumoria prefix. "None" was checked in-game too. Code: `nowplaying/nowplaying.lua`.
