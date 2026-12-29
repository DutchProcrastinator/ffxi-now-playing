# HANDOFF.md

## Completed
- Moved the add-on from the Windower folder into this repository, with a test and project notes.
- 1.1: five wrong-title bugs fixed, with tests. Copied to the installed folder.
- 1.4: shows "None" where there is no music.
- 1.5: a reload no longer re-applies an old music change over MountMuzzle's. Copied to the installed folder. It assumes `last_incoming` returns the server's own packet (not checked in-game).

## Current State
- 1.6: cutscene titles from the event files (file ID `5820 + zone`, or `84735 + zone` from zone 256; checked for all zones). Copied to the installed folder.
- On `main`, pushed to GitHub. Not verified in-game.
- The installed copy is `Windower4/addons/nowplaying/` in the Lumoria prefix (`/mnt/Games/Lumoria/pfx/drive_c/`). It is a copy: after a change, copy `nowplaying/nowplaying.lua` there and run `//lua reload nowplaying`.

## Next Step
- The owner checks position saving and titles in-game (`TASKS.md`). Code: `nowplaying/nowplaying.lua`.
