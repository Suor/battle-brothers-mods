# Hackflow's Permanent Injuries — bugs

Collected 2026-11-11 from: a fresh full crawl of the Nexus Bugs and Posts tabs of
https://www.nexusmods.com/battlebrothers/mods/855 (`bugs.jsonl`/`posts.jsonl` in the session scratchpad, cross-checked
with `service/data/nexus_hackflow.jsonl`), per-mod Discord threads (`service/data/discord_reforged_mods.jsonl`,
`discord_legends_bbmodding_mods.jsonl`), Discord searches (`discord_search.jsonl`, `discord_help_hidden.jsonl`,
`norm/*.jsonl`), the user logs in `service/data/logs/**` (grepped for stack frames inside the mod's dirs), and the fix
history (CHANGELOG, tags with their dates, `FIX.md`, `TO_RELEASE.md`). Pure feature requests, install errors (missing
stdlib/Modern Hooks, mod unzipped) and "another mod is the culprit" threads are skipped or get one line. A Discord deep
search (2026-11-12) extended KB2 and the Legacy bridge entry: every mod's display name, short forms, id and zip name,
"hackflow", hackflow's own messages (author id; BB Modding capped at 1000 of 1772) and mentions of him in Legends,
Reforged and BB Modding; plus a sweep of the 300 newest log.html attachments not collected before (120 Legends, 120
Reforged, 60 BB Modding) for stack frames in hackflow mods' files. Logs are in
`service/tools/discord_deep/discord_logs/` (listed in its `INDEX.md`); scripts
`service/tools/discord_deep/discord_deep*.py`.

Links: Nexus posts `https://www.nexusmods.com/battlebrothers/mods/855?tab=posts&jump_to_comment=<id>`, Nexus bugs
`...?tab=bugs&issue_id=<id>`; Discord `https://discord.com/channels/<guild>/<thread>/<msg>`, guilds: Legends
547043336465154049, Reforged 1006908336991645757, BB Modding 965324395851694140. Entries from `discord_search.jsonl`
or `discord_help_hidden.jsonl` have no channel id in the data, so they are cited by file + message id.
"Fixed in X" is inferred from CHANGELOG entries plus tag dates against report dates; where the match is not
explicit it says so. Code paths are relative to `mods/`.

Headless scenario tests in this dir (`tale_*.nut`, `tale_discord_bugs*.nut`), checked 2026-11-12 on the working tree
(2.0.4), also on Legends 19.4.23 / Hardened 1.26.3 / Reforged 0.9.3; overview with commands in
`~/projects/bbm/bbtales/OTHER_MODS_RESULTS.md`. "Reproduced" = a test fails now naming the bug; "passes" = regression
test green. No bugs found by the tests. Test ids `PE-KB<n>` are entry <n>.

## Open

None.

## Fixed

### KB1. Weapon disappears when a bro gets Missing Hand (crossbow / 2H weapon / weapon swapped in battle) — fixed in 2.0.3 and 2.0.4
- Source: https://discord.com/channels/965324395851694140/1382737616876736623/1506585854695440485 (2026-05-20; error `Attempted to drop item, but no tile specified!`),
  https://discord.com/channels/965324395851694140/1382737616876736623/1534972867555360941 (2026-08-06, swap to 1H then hand lost, "restore equipment" on)
- Suspected code: `perma/perma_hackflow/hooks/` (Missing Hand item dropping) and the `restoreEquipment` wrap mentioned in `perma/scripts/!mods_preload/mod_perma_hackflow.nut:15`.
- Repro (regression): bro with crossbow (and, separately, 2H sword in hand + 1H in bag, swapped mid-battle) gets `injury.missing_hand`
  while struck down / at battle end → assert the weapon ends up in the stash or loot, never vanishes; repeat with "restore equipment" on.
- PE-KB1 passes in all four set-ups (world with free / full bag, in battle, struck down and surviving, restore
  equipment after a swap). In battle the weapon is dropped on the bro's tile; whether the loot screen then returns it
  isn't testable headless.
- perma test builds `_HAND_DROP_1`, `_RESTORE_FIX1` in the BB Modding thread belong here.

### KB2. `the index 'isNull' does not exist` in onShieldHit (non-WeakTableRef attacker) — fixed in 2.0.2
- Source: `discord_search.jsonl` msg 1499435077422284922 (Reforged #bugs), log `logs/Reforged/1499435077422284922/log.html` (perma 2.0.1, `mod_perma_hackflow.nut : 31` via Lunge)
- Two more Discord reports:
  https://discord.com/channels/1006908336991645757/1450012846518829087/1450013394462576782 (sp0gg 2025-12-15, Lord Midas:
  "caused by `mod_perma_hackflow`"; Perma 2.0.1 + Reforged + Modular Vanilla; log
  `discord_logs/reforged_1450012846518829087_log.html`:
  `the index 'isNull' does not exist` at `scripts/!mods_preload/mod_perma_hackflow.nut : 31` ← `onShieldHit ->
  scripts/skills/skill.nut : 1343` ← `MV_onAttackEntityMissed -> mod_modular_vanilla…`, right after a Reforged Lunge
  teleport callback) and https://discord.com/channels/1006908336991645757/1499435077422284922/1499442784728518776
  (2026-04-30, hackflow and Lord Midas work out that something passes a plain table instead of a `WeakTableRef`; fix
  `e3b0526`).
- Repro (regression): an attacker with Lunge misses a shield bearer → assert no error. PE-KB2 passes.

### KB3. `the index 'isBattleEnded' does not exist` on entering a town — fixed after 2.0.4
- Source: hackflow's own game, 2026-12-27. Bro Studio gave a recruit Missing Hand while the town made its recruits, a
  battle had been fought since the game's start: `::Tactical.State` is null then, not absent.
- The rest of the town's recruits weren't made, the recruit's weapon was lost and his left hand not blocked.
- PE-KB3 failed before the fix, passes now.

## Not bugs / skipped

### Legacy bridge: MSU "Tried to read data beyond … Deserialization Emulator" — unclear, likely not ours (the bridge mod's), not reproduced
- Source: `discord_help_hidden.jsonl` msg 1510021391536230420, logs `logs/Reforged/1510021391536230420/` (perma 2.0.2
  + Legacy); the author says PI doesn't serialize. The reporter narrowed it to MSU + Permanent Injuries + Legacy (+
  Legacy × Perma compat mod), on every quicksave/load of a new campaign
  (https://discord.com/channels/1006908336991645757/1283857645492502549/1510039127960191027 (2026-05-29, log
  `discord_logs/reforged_1510021391536230420_log.html`, Perma 2.0.2), …/1510042526310989826).
- Reduced-modset log `discord_logs/reforged_1510042604190830823_log.html` (perma 2.0.2) shows
  3× `Tried to read data beyond (0) the length (0)` right after `MSU Serialization: Loading Legacy × Perma Hackflow
  (mod_legacy_perma_hook), version 1.1.9`. That third-party bridge mod (by Legacy's side) is the only perma-related mod
  using MSU serialization; perma itself writes nothing (hackflow …/1510099944965672970), the MSU serde emulator is used
  by Legacy / its compat mod. So: the bridge mod's bug, not perma's.
- Repro (if the bridge is available): MSU + perma + Legacy + bridge, new campaign, save, load → assert no emulator
  lines.
- Not reproduced (2026-11-12): Legacy 2.13 (Nexus 972, bundles the bridge `mod_legacy_perma_hook` 1.1.9 and
  `mod_career_stats` 1.0.3; zip `~/projects/bbm/bbtales/mods/mod_Legacy-2.13.zip`): `tale_legacy_bridge_perma.nut`
  (Modern Hooks 0.7.0 + MSU 1.9.0 + mod_hooks + Legacy + perma) — two save/load rounds, and one with a permanent
  injury, log no emulator error; the same with MSU 1.8.0 / Modern Hooks 0.6.0 (`-r mod_msu==1.8.0 -r
  mod_modern_hooks==0.6.0`). Control without perma `tale_legacy_control_perma.nut` passes too. The bridge registers
  and runs its queues, but no "MSU Serialization: Loading Legacy × Perma Hackflow" line appears: the report's
  Legacy version (May 2026) wrote serialization data this one doesn't.

### Others
- Missing Hand still double-grips: by design (Stub Bonus).
- Missing Hand makes the mod non-removable mid-campaign (vanilla injury's broken `onAdded`): by design, documented.
- "Injuries work like default" (Legends 2026-07-04): the mod zip wasn't in the data folder.
