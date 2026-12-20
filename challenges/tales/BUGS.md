# Challenges — bugs

Collected 2026-11-11 from: a fresh full crawl of the Nexus Bugs and Posts tabs of
https://www.nexusmods.com/battlebrothers/mods/1010 (`bugs.jsonl`/`posts.jsonl` in the session scratchpad, cross-checked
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

Links: Nexus posts `https://www.nexusmods.com/battlebrothers/mods/1010?tab=posts&jump_to_comment=<id>`, Nexus bugs
`...?tab=bugs&issue_id=<id>`; Discord `https://discord.com/channels/<guild>/<thread>/<msg>`, guilds: Legends
547043336465154049, Reforged 1006908336991645757, BB Modding 965324395851694140. Entries from `discord_search.jsonl`
or `discord_help_hidden.jsonl` have no channel id in the data, so they are cited by file + message id.
"Fixed in X" is inferred from CHANGELOG entries plus tag dates against report dates; where the match is not
explicit it says so. Code paths are relative to `mods/`.

Headless scenario tests in this dir (`tale_*.nut`, `tale_discord_bugs*.nut`), checked 2026-11-12 on the working tree
(0.5.0), also on Legends 19.4.23 / Hardened 1.26.3 / Reforged 0.9.3; overview with commands in
`~/projects/bbm/bbtales/OTHER_MODS_RESULTS.md`. "Reproduced" = a test fails now naming the bug; "passes" = regression
test green. Legends files: `tale_legends_bugs_challenges.nut` (`// mods: mod_legends==19.4.23 mod_challenges`) and
control `tale_legends_control_challenges.nut`, shared `legends/level_up_body.nut`; packed and `--isolate` agree. Test
id `CH-KB1` is entry 1.

## Open

### KB1. "Can't level up bros, no button" with Legends — unclear, not reproduced headless
- Source: no log,
  https://discord.com/channels/547043336465154049/1501802775531753472/1543644219015430186 (2026-08-30); reported
  again on Legends 2026-09-02.
- Repro: Legends + Challenges, open a level-up → assert the perk/attribute UI data has the buttons.
- Not reproduced in what can be checked headless (Legends 19.4.23): a bro with 4 level-ups gets `levelUp` values and
  perk points in `convertEntityToUIData` with Challenges, the same as without (`CH-KB1 legends`, control pass). The
  button itself is JS; untestable here.

## Fixed

### CH-L1. Banned followers are still offered under Legends — low, fixed (2026-12-07)
- Test: `legends_bugs_challenges::CH-L1: banned followers are left out of the hire list under Legends` — with
  `ban_follower.cook`/`ban_follower.scout` on, both stay in `getFollowersForUI()`.
- Cause: Legends replaces `retinue_manager.getFollowersForUI` per instance (`mods_hookNewObject`,
  `mod_legends/hooks/retinue/retinue_manager.nut:17`), which shadows the mod's class hook
  (`challenges/followers.nut:54`). Fixed: the bans filter the roster of the only caller,
  `campfire_hire_dialog_module.queryHireInformation`, a class hook nobody replaces.
- Legends 20 hires camp upgrades (`upgrade.*`) instead and hides every follower: the ban settings are locked, as under
  Pandora's Hobby (`legends_bugs_challenges::legends 20: follower bans locked`).

### CH-L2. Loot, costs, food value and enemy scaling off under Legends 20 — high, fixed (2026-12-07)
- Test: `legends_bugs_challenges::CH-L2: Challenges' hooks wrap Legends' replacements`.
- Cause: Legends replaces `tactical_state.gatherLoot`, `player.getDailyCost`, `food_item.getValue` and
  `player_party.updateStrength` wholesale; Modern Hooks applies hooks of a class in queue order, and under Legends 20
  Challenges queued before it, so Legends' versions came out on top. Under 19.4.23 the order happened to be ours.
- Fixed: `>mod_legends` in the queue.
