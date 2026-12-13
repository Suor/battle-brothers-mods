# CLAUDE.md

This directory is the `hackflows_translations` mod — a collection of Russian Rosetta translations for 3rdparty Battle Brothers mods that don't ship their own Russian localization.

## Adding a New Mod Translation

1. Generate boilerplate: `cd ~/projects/bbm/3rdparty/<mod_dir> && rosetta -lru . > ~/projects/bbm/mods/translations/hackflows_translations/<name>.nut`
2. Fill translations in the generated file.
3. Add `::include("hackflows_translations/<name>");` to `scripts/!mods_preload/mod_hackflows_translations.nut`.
4. Add `rosetta -qc hackflows_translations/<name>.nut ~/projects/bbm/3rdparty/<mod_dir>` to `Makefile`'s `check` target.

To validate a single file: `rosetta -qc hackflows_translations/<file>.nut ~/projects/bbm/3rdparty/<mod_dir>`

## Resources

- `TODO.md` — mods that still need translation and their string counts
- [`../../rosetta/TRANSLATING.md`](../../rosetta/TRANSLATING.md) — full Rosetta guide (patterns, plural forms, capture types, terminology and style)
- [`../../rosetta/TRANSLATING_RU.md`](../../rosetta/TRANSLATING_RU.md) — Russian glossary and conventions
