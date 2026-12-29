# ffxi-now-playing

NowPlaying, a [Windower 4](https://www.windower.net/) add-on for Final Fantasy XI that shows the title of the current music track as text on screen.

- Drag the text to move it. The position is saved and kept after a restart.
- The position is the middle of the text, so longer and shorter titles stay in the same place.
- The text stays on screen while you change zones.
- Where there is no music, it shows "None".
- Transparent background, nothing in the chat log. Same text style as the BarFiller XP bar.
- Track names come from Windower's own `res/music.lua`.

## Install
Copy the `nowplaying` folder into `Windower4/addons`, then type in game:

    //lua load nowplaying

To load it at every start, add `lua load nowplaying` to `Windower4/scripts/init.txt`.

## Commands
- `//np hide` and `//np show` turn the text off and on.

Font, size, colors and position (`center`) are in `addons/nowplaying/data/settings.xml`; `display` > `pos` is overwritten by the add-on. A character's own section, made when the add-on runs for that character, overrides `<global>`: edit the values there. Run `//lua reload nowplaying` right after editing it.

## How it picks the track
The server sends the zone's music on arrival (packet `0x00A`) and sends changes (packet `0x05F`). The add-on combines these with what your character is doing: day or night, solo or party fight, riding, knocked out, fishing, Mog House.

- While riding it follows the setting of the MountMuzzle add-on, if you have it. The add-on can't tell whether MountMuzzle is loaded: if you have it installed but don't load it, set `mountmuzzle` to `false` in `settings.xml`.
- The songs of the current zone are kept in `data/state.txt`, so a reload doesn't lose them. When first loaded in the middle of a zone, it doesn't know about earlier music changes there.
- Music that only the game client starts, as in many cutscenes, may show the wrong title: the add-on then shows the zone's music.

**Status:** tested with a stand-in Windower. Not yet verified in-game.

## Development
    luajit tests/test_nowplaying.lua

Project notes: [AGENTS.md](AGENTS.md), [TASKS.md](TASKS.md), [DECISIONS.md](DECISIONS.md), [HANDOFF.md](HANDOFF.md).

## License
GPL-3.0-or-later, see [LICENSE](LICENSE).
