# Accessory Companions — headless game-scenario tests

Real game scripts on modern-bb-engine through `~/projects/bbm/bbtales` (see its README), the mod
zipped from this working tree. `AC-KB<n>` = `KNOWN_BUGS.md`.

```bash
cd ~/projects/bbm/bbtales
./bbtales.py -j 6 ../mods/AC/tales/tale_*.nut       # 40 tests (2 skip: ru only), ~25 s
./bbtales.py --lang ru ../mods/AC/tales/tale_ru.nut
```

Exit code 1 while AC-KB1 is open: `reforged::AC-KB1` and the Reach assert of `reforged::AC-KB2` fail.

- `tale_smoke.nut` + `tale_core.nut` — vanilla + frameworks: tame a direwolf (Tame is a ~3% roll at 1 HP,
  retried on fresh wolves), keep the collar through a save, unleash it next battle, leash back;
  KB2 (a tamed Nachzehrer feasts and grows like a wild one).
- `tale_smoke_reforged.nut` + `tale_reforged.nut` — Reforged 0.9.3: KB1 (Reach of every companion type
  vs the Reforged beast of its kind), KB2 again (size, HP and Reach growth), Unleash's nested tooltip.
- `tale_no_stdlib.nut` — KB3 (fixed in 2.1): Tame's hit chance without stdlib.
- `tale_foreign.nut` + `mod_ac_foreign_pet/` — another mod's companion collar (as Pandora's Hobby's dreadwolf)
  keeps its own `create`: name, ID, value.
- `tale_ru.nut` — the Unleash skill names the companion in Russian, a recipe's title follows the name.
- `tale_craft.nut` — Pandora's Hobby: a recipe eating companions passes on a name, half the levels and an earned
  quirk; its dreadwolf grows, keeps it through a save, unleashed has its gains and quirks.
- `tale_saves.nut` — companions saved under AC 1.26, 2.0, 2.1 and 2.2 load under this one as they were
  (`// stages:`).
- `tale_saves_pandora.nut` — a dreadwolf an older AC broke loads named, a companion of level 1.
- `tale_saves_without.nut` — a dreadwolf grown under AC loads with AC removed, our direwolf as a vanilla wardog
  with a clean name.
- `probe_names.nut` — shots of a collar's tooltip with long names (`--env app`): 24 letters fit its title's line.
- `lib/helpers.nut` — `::ACT`: collars made as Tame makes them (`wardog_item.setType`), unleashed
  through the real `actives.unleash_companion` skill.

Packed and `--isolate` agree (checked 2026-11-12).

Not covered: Hardened (KB2 was reported with it; not installed), level-ups of our own companions in battle, the UI
beyond the collar's tooltip.
