# Bro Studio — bugs

Player reports collected 2026-11-11 from: a fresh full crawl of the Nexus Bugs and Posts tabs of
https://www.nexusmods.com/battlebrothers/mods/677 (`bugs.jsonl`/`posts.jsonl` in the session scratchpad, cross-checked
with `service/data/nexus_hackflow.jsonl`), per-mod Discord threads (`service/data/discord_reforged_mods.jsonl`,
`discord_legends_bbmodding_mods.jsonl`), Discord searches (`discord_search.jsonl`, `discord_help_hidden.jsonl`,
`norm/*.jsonl`), the user logs in `service/data/logs/**` (grepped for stack frames inside the mod's dirs), and the fix
history (CHANGELOG, tags with their dates, `FIX.md`, `TO_RELEASE.md`). Pure feature requests, install errors (missing
stdlib/Modern Hooks, mod unzipped) and "another mod is the culprit" threads are skipped or get one line. Then a Discord
deep search (2026-11-12) of Legends, Reforged and BB Modding: every mod's display name, short forms, id and zip name,
"hackflow", hackflow's own messages (author id; BB Modding capped at 1000 of 1772) and mentions of him; plus a sweep of
the 300 newest log.html attachments not collected before (120 Legends, 120 Reforged, 60 BB Modding) for stack frames in
hackflow mods' files. Those logs are in `service/tools/discord_deep/discord_logs/` (listed in its `INDEX.md`); scripts
`service/tools/discord_deep/discord_deep*.py`. It found no new bugs, only an extension of KB1.

Links: Nexus posts `https://www.nexusmods.com/battlebrothers/mods/677?tab=posts&jump_to_comment=<id>`, Nexus bugs
`...?tab=bugs&issue_id=<id>`; Discord `https://discord.com/channels/<guild>/<thread>/<msg>`, guilds: Legends
547043336465154049, Reforged 1006908336991645757, BB Modding 965324395851694140. Entries from `discord_search.jsonl`
or `discord_help_hidden.jsonl` have no channel id in the data, so they are cited by file + message id.
"Fixed in X" is inferred from CHANGELOG entries plus tag dates against report dates; where the match is not
explicit it says so. Code paths are relative to `mods/`.

Tests: headless scenario tests (tales) in this dir, run 2026-11-12 on the working tree (1.3.2) from
`~/projects/bbm/bbtales`; overview with commands in `~/projects/bbm/bbtales/OTHER_MODS_RESULTS.md`. Test ids `BS-KB<n>`
are entry <n>; `BS1` is a bug the tests found. "Reproduced" = a test fails now naming the bug, the same packed and with
`--isolate`; "passes" = regression test green. Also run with real Hardened 1.26.3 / Reforged 0.9.3 / Crock Pot 0.10.6 /
Legends 19.4.23 / Clever Recruiter 2.1.8 (2026-11-12).

## Open

### KB1. "Blue vial" gives a full-stat level-up to a veteran — open, unclear (no reply; which item is meant is unknown — maybe Potion of Knowledge or a Legends/Reforged potion), not reproduced
- Source: Nexus post https://www.nexusmods.com/battlebrothers/mods/677?tab=posts&jump_to_comment=166722649 (2026-03-13)
- Suspected code: `bro_studio/bro_studio/attrs.nut:71-95` — `effectiveLevel = Level - LevelUps + 1` decides veteran vs full rolls;
  XP gained in bulk (several pending LevelUps) or a level reset may land a veteran in the `<= attrsVeteran` branch.
- Repro: bro at level 12 with default settings (attrsVeteran 11); give XP worth 2 levels at once (`addXP` / Potion of Knowledge
  effect), then call `fillAttributeLevelUpValues` per level-up → assert the rolls are veteran (all 1s, or Veteran Boost values).
- Not reproduced (BS-KB1): XP for levels 12→15 at once, and 1→14 at once, give all-1 veteran rows on the veteran
  levels; with attrsVeteran 15 rolls are full up to 15 and veteran after. The "blue vial" item is unknown, so its path
  (a level reset?) isn't covered.
- Extension from the Discord deep search: in Reforged's "[0.6.2] Gifted + Blue Vial + Discovered
  talent may mess up player.m.Attributes a little" thread
  (https://discord.com/channels/1006908336991645757/1275826679775760467/1275830221685260378, 2024-08-21..22) hackflow
  analysed how max-roll rows from Gifted / Blue Vial interleave with later `fillAttributeLevelUpValues`, fixed it in
  Immortal Warriors (`immortal_extraALUV`, `immortal_warriors/scripts/!mods_preload/mod_immortal_warriors.nut:103-120`)
  and said "will probably want it in Bro Studio too" (…/1276318919195627585). Bro Studio never got it:
  `bro_studio/bro_studio/attrs.nut:71-95` still clears or rebuilds the whole `m.Attributes` once its front row looks
  veteran (`isVeteranAttrs`, line 98), which can drop pending potion rows. Repro addition: give a level-12 bro a Blue
  Vial / Gifted (max-only rows), level him twice; assert the max rows survive and later rows are veteran.
- Extension not reproduced: `discord_bugs::BS-KB1` ×2 (`tale_discord_bugs.nut`, launch `discord`, pass packed and
  `--isolate`):
  - `BS-KB1: Gifted on a level-12 bro keeps its max row`: rows for Gifted + levels 13–14 are
    `[[4, 4, 4, 5, 3, 4, 3, 4], [1×8], [1×8]]`, the max row first.
  - `BS-KB1: Gifted after the level-up screen was opened on a pending veteran level`: the veteran row built
    first, then Gifted: `[[max], [1×8]]`, one max row.
  Gifted inserts its row at the front (`fillAttributeLevelUpValues(1, true)`), so Bro Studio's
  `isVeteranAttrs` sees a non-veteran front row and leaves the rows alone. Reforged's Blue Vial and
  Discovered Talent (the thread's other two sources) weren't tried.

### KB2. Hardened: critical exception, recruit spawned with a Bro Studio permanent injury — unclear (helper's guess), not reproduced
- Source: `discord_search.jsonl` msg 1520698258995810314 (Reforged "Hardened" thread, 2026-06-28)
- Suspected code: `bro_studio/bro_studio/injuries.nut` (1.3.0 "permanent injuries on new bros").
- Repro: Reforged, injuries option on, generate 200 recruits → assert no error; hire one and run a battle.
- Not reproduced (BS-KB2): 200 recruits with a permanent injury under Reforged 0.9.3, one hired and fought a battle: no
  error. With Hardened: `hardened_bugs_bro_studio::BS-KB2 hardened: 200 injured recruits generate` and
  `...: every permanent injury on a hired bro survives a battle and a load` (all 11 of `::Const.Injury.Permanent`,
  two battles, save/load) pass on Reforged 0.9.3 + Hardened 1.26.3.

### KB3. Clumsy added as a positive trait — unclear (author asked whether it was there before hire; no follow-up), not reproduced
- Source: Nexus post https://www.nexusmods.com/battlebrothers/mods/677?tab=posts&jump_to_comment=130066139 (2023-11-05)
- Repro: roll positive traits 1000 times (`bro_studio/bro_studio/traits.nut`) → assert `trait.clumsy` never appears.
- Not reproduced (BS-KB3): 300 good-only rolls, no bad or so-so trait.

## Fixed

### KB4. Modern Hooks error: wrapping `setStartValuesEx` with the wrong param count (Legends) — fixed in 1.3.1
- Source: Nexus post https://www.nexusmods.com/battlebrothers/mods/677?tab=posts&jump_to_comment=169368068 (2026-05-08); https://discord.com/channels/547043336465154049/1162309320906653776/1502344256679972874
- Regression passes on Legends 19.4.23: `legends_bugs_bro_studio::BS-KB4 legends: ...` (no Modern Hooks error at boot;
  recruits get injuries and 4 talents; an injured hire fights, save/load).

### KB5. Talents ignored for bought bros (only starting bros affected) — fixed (load-order fix shipped as `bro_studio/mod_bro_studio_1.2.0_FIX1.zip`; presumably in 1.3.0)
- Source: https://discord.com/channels/547043336465154049/1162309320906653776/1360951922735059046

### KB6. Talent min/max ignored, everyone gets the max — fixed in 1.0.1
- Source: https://discord.com/channels/547043336465154049/1162309320906653776/1163402792174620732
- Repro (regression): talentsMin=3, talentsMax=5, chance 50 → 500 recruits, assert counts of 3, 4 and 5 are all non-zero.
- Test BS-KB6 passes: 300 recruits with 3..5 / 50%: 72 × 3, 149 × 4, 79 × 5.

### KB7. Veteran level for perks not applied — fixed in 1.0.2
- Source: https://discord.com/channels/547043336465154049/1162309320906653776/1165263373437522031

### BS1. "Add good traits" off still adds good traits — medium (the bug is in stdlib), fixed in stdlib
- Test: `core::BS1: no good traits when good traits are off` — `./bbtales.py -k BS1 ../mods/bro_studio/tales/tale_core.nut`
- Observed: `::BroStudio.addTraits(bro, 1, {good = false, bad = true, soso = true})` on 100
  recruits: 50 got a good trait (`trait.eagle_eyes`, `trait.teamplayer`, `trait.quick`, …).
- Cause: Bro Studio passes the `traitsGood` setting as `_opts.good` (`bro_studio/traits.nut`),
  but `::std.Player.addTraits` (`~/projects/bbm/stdlib/stdlib/player.nut:179-195`) filters its
  pool only by `bad` and `soso`; `good` is never read.
- Fixed in stdlib `e4dbae5` (unreleased, after 2.6): the pool drops good traits when `good = false`; the test passes
  in code and engine, fails without the fix.

## Not bugs / skipped

- Missing stdlib / Modern Hooks (many), Veteran Level Limit mod overlap (became a setting), extra perks from Legends/other
  mods, PoV/Magic Concept/More Ammos culprits, "recruits disappear after load" (Nexus bug 946648, More Ammos), "the index
  '6' does not exist" at `mod_bro_studio.nut : 96` in `logs/Legends/1439171393261535233/` (thrown inside the Legends
  Necro Lorekeeper scenario, pass-through).
- From the Discord deep search: the 2024-08-29 "Bro Studio + Clever Recruiter" report is the Elite Few + CR issue
  (elite_few KB8); "looks like bro studio error" with no log
  (https://discord.com/channels/547043336465154049/1156535917276844083/1437416095899451522, SSU tournament thread,
  2025-11-10); missing stdlib reports; "only works for bros generated at start" (by design question); Breditor issues.
