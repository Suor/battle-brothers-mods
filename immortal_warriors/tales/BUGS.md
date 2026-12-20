# Immortal Warriors — bugs

Collected 2026-11-11 from: a fresh full crawl of the Nexus Bugs and Posts tabs of
https://www.nexusmods.com/battlebrothers/mods/763 (`bugs.jsonl`/`posts.jsonl` in the session scratchpad, cross-checked
with `service/data/nexus_hackflow.jsonl`), per-mod Discord threads (`service/data/discord_reforged_mods.jsonl`,
`discord_legends_bbmodding_mods.jsonl`), Discord searches (`discord_search.jsonl`, `discord_help_hidden.jsonl`,
`norm/*.jsonl`), the user logs in `service/data/logs/**` (grepped for stack frames inside the mod's dirs), and the fix
history (CHANGELOG, tags with their dates, `FIX.md`, `TO_RELEASE.md`). Pure feature requests, install errors (missing
stdlib/Modern Hooks, mod unzipped) and "another mod is the culprit" threads are skipped or get one line. A Discord deep
search (2026-11-12) found nothing new: every mod's display name, short forms, id and zip name, "hackflow", hackflow's
own messages (author id; BB Modding capped at 1000 of 1772) and mentions of him in Legends, Reforged and BB Modding;
plus a sweep of the 300 newest log.html attachments not collected before (120 Legends, 120 Reforged, 60 BB Modding)
for stack frames in hackflow mods' files. Logs are in `service/tools/discord_deep/discord_logs/` (listed in its
`INDEX.md`); scripts `service/tools/discord_deep/discord_deep*.py`.

Links: Nexus posts `https://www.nexusmods.com/battlebrothers/mods/763?tab=posts&jump_to_comment=<id>`, Nexus bugs
`...?tab=bugs&issue_id=<id>`; Discord `https://discord.com/channels/<guild>/<thread>/<msg>`, guilds: Legends
547043336465154049, Reforged 1006908336991645757, BB Modding 965324395851694140. Entries from `discord_search.jsonl`
or `discord_help_hidden.jsonl` have no channel id in the data, so they are cited by file + message id.
"Fixed in X" is inferred from CHANGELOG entries plus tag dates against report dates; where the match is not
explicit it says so. Code paths are relative to `mods/`.

Headless scenario tests in this dir (`tale_*.nut`, `tale_discord_bugs*.nut`), found 2026-11-12 on the working tree
(0.2.1), also on Legends 19.4.23 / Hardened 1.26.3 / Reforged 0.9.3; overview with commands in
`~/projects/bbm/bbtales/OTHER_MODS_RESULTS.md`. "Reproduced" = a test fails now naming the bug; "passes" = regression
test green. Test ids `IW-KB<n>` are entry <n>. Code: `trait` =
`immortal_warriors/scripts/skills/traits/immortal_warrior_trait.nut`, `jar` =
`immortal_warriors/scripts/items/special/immortal_soul_jar.nut`, `preload` =
`immortal_warriors/scripts/!mods_preload/mod_immortal_warriors.nut`.

## Open

None.

## Fixed

### KB1. Lone Wolf origin starts without the soul jars (Legends, no log) — medium, reproduced on Legends, fixed 2026-11-29
- Source: Nexus post https://www.nexusmods.com/battlebrothers/mods/763?tab=posts&jump_to_comment=155637604 (2025-06-17)
- Suspected code: `immortal_warriors/scripts/!mods_preload/mod_immortal_warriors.nut:61-73` (`mods_hookBaseClass` on
  `starting_scenario.onSpawnAssets`; a scenario overriding `onSpawnAssets` without the base call may not be wrapped).
- Repro: start each origin (vanilla Lone Wolf first, Legends if available) → assert the stash holds `number` (setting) items of `immortal_soul_jar`.
- Vanilla: `origin_*.nut`, each of the 13 vanilla origins incl. Lone Wolf starts with 3 jars: not reproduced.
- Legends 19.4.23 (2026-11-12), IW-KB1: tests `legends_iw_{early_access,lone_wolf,legends_noble,legends_beggar}.nut`
  (`// mods: mod_legends==19.4.23 mod_immortal_warriors`) — `./bbtales.py ../mods/immortal_warriors/tales/tale_legends_iw_*.nut`.
  Packed and `--isolate` agree.
- Observed: `scenario.lone_wolf` and `scenario.early_access` start with 0 jars (expected 3); Legends' own
  `scenario.legends_noble` and `scenario.legends_beggar` get 3. The origin's `onSpawnAssets` is
  `mod_legends/hooks/tales/world/<origin>_scenario.nut` for the failing two and
  `scripts/!mods_preload/mod_immortal_warriors.nut` for the passing ones.
- Cause: the jars come from a `mods_hookBaseClass("tales/world/starting_scenario")` wrapper of `onSpawnAssets`
  (`mod_immortal_warriors.nut:61-73`); Legends replaces `onSpawnAssets` of every vanilla scenario with
  `mods_hookExactClass`, which lands on the leaf class and shadows the base-class wrapper. Fix: hook the leaves
  (`mods_hookDescendants`/Modern Hooks `hookTree`) or give the jars from `world_state.startNewCampaign`.
- **Fixed 2026-11-29**: the mod moved to Modern Hooks, the jars come from a `hookTree` hook; passes on Legends 19.4.23.

### IW1. Kills and battles of earlier lives are counted again on every rebirth — medium, fixed 2026-11-29
- Test: `core::IW1: deeds are counted once across rebirths`; failed packed and `--isolate`.
- Observed: 5 kills in the first life, 3 in the second → `expected 8, got 13`.
- Cause: the jar gives the new body the soul's totals (`jar` onUse: `stats.Kills += info.Kills`,
  same for Battles), then the trait's `onDeath` adds the body's whole LifetimeStats to the info
  again (`info.Kills += stats.Kills`). The jar description ("crushed N foes") and the next body's
  stats grow by all earlier lives each death. Fix: assign (`info.Kills = stats.Kills`) or add only
  what this body earned.
- **Fixed 2026-11-29**: passes code, engine and Reforged.

### IW2. "Boost Talents" keeps old rows for a bro who already levelled — low/medium, fixed 2026-11-29
- Test: `core::IW2: talents boost rerolls the rows of a brother who already levelled`; failed packed and `--isolate`.
- Observed: a level-3 bro (2 level-ups taken), `talents` = 1, jar used:
  `immortal_extraALUV` is −2 and each attribute has 16 level-up rows, expected 0 and 8.
- Cause: the `setAttributeLevelUpValues` hook (`preload`, the `entity/tactical/player` hook)
  decrements `immortal_extraALUV` on every level-up, not only for the gifted/potion rows that
  `fillAttributeLevelUpValues(_, maxOnly|minOnly)` added. It goes negative, and `boostTalents`'
  `v.slice(0, extraALUV)` then keeps all but the last 2 old rows as "extras" in front of the
  reroll: the next 6 level-ups roll with the pre-boost talents. The field isn't serialized either
  (0 again after a load). Only with the non-default `talents` setting.
- **Fixed 2026-11-29**: passes code, engine and Reforged.

### IW3. A soul returned to the first stash slot comes back as two or three jars — high, fixed 2026-12-05
- Test: `core::IW3: a soul returned to the first stash slot is one jar`
- Observed (found 2026-12-05 in a live game, Reforged): an immortal died in battle, the same jar instance
  sat in stash slots 0 and 14 and in the battle loot; out of battle the death raised "the index 'add' does not exist".
- Cause: the trait's `onDeath` took `stash.add()`'s result as a bool, but it is the slot index: slot 0 read as
  "not added", so the jar also went to `CombatResultLoot` (index 0 in an empty loot) and then once more to the stash.
- **Fixed 2026-12-05**: the indexes are compared with null.

### KB2. Can't start: `Unable to open file "ui/mods/i_immortal_warriors_levelup_changes.js"` — fixed in 0.2.1
- Source: Nexus post https://www.nexusmods.com/battlebrothers/mods/763?tab=posts&jump_to_comment=169450097

### KB3. Wrong include path in the second queue — fixed in 0.1.1
- Source: Nexus bug https://www.nexusmods.com/battlebrothers/mods/763?tab=bugs&issue_id=858760
