# Standout Enemies — bugs

Collected 2026-11-11 from: a fresh full crawl of the Nexus Bugs and Posts tabs of
https://www.nexusmods.com/battlebrothers/mods/331 (`bugs.jsonl`/`posts.jsonl` in the session scratchpad, cross-checked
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

Links: Nexus posts `https://www.nexusmods.com/battlebrothers/mods/331?tab=posts&jump_to_comment=<id>`, Nexus bugs
`...?tab=bugs&issue_id=<id>`; Discord `https://discord.com/channels/<guild>/<thread>/<msg>`, guilds: Legends
547043336465154049, Reforged 1006908336991645757, BB Modding 965324395851694140. Entries from `discord_search.jsonl`
or `discord_help_hidden.jsonl` have no channel id in the data, so they are cited by file + message id.
"Fixed in X" is inferred from CHANGELOG entries plus tag dates against report dates; where the match is not
explicit it says so. Code paths are relative to `mods/`.

Headless scenario tests in this dir, found 2026-11-12 on the working tree (1.4.0); overview with commands in
`~/projects/bbm/bbtales/OTHER_MODS_RESULTS.md`, commands from `~/projects/bbm/bbtales`. "Reproduced" = a test fails
now naming the bug; "passes" = regression test green. Test ids `SE-KB<n>` are entry <n>. Code: `cursed_effect.nut` =
`standout_enemies/scripts/skills/cursed_effect.nut`.

## Open

None.

## Fixed

### KB9. A Quickshot risen without a weapon got a bow and couldn't attack — fixed after 1.4.1
- Found by reading the code on 2026-12-30, no reports: a zombie bites only with an empty hand.
- Test: `corpses::SE-KB9: a Quickshot gets a bow, but not when he rises`

### KB8. A Cursed one cursed himself by bleeding, damage by nobody threw — fixed after 1.4.1
- Found by reading the code on 2026-12-30, no reports: bleeding, acid and fire count as his own hits,
  a mortar and a corpse explosion have no attacker.
- Test: `core::SE-KB8: a Cursed one curses who hurts or misses him, but not himself`

### KB7. Infinite loading of a battle with a necromancer and a few zombies — fixed after 1.4.1
- Found by reading the code on 2026-12-30, no reports: a skilled necromancer got a Masterwork zombie
  when none of his zombies was to be quirked. Needs less than 5 of them and about day 75.
- Test: `core::SE-KB7: a skilled necromancer of few zombies, none of them quirked`

### KB6. Goblin parties always got a mix of Agile and Sly, never all of one — fixed after 1.4.1
- Found by reading the code on 2026-12-28, no reports: the `switch` picking a party's quirks had no
  `break`.
- Test: `core::SE-KB6: goblins of a party are all Sly, all Agile or mixed`

### KB5. A wolf who lost its rider had no quirk of his, a demounted goblin had it but not in his name — fixed after 1.4.1
- Asked by the author on 2026-12-28, no reports. The risen dead, a brother and other humans among
  them, had it right.
- Tests: `corpses::a wolf who lost its rider keeps the quirk, once`, `corpses::a goblin who lost his
  wolf keeps the quirk, once`, `corpses::Agile left of wolfriders are as strong as made Agile once`,
  `corpses::Agile risen, also twice, are as strong as made Agile once`

### KB1. Hair and beard stay dark after Cursed wears off, head and body lose their tint — fixed after 1.4.1
- Source: Nexus post
  https://www.nexusmods.com/battlebrothers/mods/331?tab=posts&jump_to_comment=152498468 (2025-04-13)
- Test: `core::SE-KB1: a brother's look comes back after the curse`; it failed in the original game
  too.
- Cause: `setBrightness()` scales the sprite's current color, so 1.0 doesn't undo 0.1, and head and
  body were reset to plain white. Brothers whose look was spoilt before the fix keep it.

### KB2. A status-resistant target throws `the index 'actor' does not exist` — fixed after 1.4.1
- Test: `core::SE-KB2: a status-resistant target resists the curse without an error`

### KB3. Infinite loading entering an undead location without the DLC weapon `khopesh` — fixed in 0.81
- Source: Nexus post https://www.nexusmods.com/battlebrothers/mods/331?tab=posts&jump_to_comment=125400768

### KB4. Infinite loading entering the arena / an orc fortress — fixed in 0.33 / probably 0.51 (2020)
- Source: Nexus posts https://www.nexusmods.com/battlebrothers/mods/331?tab=posts&jump_to_comment=87101113, ...=87193273

## Not bugs / skipped

- "no standout enemies seen" (faction/day dependent, or stdlib missing per `logs/Nexus/1098149/`), True Nine Lives
  from Champion Beasts, balance threads.
- "not compatible with Legends" (2022) — old, Legends unsupported.
