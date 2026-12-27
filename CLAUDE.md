# CLAUDE.md

Hackflow's mods, one repo, each mod in its own subdirectory. It lives in `mods/` of the workshop:
how mods are built, tested and debugged is in its `../AGENTS.md`, what is where in `../MAP.md`.

## Commits

A `<abbr>:` prefix (`ap:`, `ff:`) names the mod a commit changes. Commits to docs and scripts have
none: the subject starts with a verb.

## Build commands

`make TASK` in a mod is `../../bb.py TASK`. A mod's `Makefile` declares MOD_NAME, TAG_NAME, SOURCES,
URL (Nexus), DISCORD (threads) and INCLUDES (dirs of `_includes/` it takes); its own checks are in
its `tasks.py`, those common to all mods here in `tasks.py` beside this file. In this dir:

```bash
make install        # Reinstall the mods already installed whose sources changed
make status         # Mods with unreleased commits or uncommitted changes
make cl             # Their unreleased commits
```

Settings are in `.env` here: `DATA_DIR`, `LOG_FILE`, `NEXUSMODS_KEY`; see `.env.sample`.

GitHub Actions make the release zip from a checkout of this repo alone, by the second part of
`Makefile.common`.

See `nicknames/mocks.nut` and `nicknames/test.nut` for a full example of a well-tested mod.

## Live game

To inspect the state of the user's running game (positions, items, skills, AP), query it with
`live_console/live.py sq|js '<code>'`. Queries, the watcher and live
patches (hotfixes into a running game): `live_console/LIVE.md`. Before a live patch, subscribe to
that game's events with `live.py --notify` (LIVE.md, "The watcher").

## README

- A mod not on Nexus yet has `...` for its own link (`[NexusMods]: ...`), never another mod's page.

## Releasing a mod

The steps, Nexus upload and Discord announcements: `_docs/releasing.md`; screenshots:
`_docs/screenshots.md`. Posting to Nexus or Discord is outward-facing: show the text and get the
user's go-ahead first.

## Utility Scripts

- `hookify.py` — converts old "copy and edit" mod files to Modern Hooks style
- `migrate_hooks.py` — converts Adam's hooks format to Modern Hooks format
