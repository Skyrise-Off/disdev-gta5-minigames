# Contributing

Thanks for helping. Small and focused changes are the easiest to accept.

- **Bug:** [report a problem](https://github.com/Skyrise-Off/gta5-minigames/issues/new?template=report-problem.yml).
- **Tested an experimental minigame?** [Tell us how it went](https://github.com/Skyrise-Off/gta5-minigames/issues/new?template=in-game-check.yml), even when it works: it is how they leave the experimental status.
- **Question:** open a ticket on our [Discord](https://discord.gg/DrSNm7w7tP).

## Rules for code

1. **Nothing of the game in the repository.** No `.ytd`, `.gfx`, `.awc`, `.ycd`, recordings, screenshots of game textures used as assets. Load everything by name from the player's game.
2. **No code copied** from the game's decompiled scripts or from projects without a compatible licence (GPL, no licence, non-commercial). Names and values are facts and can be used; cite where you read them in the minigame's page.
3. **Faithful or not at all.** A minigame that cannot be made faithful goes to [docs/planned.md](docs/planned.md) with the research done, not into the code.
4. **Standalone and light.** No framework or library dependency; nothing runs while no minigame is on screen; free every movie, texture, sound, prop and effect at the end and on resource stop.
5. **Style.** English names and comments, 4 spaces, the [StyLua](https://github.com/JohnnyMorganz/StyLua) settings of `stylua.toml`, the licence header at the top of every Lua file.
6. **Rules without natives** go to `disdev_minigames/shared/rules/` with a test in `tests/run.lua` (`lua tests/run.lua`, Lua 5.4).
7. **Docs.** A new minigame comes with its page in `docs/minigames/`: where the game uses it and why, the animations, how the movie is driven, the game build, its status.

Each pull request says how it was tested (in game: game build, keyboard or controller).

Everyone taking part follows our [code of conduct](CODE_OF_CONDUCT.md).
