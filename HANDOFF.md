# HANDOFF.md

## Completed
- Moved the add-on from the Windower folder into this repository, with a test and project notes.
- 1.1: five wrong-title bugs fixed, with tests. Copied to the installed folder.
- 1.4: shows "None" where there is no music.
- 1.5: a reload no longer re-applies an old music change over MountMuzzle's. Copied to the installed folder. It assumes `last_incoming` returns the server's own packet (not checked in-game).

## Current State
- On `main`, pushed to GitHub. Not verified in-game.
- The installed copy is `Windower4/addons/nowplaying/` in the Lumoria prefix (`/mnt/Games/Lumoria/pfx/drive_c/`). It is a copy: after a change, copy `nowplaying/nowplaying.lua` there and run `//lua reload nowplaying`.

## Next Step
- The owner checks position saving and titles in-game (`TASKS.md`). Code: `nowplaying/nowplaying.lua`.

## Cutscene music (researched, not built)
- Event scripts name the tracks: opcode `0x5C` (byte 2: music slot; next 2 bytes: `0x8000` + index in the block's constants). Format: github.com/atom0s/XiEvents.
- Event files are under `FINAL FANTASY XI/` in the prefix's PlayOnline folder; zone 80 is `ROM/20/17.DAT`, zone 82 `ROM/20/19.DAT`. A byte search of both finds plausible tracks.
- Open: getting the running event's ID from packets, zone to file for all zones, and events with several tracks (the script position is not visible).
