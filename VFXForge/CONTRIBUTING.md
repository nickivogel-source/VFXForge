# Contributing to VFXForge

Thanks for wanting to help!

- **Bugs / ideas:** open an issue. For bugs, say what you did, what you expected and what happened (a short clip helps a lot).
- **Pull requests:** keep them focused on one thing. New effects go in `src/Effects/`, new presets in `src/Presets.luau`.
- **Style:** `--!strict` Luau, tabs, one effect per file. Every effect takes `(cframe, options)` and returns a `Handle`.
- **Cleanup rule:** everything an effect creates must be added to its handle. No leftover parts or connections.
- **Performance:** spawn parts through `Util.newPart` and respect `Util.budget` so the global limit works.
- Test your change in Studio (Play Solo) before opening the PR.
