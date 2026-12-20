# Better Beast Loot — bugs

Collected 2026-11-11 from: a fresh full crawl of the Nexus Bugs and Posts tabs of
https://www.nexusmods.com/battlebrothers/mods/660 (`bugs.jsonl`/`posts.jsonl` in the session scratchpad, cross-checked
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

Links: Nexus posts `https://www.nexusmods.com/battlebrothers/mods/660?tab=posts&jump_to_comment=<id>`, Nexus bugs
`...?tab=bugs&issue_id=<id>`; Discord `https://discord.com/channels/<guild>/<thread>/<msg>`, guilds: Legends
547043336465154049, Reforged 1006908336991645757, BB Modding 965324395851694140. Entries from `discord_search.jsonl`
or `discord_help_hidden.jsonl` have no channel id in the data, so they are cited by file + message id.
"Fixed in X" is inferred from CHANGELOG entries plus tag dates against report dates; where the match is not
explicit it says so. Code paths are relative to `mods/`.

Headless scenario tests in this dir, 2026-11-12; overview with commands in
`~/projects/bbm/bbtales/OTHER_MODS_RESULTS.md`. "Reproduced" = a test fails now naming the bug; "passes" = regression
test green.

## Open

### KB1. "Doesn't work in latest version or vanilla" — unclear, not reproduced on vanilla
- Source: no log, Nexus https://www.nexusmods.com/battlebrothers/mods/660?tab=posts&jump_to_comment=152509758; Legends
  staff "remove beast loot" for a new-game crash: `discord_search.jsonl` msg 1397820320756531210.
- "Doesn't work in vanilla" not reproduced (`tale_core.nut`, see `README.md`).

## Fixed

None.
