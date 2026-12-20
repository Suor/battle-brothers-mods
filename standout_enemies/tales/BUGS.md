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

### KB1. Hair and beard stay dark after Cursed wears off; head and body lose their tint — medium, reproduced (no reply)
- Source: Nexus post https://www.nexusmods.com/battlebrothers/mods/331?tab=posts&jump_to_comment=152498468 (2025-04-13)
- Repro: bro hit by a Cursed enemy (`cursed_skill`), end the battle → assert sprites `hair`, `beard`, `head`, `body` have their pre-curse brightness/color; also after save/load.
- Test: `core::SE-KB1: a brother's look comes back after the curse` — `./bbtales.py -k SE-KB1 ../mods/standout_enemies/tales/tale_core.nut`;
  fails packed and with `--isolate`.
- Observed (sprite `[R, G, B, Saturation]` before the curse vs after the battle removed it):
  ```
  expected {beard = [237, 235, 242, 1], beard_top = [255, 255, 255, 1], body = [240, 247, 252, 0.9811], hair = [237, 235, 242, 1], head = [240, 247, 252, 0.9811]}
  got      {beard = [23, 23, 24, 1],    beard_top = [25, 25, 25, 1],    body = [255, 255, 255, 1],       hair = [23, 23, 24, 1],    head = [255, 255, 255, 1]}
  ```
- Cause: `updateAppearance` (`cursed_effect.nut:152-165`) calls `setBrightness(0.1)` then
  `setBrightness(1.0)` on hair/beard. The native scales the sprite's current color and keeps
  nothing else (the engine reimplements the original's `0x5048c0` that way), so 1.0 doesn't
  undo 0.1. Head/body/face go through `Mod.color(..., "#ffffff", 1.0)`, which resets them to plain
  white and saturation 1, dropping the color the background rolled (`character_background.nut:349-353`).
  `onRemoved` does run after the battle (the suspicion that `IsRemovedAfterBattle` skips it was wrong); the original
  look just isn't saved anywhere.
- Fix direction: remember `Color`/`Saturation` of each sprite in `onAdded`, restore them in `onRemoved`.

### KB2. A status-resistant target throws `the index 'actor' does not exist` — medium, reproduced (not user-reported, from code)
- Cause: `checkResist()` (`cursed_effect.nut:116-125`) uses `actor` without declaring it, so a successful resist
  throws. Hits Ijirok-potion bros and anything else with `IsResistantToAnyStatuses` (vanilla undead have it too).
- Repro: target with `IsResistantToAnyStatuses = true` (vanilla `ijirok_potion_effect`), apply `cursed_effect` 20 times → assert no script error.
- Test: `core::SE-KB2: a status-resistant target resists the curse without an error`; fails packed and with
  `--isolate`. Observed: 20 curses on a bro with `IsResistantToAnyStatuses` → 8–12 errors
  `the index 'actor' does not exist` (every resisted roll, 50%).

## Fixed

### KB3. Infinite loading entering an undead location without the DLC weapon `khopesh` — fixed in 0.81
- Source: Nexus post https://www.nexusmods.com/battlebrothers/mods/331?tab=posts&jump_to_comment=125400768

### KB4. Infinite loading entering the arena / an orc fortress — fixed in 0.33 / probably 0.51 (2020)
- Source: Nexus posts https://www.nexusmods.com/battlebrothers/mods/331?tab=posts&jump_to_comment=87101113, ...=87193273

## Not bugs / skipped

- "no standout enemies seen" (faction/day dependent, or stdlib missing per `logs/Nexus/1098149/`), True Nine Lives
  from Champion Beasts, balance threads.
- "not compatible with Legends" (2022) — old, Legends unsupported.
