# ffxi-now-playing

NowPlaying, a [Windower 4](https://www.windower.net/) add-on for Final Fantasy XI that shows the title of the current music track as text on screen.

Inspired by the now-playing display of the Orchestrion plug-in for Final Fantasy XIV. Made using AI (Claude).

![The title text in game, showing a cutscene's two tracks](screenshot.png)

- Drag the text to move it. The position is saved and kept after a restart.
- The position is the middle of the text, so longer and shorter titles stay in the same place.
- The text stays on screen while you change zones.
- Where there is no music, it shows "None".
- In cutscenes, it shows the track named in the cutscene's script.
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
- The songs of the current zone are kept in a `data/state_<number>.txt` per character, so a reload doesn't lose them. When first loaded in the middle of a zone, it doesn't know about earlier music changes there.
- Many cutscenes start their music from a script, not from the server. The add-on reads that script from the game's event files. It can't see how far the script has got, so a cutscene with several tracks shows all of them, separated by `/`, not necessarily in the order they play.
- Where the script names no track (or the music is started some other way), the add-on shows the zone's music. An NPC menu whose script has music can show that title while the menu is open.

**Status:** tested in-game: the text's look and position, titles in a zone, at night, in fights, while riding (also following MountMuzzle), in the Mog House and in cutscenes, a reload during a cutscene, a reload in a zone keeping the title, and "None" where there is no music. Leaving out extra cutscene titles (1.10) is checked against the game's event files, not in-game.

## Development
    luajit tests/test_nowplaying.lua

Project notes: [AGENTS.md](AGENTS.md), [TASKS.md](TASKS.md), [DECISIONS.md](DECISIONS.md), [HANDOFF.md](HANDOFF.md).

## License
GPL-3.0-or-later, see [LICENSE](LICENSE).
