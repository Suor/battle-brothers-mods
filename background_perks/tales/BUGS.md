# Starting Perks by Background — bugs

Player reports collected 2026-11-11 from: a fresh full crawl of the Nexus Bugs and Posts tabs of
https://www.nexusmods.com/battlebrothers/mods/661 (`bugs.jsonl`/`posts.jsonl` in the session scratchpad, cross-checked
with `service/data/nexus_hackflow.jsonl`), per-mod Discord threads (`service/data/discord_reforged_mods.jsonl`,
`discord_legends_bbmodding_mods.jsonl`), Discord searches (`discord_search.jsonl`, `discord_help_hidden.jsonl`,
`norm/*.jsonl`), the user logs in `service/data/logs/**` (grepped for stack frames inside the mod's dirs), and the fix
history (CHANGELOG, tags with their dates, `FIX.md`, `TO_RELEASE.md`). Pure feature requests, install errors (missing
stdlib/Modern Hooks, mod unzipped) and "another mod is the culprit" threads are skipped or get one line. Entry KB4 comes
from a Discord deep search (2026-11-12) of Legends, Reforged and BB Modding: every mod's display name, short forms, id
and zip name, "hackflow", hackflow's own messages (author id; BB Modding capped at 1000 of 1772) and mentions of him;
plus a sweep of the 300 newest log.html attachments not collected before (120 Legends, 120 Reforged, 60 BB Modding) for
stack frames in hackflow mods' files. Those logs are in `service/tools/discord_deep/discord_logs/` (listed in its
`INDEX.md`); scripts `service/tools/discord_deep/discord_deep*.py`.

Links: Nexus posts `https://www.nexusmods.com/battlebrothers/mods/661?tab=posts&jump_to_comment=<id>`, Nexus bugs
`...?tab=bugs&issue_id=<id>`; Discord `https://discord.com/channels/<guild>/<thread>/<msg>`, guilds: Legends
547043336465154049, Reforged 1006908336991645757, BB Modding 965324395851694140. Entries from `discord_search.jsonl`
or `discord_help_hidden.jsonl` have no channel id in the data, so they are cited by file + message id.
"Fixed in X" is inferred from CHANGELOG entries plus tag dates against report dates; where the match is not
explicit it says so. Code paths are relative to `mods/`.

Tests: headless scenario tests (tales) in this dir, run 2026-11-12 on the working tree (2.6.2); overview with commands
in `~/projects/bbm/bbtales/OTHER_MODS_RESULTS.md`. Test ids `BP-KB<n>` are entry <n>; `BP-L1` is a bug the tests found.
"Reproduced" = a test fails now naming the bug; "passes" = regression test green. On vanilla no bugs were found. Legends
runs: real Legends 19.4.23 + MSU 1.9.0 + Modern Hooks 0.7.0 (`// mods: mod_legends==19.4.23 mod_background_perks`),
files `tale_legends_bugs_bg_perks.nut`, control without the mod `tale_legends_control_bg_perks.nut` (passes),
`legends_bp_origin_{beggar,berserker}.nut`; packed and `--isolate` agree. Also run with Hardened 1.26.3 / Reforged 0.9.3
(2026-11-12).

## Open

### KB1. Stuck on the loading screen starting a new game (1.5.1, May 2025) — unclear (log requested, none came; 2.6.1 shipped 2025-05-31), not reproduced
- Source: Nexus post https://www.nexusmods.com/battlebrothers/mods/661?tab=posts&jump_to_comment=153580650
- Repro: start each vanilla origin with the mod → assert `startNewCampaign` completes and starting bros got their perks.
- Not reproduced: all 14 vanilla origins (tutorial and random left out) start, and every starting bro gets his roll.

### KB3. Legends: endless map generation for some origins (beggar, berserker) — open, won't fix (Legends unsupported), not reproduced
- Source: Nexus post https://www.nexusmods.com/battlebrothers/mods/661?tab=posts&jump_to_comment=126520095
- Not reproduced on Legends 19.4.23: `legends_bp_origin_{beggar,berserker}::BP-KB3` pass, both origins start (seed
  `bbtest-battle`) with the mod.

### KB4. Legends "Supposed Witch" event: first option doesn't advance, a bro is added per click, roster won't open, save then fails to load — open, high under Legends, reproduced (Legends staff blamed this mod; no script error in the users' logs)
- Source: https://discord.com/channels/547043336465154049/1320769393445048381/1320769393445048381 (dachnik228,
  2024-12-23, Legends 19.0.x); Chopeks (Legends dev) https://discord.com/channels/547043336465154049/1320769393445048381/1321079052081168406:
  "there is compat issue with `Starting Perks by Background` mod, that's the cause of this error … remove that mod";
  second reporter fate_grinder https://discord.com/channels/547043336465154049/1320769393445048381/1320946967588634757
  (Starting Perks 2.5); logs `discord_logs/legends_1320946967588634757_log.html`, `discord_logs/legends_1320772697306697829_log.html`
  (the latter without this mod, only the broken save).
- Setup: Legends 19.0.x, Starting Perks by Background 2.5, Clever Recruiter.
- Symptoms: both logs only show the after-effect on loading the save made after the event:
  ```
  [critical] A critical error occured: Class/Structure with key "84153939930382336" is not registered. ...
  Script Stacktrace:
    at loadCampaign -> scripts/states/world_state.nut : 1224
    at -> msu/hooks/states/world_state.nut : 193
    at -> mod_legends/hooks/states/world_state.nut : 97
  ```
- Suspected code: `background_perks/scripts/!mods_preload/mod_background_perks.nut:133` — the wrapper
  `setStartValuesEx(_backgrounds, _addTraits = true)` takes 2 params while Legends' is
  `(_backgrounds, _addTraits = true, _gender = -1, _addEquipment = true)` (`mod_legends/hooks/entity/tactical/player.nut:1224`).
  Legends' `supposed_witch_event.nut:40,46` calls `setStartValuesEx(this.Const.SupposedWitchBackgrounds, true, 1)`.
  Same class of bug as Nicknames KB6 (fixed there with a 4-param Legends wrapper). The 2.4 fix (KB2) only covered extra
  args in events in a different way; the 2.5 wrapper still drops them.
- Repro: Legends-stub `player` with the 4-param `setStartValuesEx` that records its args; load the mod; call
  `bro.setStartValuesEx(["legend_witch_background"], true, 1, false)` → assert the stub got `_gender == 1` and
  `_addEquipment == false`, and free perks were still given. Also assert no Modern Hooks "fewer total parameters"
  warning naming `mod_background_perks`.
- Tests: `legends_bugs_bg_perks::BP-KB4: setStartValuesEx keeps Legends' gender and addEquipment args`,
  `…::BP-KB4: the supposed witch event's bro is female` — `./bbtales.py ../mods/background_perks/tales/tale_legends_bugs_bg_perks.nut`
- Observed: at boot Modern Hooks logs `Mod mod_background_perks (Starting Perks by Background) is wrapping function
  setStartValuesEx in bb class scripts/entity/tactical/player with fewer total parameters (used to be 4, wrapper
  returned function with 2)`. Then the event's own call `setStartValuesEx(::Const.SupposedWitchBackgrounds, true, 1)`
  throws `wrong number of parameters (4 passed, 3 required)` (with `false` as a 4th arg: `5 passed`). Worse than
  the report assumed (gender silently dropped, a random-gender bro for a female-only background): the call fails, so
  the "Good" screen's `start` dies after `roster.create`, which fits "a bro is added per click, the option doesn't
  advance". The control without the mod gives gender 1 and no equipment.
- Fix: `(_backgrounds, ...)` + `__original.acall([this, _backgrounds].extend(vargv))`, or 4 params as Nicknames did.

### BP-L1. Under Legends a recruit throws when he rolls a perk Legends doesn't define — medium (new)
- Tests: `legends_bugs_bg_perks::BP-L1: every perk the mod can roll exists under Legends`,
  `…::BP-L1: recruits of every background get perks without a script error`.
- Observed: 4 of 100 recruits (juggler, thief ×2, miner) threw `the index 'Const' does not exist` from
  `mod_legends/hooks/skills/backgrounds/character_background.nut:856` (`getPerk`) ← Legends' `player.unlockPerk`
  (`player.nut:808`) ← `giveFreePerks` (`mod_background_perks.nut:89`). Unresolvable ids: every `hackflows.*`
  and `necro.*` perk; `ALL` gives every recruit a 1% roll of `hackflows.flesh_on_the_bones`.
- Cause: without Dynamic Perks `canAddPerk` only checks `!hasPerk`, relying on vanilla `unlockPerk` returning false
  for an unknown id; Legends' throws. Fix: also check `id in ::Const.Perks.LookupMap` (or catch).

### BP-H1. Hardened: the Gladiators origin hangs on start — open, Hardened's bug

- Tests: `smoke[hardened]::origins, part 2 of 4`, the parts after it in the same game fail with it.
- Hardened 1.27.2's Discovered Talent throws "the index 'getTree' does not exist" when the perk tree
  already has every fighting style. Fix upstream: https://github.com/Darxo/Hardened/pull/14.

## Fixed

### KB2. `setStartValuesEx()` called with extra args breaks events under Legends (Kingsguard cripple event shows code, headless bro, soft lock) — fixed in 2.4
- Source: Nexus bug https://www.nexusmods.com/battlebrothers/mods/665?tab=bugs&issue_id=760647 (filed against Elite Few; isolated to this mod)
- Repro (regression): fire `event.kings_guard_joins` (vanilla id) → assert no error and the new bro has a head sprite.
- Test: the vanilla event `event.kings_guard_1` passes: the cripple has a head, level 3, 2 perk points, is hired. The
  Legends signature isn't testable on vanilla (see KB4 for the Legends run).

## Not bugs / skipped

Perk-point oddities from other mods, chance tweak questions; `mod_background_perks.nut : 112` in `logs/Reforged/1547359680429301840/` is a Reforged error passing through.
