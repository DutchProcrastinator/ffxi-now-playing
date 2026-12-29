# HANDOFF.md

## Completed
- Moved the add-on from the Windower folder into this repository, with a test and project notes.
- 1.1: five wrong-title bugs fixed, with tests. Copied to the installed folder.
- 1.4: shows "None" where there is no music.
- 1.5: a reload no longer re-applies an old music change over MountMuzzle's. Copied to the installed folder. It assumes `last_incoming` returns the server's own packet (not checked in-game).

## Current State
- 1.6: cutscene titles from the event files (file ID `5820 + zone`, or `84735 + zone` from zone 256; checked for all zones). Copied to the installed folder.
- On `main`, pushed to GitHub. 1.6 showed "None" in a cutscene in-game (the owner).
- 1.7: takes the music from any actor's script under the event ID (reproduced with the real zone 82 files), and logs events to `data/events.log`. Copied to the installed folder. The log of a real cutscene (zone 82, event 203) confirmed this was the cause: the named actor has no script. Title on screen not yet confirmed.
- The installed copy is `Windower4/addons/nowplaying/` in the Lumoria prefix (`/mnt/Games/Lumoria/pfx/drive_c/`). It is a copy: after a change, copy `nowplaying/nowplaying.lua` there and run `//lua reload nowplaying`.

## Next Step
- After `//lua reload nowplaying`, read `data/events.log` in the installed folder: it records the last event packets, even after the cutscene. Remove the logging once cutscene titles work.
- The owner checks position saving and titles in-game (`TASKS.md`). Code: `nowplaying/nowplaying.lua`.
