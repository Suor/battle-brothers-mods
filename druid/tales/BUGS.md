# Proper Druid — bugs

Collected 2026-11-11 from: a fresh full crawl of the Nexus Bugs and Posts tabs of
https://www.nexusmods.com/battlebrothers/mods/1061 (`bugs.jsonl`/`posts.jsonl` in the session scratchpad, cross-checked
with `service/data/nexus_hackflow.jsonl`), per-mod Discord threads (`service/data/discord_reforged_mods.jsonl`,
`discord_legends_bbmodding_mods.jsonl`), Discord searches (`discord_search.jsonl`, `discord_help_hidden.jsonl`,
`norm/*.jsonl`), the user logs in `service/data/logs/**` (grepped for stack frames inside the mod's dirs), and the fix
history (CHANGELOG, tags with their dates, `FIX.md`, `TO_RELEASE.md`). Pure feature requests, install errors (missing
stdlib/Modern Hooks, mod unzipped) and "another mod is the culprit" threads are skipped or get one line. A Discord deep
search (2026-11-12) found no new bugs, only release notes and recommendations: every mod's display name, short forms,
id and zip name, "hackflow", hackflow's own messages (author id; BB Modding capped at 1000 of 1772) and mentions of
him in Legends, Reforged and BB Modding; plus a sweep of the 300 newest log.html attachments not collected before (120
Legends, 120 Reforged, 60 BB Modding) for stack frames in hackflow mods' files. Logs are in
`service/tools/discord_deep/discord_logs/` (listed in its `INDEX.md`); scripts
`service/tools/discord_deep/discord_deep*.py`.

Links: Nexus posts `https://www.nexusmods.com/battlebrothers/mods/1061?tab=posts&jump_to_comment=<id>`, Nexus bugs
`...?tab=bugs&issue_id=<id>`; Discord `https://discord.com/channels/<guild>/<thread>/<msg>`, guilds: Legends
547043336465154049, Reforged 1006908336991645757, BB Modding 965324395851694140. Entries from `discord_search.jsonl`
or `discord_help_hidden.jsonl` have no channel id in the data, so they are cited by file + message id.
"Fixed in X" is inferred from CHANGELOG entries plus tag dates against report dates; where the match is not
explicit it says so. Code paths are relative to `mods/`.

Headless scenario tests in this dir, checked 2026-11-12 on the working tree (0.5.2), also on Reforged 0.9.3 /
Hardened 1.26.3; overview with commands in `~/projects/bbm/bbtales/OTHER_MODS_RESULTS.md`. "Reproduced" = a test fails
now naming the bug; "passes" = regression test green. No bugs found by the tests. Test ids `DR-KB<n>` are entry <n>.

## Open

### KB1. Summoned beasts stand idle, facing the wrong way, "both hostile and not" — open (needs a log), not reproduced
- Source: Nexus bug https://www.nexusmods.com/battlebrothers/mods/1061?tab=bugs&issue_id=1102373 (0.5.1)
- Suspected code: `druid/scripts/skills/actives/druid_summon_beast.nut:196-221` — enemy script spawned and switched to
  `Faction.PlayerAnimals`; sprite flipping relies on an `onFactionChanged` hook after `druid_Summoned`.
- Repro: druid with summon in a battle vs bandits; use the skill → assert the beast's faction is `PlayerAnimals`, sprites
  flipped like player animals, and within 2 rounds it moves or attacks an enemy (AI agent acts).
- Tests: `known_bugs::DR-KB1: ...` (2) and `known_bugs_reforged::DR-KB1 reforged: ...` (2). Not reproduced: every
  beast type, vanilla and Reforged: faction `PlayerAnimals`, allied with the player and the druid, has an AI agent,
  body sprite flipped, and it spends AP within its first two rounds.
- Still not reproduced on Reforged 0.9.3 / Hardened 1.26.3 (2026-11-12): `tale_known_bugs_reforged.nut` and
  `tale_smoke_reforged.nut` pass on Reforged 0.9.3 and with Hardened 1.26.3 (`-r mod_reforged==0.9.3 -r
  mod_hardened==1.26.3`). Legends is unsupported; the vanilla `tale_known_bugs.nut` also passes on Legends.
- The report (0.5.1, no log) likely needs another mod (XBE? an AI overhaul) or a load-order condition; a log with the
  mod list is needed.

## Fixed

### KB2. Crash when Starting Perks by Background is installed without More Backgrounds and Events — fixed in 0.5.2
- Source: https://discord.com/channels/1006908336991645757/1518597754505396384/1526141975596765304 (log `logs/Reforged/1526141975596765304/log.html`)
- The log of that report is also saved as `discord_logs/reforged_1526200004580999219_log.html`
  (https://discord.com/channels/1006908336991645757/1518597754505396384/1526200004580999219, Druid 0.5.1, Reforged +
  Starting Perks by Background, no XBE): `the index 'hackflows_druid' does not exist` at
  `scripts/!mods_preload/mod_druid.nut : 38` in queue function 1 — `::std.Table.extend(::BgPerks.chances.hackflows_druid, …)`
  when only XBE defines that key; `672ed99` creates the table instead (`druid/scripts/!mods_preload/mod_druid.nut:38`).
  Test build `mod_druid_0.5.1_XBE_BgPerks_FIX1.zip`.

### KB3. `the index 'hackflows_druid' does not exist` in queue (load order) — fixed in 0.5.1
- Source: Nexus bug https://www.nexusmods.com/battlebrothers/mods/1061?tab=bugs&issue_id=1100338

### KB4. `the index 'isBattleEnded' does not exist` on taking Beastform — fixed after 0.5.2
- Source: found in the code 2026-12-27 after the same bug in Permanent Injuries (its KB3). After a battle fought since
  the game's start `::Tactical.State` is null, not absent; the forbidden item was lost and the beast look not taken.
- DR-KB4 failed before the fix, passes now.

## Not bugs / skipped

- Feature requests: Legends unsupported, vague perk descriptions, a question about druids with the Necromancer origin
  (2026-11-03).
- `origin::...a battle and a save/load keep the druids' perks` failing in the original (2026-11-13) — not a Druid bug.
  The full `--env game` run failed it: `[regrowth, beastform] after load: expected [[true, false], [false, true]],
  got [[false, true]]` — one bro left (the Wolf), not a perk lost: the Bear (43 base HP) had died in the AI-fought
  battle (`won` passed, the roster wasn't checked). That run's dir was pruned; the evidence is re-runs of the same
  flow dumping both druids' title, HP, level, perk points and druid skills at the start, after `::Tales.toughen`, the
  battle, `t.save` and `t.load` (engine once, original twice): both druids survive in each, and the dumps after
  the battle, after the save and after the load are identical in both envs (Bear: `perk.druid.regrowth`,
  `actives.druid_regrowth`, `actives.druid_summon_beast`; Wolf: `perk.druid.beastform`, `actives.druid_summon_beast`).
  The original's battles ran to the 36000-frame limit and cost the Bear 50–112 of his 243 HP (the engine's: 25),
  so his death is a matter of rolls.
  Perks persist by the vanilla path (`unlockPerk` adds the skill, the skill container serializes it; the Druid
  scripts have no `onSerialize`/`onDeserialize` of their own); `perk_druid_beastform.onAdded` re-runs on load and is
  idempotent. The start is the same in both envs (same names, HP, skills).
  The test now kills the bandits on the first player turn (`::Tales.scripted`) and checks both survive and each
  druid's perks by title after the load: passes in code, engine, jsdom, ui and the original.
