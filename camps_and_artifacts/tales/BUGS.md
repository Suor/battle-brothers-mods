# Camps and Artifacts Reworked — bugs

Reports collected 2026-11-11 from: a fresh full crawl of the Nexus Bugs and Posts tabs of
https://www.nexusmods.com/battlebrothers/mods/678 (`bugs.jsonl`/`posts.jsonl` in the session scratchpad, cross-checked
with `service/data/nexus_hackflow.jsonl`), per-mod Discord threads (`service/data/discord_reforged_mods.jsonl`,
`discord_legends_bbmodding_mods.jsonl`), Discord searches (`discord_search.jsonl`, `discord_help_hidden.jsonl`,
`norm/*.jsonl`), the user logs in `service/data/logs/**` (grepped for stack frames inside the mod's dirs), and the fix
history (CHANGELOG, tags with their dates, `FIX.md`, `TO_RELEASE.md`). A Discord deep search on 2026-11-12 (KB15–KB17)
covered Legends, Reforged and BB Modding: every mod's display name, short forms, id and zip name, "hackflow",
hackflow's own messages (author id; BB Modding capped at 1000 of 1772) and mentions of him; plus a sweep of the 300
newest log.html attachments not collected before (120 Legends, 120 Reforged, 60 BB Modding) for stack frames in
hackflow mods' files; logs in `service/tools/discord_deep/discord_logs/` (listed in its `INDEX.md`), scripts
`service/tools/discord_deep/discord_deep*.py`. Pure feature requests, install errors (missing stdlib/Modern Hooks, mod
unzipped) and "another mod is the culprit" threads are skipped or get one line.

Links: Nexus posts `https://www.nexusmods.com/battlebrothers/mods/678?tab=posts&jump_to_comment=<id>`, Nexus bugs
`...?tab=bugs&issue_id=<id>`; Discord `https://discord.com/channels/<guild>/<thread>/<msg>`, guilds: Legends
547043336465154049, Reforged 1006908336991645757, BB Modding 965324395851694140. Entries from `discord_search.jsonl`
or `discord_help_hidden.jsonl` have no channel id in the data, so they are cited by file + message id.
"Fixed in X" is inferred from CHANGELOG entries plus tag dates against report dates; where the match is not
explicit it says so. Code paths are relative to `mods/`.

Tests: headless scenario tests in this dir (overview with commands in `~/projects/bbm/bbtales/OTHER_MODS_RESULTS.md`),
test ids `CA-KB<n>` are entry <n>. First run 2026-11-12 on the working tree (3.6.0 + "always give ammo for artifact
throwing weapons"), vanilla 1.5.2 and Reforged 0.8.18 on modern-bb-engine, commands run from `~/projects/bbm/bbtales`;
then with the real mods from `~/projects/bbm/bbtales/mods/VERSIONS.md`: Reforged 0.9.3, Hardened 1.26.3, Crock Pot
0.10.6, Legends 19.4.23, Clever Recruiter 2.1.8 (2026-11-12), Legends 20.0.0 later (in the first run
Legends/SSU/Hardened/PTR were not available). Every status below is the same
packed and with `--isolate`. "Reproduced" = a test fails now naming the bug; "passes" = regression test green. The tests
found no bugs beyond the reported ones.

## Open

### KB1. Artifact weapon with negative head-hit chance breaks MSU serialization — open, reproduced (Hackflow said MSU tightened checks broke his fix; LordMidas said he would handle it on the Reforged side — not verified)
- Source: `discord_help_hidden.jsonl` msg 1455202594757546034 (Reforged #general, 2025-12-29); logs
  `service/data/logs/Reforged/1454778333266182238/log.html`, `.../1455064633231802541/`, `.../1455202594757546034/`
  (32 occurrences overall)
- Setup: Reforged (+ Hardened), C&A 3.5.2, MSU 1.7+, mod_persistent_characters or anything using MSU SerDe emulator
- Symptoms: `The value of the variable '-25' is not acceptable` at `writeU8 -> msu/systems/serialization/serde_emulator.nut : 121`
  `<- onSerialize -> scripts/items/weapons/artifact/artifact_weapon.nut : 127`; crash when a Fallen Hero is hit by Bone Breaker.
- Suspected code: `camps_and_artifacts/scripts/items/weapons/artifact/artifact_weapon.nut:127`
  (`_out.writeU8(this.m.ChanceToHitHead)`); the 3.5.1 fix only remaps on deserialize (same file, ~line 160).
- Repro: Reforged on; create any artifact weapon whose base `ChanceToHitHead` is negative under Reforged (fencing
  sword / southern swords, -25), serialize it through `::MSU.Class.SerDeEmulator` (or the game's own writer) → assert
  no error, and that a save/load round-trip keeps `ChanceToHitHead == -25`.
- Tests (fail, medium): `reforged::CA-KB1: an artifact fencing sword (-25% head) goes through MSU's serialization
  emulator`, `reforged::CA-KB1: every artifact goes through MSU's serialization emulator` —
  `./bbtales.py -k CA-KB1 ../mods/camps_and_artifacts/tales/tale_reforged.nut` (Reforged 0.9.3: same failures);
  without Reforged, -25 set by hand: `known_bugs::CA-KB1: an artifact with a negative head chance goes through MSU's
  serialization emulator` (also in the code env, where Reforged 0.9 doesn't boot). Observed, the users' error word for word:
  ```
  ASSERT CA-KB1: onSerialize throws in writeU8: expected null, got "The value of the variable '-25' is not acceptable"
  ASSERT CA-KB1: artifacts MSU can't serialize: expected [], got ["scripts/items/weapons/artifact/artifact_fencing_sword: The value of the variable '-25' is not acceptable"]
  ```
  Only the fencing sword: under Reforged its `ChanceToHitHead` is -25 (`artifact_fencing_sword.nut`, the Reforged
  branch of `create`), and `randomizeValues` never raises a negative one.
- Cause, verified: MSU's emulator rejects values outside 0..255. The 3.5.1 remap 231 → -25 on deserialize covers the
  game's own writer: a real save/load keeps -25 (`reforged::artifacts keep their rolled stats across a real save` passes).
- Expected: any writer works; e.g. write `ChanceToHitHead + 256` when negative (still U8, the existing deserialize
  remap reads it back) or clamp at 0 for the emulator.

### KB2. `the index 'ca_getCamps' does not exist` spam from build_citystate_camp_action — open/unclear (not reproduced; older Crock Pot is a confirmed trigger)
- Source: Discord Reforged thread https://discord.com/channels/1006908336991645757/1180373120415178854/1414419759893708982
  (2025-09-08, "southern village contract doesn't appear at all"),
  https://discord.com/channels/1006908336991645757/1180373120415178854/1441517239894544615,
  https://discord.com/channels/1006908336991645757/1180373120415178854/1443604724543787108; Reforged dev replies
  in `discord_search.jsonl` msgs 1447675423852068874, 1426059736226205788, 1409281521273274378; logs
  `logs/Reforged/1441517239894544615/`, `1443604724543787108/`, `1447657982493196309/` (hundreds of lines each).
  Darxo reproduced it and blames **Crock Pot**: errors start once a game is loaded
  (https://discord.com/channels/1006908336991645757/1138845062969704509/1447686082907865218, 2025-12-08; same thread as
  `discord_search.jsonl` msg 1447675423852068874).
- Setup: Reforged + **Hardened** in every log seen, C&A 3.5.1 and 3.5.2; only the city-state action fails, never the noble one.
- Symptoms: `the index 'ca_getCamps' does not exist` at `onUpdate -> scripts/factions/actions/build_citystate_camp_action.nut : 12`
  every faction update.
- Suspected code: `camps_and_artifacts/camps_and_artifacts/factions/faction.nut:1-48` (hook applied via
  `mods_hookExactClass("factions/city_state_faction")` and patching `cls[cls.SuperName]`) together with
  `camps_and_artifacts/camps_and_artifacts/config/faction_traits.nut:4` (action pushed to every faction with the
  OrientalCityState trait). Some faction with that trait evidently isn't a hooked `city_state_faction` instance under
  Hardened — not confirmed.
- Repro: vanilla+Reforged (Hardened if available) new campaign with Desert DLC; iterate `World.FactionManager` factions
  that have `build_citystate_camp_action`, call `ca_getCamps` (`"ca_getCamps" in faction` is false even when the method
  works: BB objects are tables with delegates, `in` doesn't look there); run `faction.update()` and assert no error.
  Also run it after a save/load; add Crock Pot if available.
- Not reproduced: with vanilla, Reforged 0.8.18 (`reforged::CA-KB2`), and Hardened 1.18.3 forced onto Reforged 0.8.18
  (it requires ≥ 0.9.0; its version error allowed), every city state has `ca_getCamps`, the camp actions update without
  errors before and after a load; Dynamic Spawns ≥ 0.5 wasn't available. With real Hardened 1.26.3 on Reforged 0.9.3
  (`hardened_bugs_ca::CA-KB2: ...`) and + Crock Pot 0.10.6 (`hardened_cp_bugs_ca::CA-KB2: ...`, 3 southern village
  factions) both pass: every faction's camp action updates without an error on a new campaign, after a save/load and
  over 3 days; only `city_state_faction` has `build_citystate_camp_action`. Hardened adds nothing to the path.
- Crock Pot, mechanism confirmed: `discord_bugs_crock_pot::CA-KB2: with Crock Pot, C&A camp actions update without
  errors, also after a load` passes (Reforged 0.8.18 + Crock Pot 0.8.0, later Reforged 0.9.3 + Crock Pot 0.10.6): 3
  Crock Pot southern-village factions (`cp_southern_settlement_faction`, typed `OrientalCityState`), only the 3
  `city_state_faction`s have the action, no error before or after a load or in 2 days. `...CA-KB2 mechanism: ...` passes:
  the action on a Crock Pot village faction throws the users' error. Crock Pot gives that faction the `OrientalCityState`
  trait (`mod_crock_pot/hooks/factions/faction_manager.nut:90-91`), and vanilla `faction.addTrait` (also called in
  `onDeserialize`) would add C&A's action; Crock Pot 0.8.0 overrides `addTrait` to skip the city-state actions
  (`scripts/factions/cp_southern_settlement_faction.nut:116-129`, file dated 2025-12-12, four days after Darxo's repro).
  So older Crock Pot versions hit it. C&A could still guard (`build_citystate_camp_action.onUpdate`: skip factions that
  aren't `city_state_faction`).

### KB4. Barbarian Thrall using Barbarian Fury crashes the game — open, unclear (no full log; only the tail was posted), not reproduced
- Source: Nexus bug https://www.nexusmods.com/battlebrothers/mods/678?tab=bugs&issue_id=1033231 (2026-01-19)
- Setup: Legends + C&A 3.5.1/3.5.2 only; the save is unplayable without C&A.
- Symptoms: `Barbarian Chosen uses skill Barbarian Fury` → `Core A critical exception occured` with the script stack
  `think -> scripts/ai/tactical/agent.nut : 174 <- onProcessAI -> scripts/states/tactical_state.nut : 1456`.
- Suspected code: not located (native crash; Barbarian Fury swaps positions — maybe an oversized C&A camp party / artifact item on a barbarian under Legends).
- Repro: Legends; battle vs a C&A barbarian camp (`barbarian_sacred_grove_location`) with a thrall having `barbarian_fury_skill`; run the AI for several rounds and assert no crash. Low priority unless the engine runs Legends.
- Not reproduced on Legends 19.4.23: `legends_bugs_ca::CA-KB4 legends: ...`, three AI-vs-AI battles against Legends'
  `Barbarians` spawn (200 resources) with C&A loaded end without errors (16 700–27 500 frames each). C&A's sacred grove
  party wasn't used.

### KB5. Camp tooltips disappear when the revealed camp is out of view range — open (author: "Known issue")
- Source: Nexus bug https://www.nexusmods.com/battlebrothers/mods/678?tab=bugs&issue_id=860914 (3.4)
- Suspected code: not located (vanilla behaviour for friendly/allied locations).
- Repro: reveal a noble camp (`setDiscovered(true)`), move the party far away, call `getTooltip()` on the location → assert it lists troops as for other discovered lairs.
- Not tested: world-map UI.

### KB6. Artifact shields keep vanilla durability under Reforged — open, reproduced (author acknowledged "will need to be updated")
- Source: Nexus post https://www.nexusmods.com/battlebrothers/mods/678?tab=posts&jump_to_comment=144655593 (2024-10-01)
- Suspected code: `camps_and_artifacts/scripts/items/shields/artifact/*.nut` (hard-coded base stats).
- Repro: Reforged on; compare `getConditionMax()` of each artifact shield with its base Reforged shield — assert it is not lower.
- Test (fails, medium, balance): `reforged::CA-KB6: artifact shields are at least as durable as named ones under
  Reforged`. Observed (condition max before the random roll, which can at most double it):
  ```
  artifact_golden_round_shield 50 vs named/named_golden_round_shield 300
  artifact_sipar_shield 60 vs named/named_sipar_shield 300
  artifact_orc_heavy_shield 72 vs named/named_orc_heavy_shield 300
  ```
- Cause, verified: Reforged raises the base shields 3–6× (`3rdparty/reforged/mod_reforged/hooks/items/shields/`), and
  the named ones inherit that; the Reforged branch of each artifact shield only sets `ReachIgnore`. The schrat shield
  has no named counterpart and isn't compared.

### KB7. Plain Handgonne shows as "Famed" with C&A installed (Legends, SSU) — unclear, no reply, not reproduced
- Source: https://discord.com/channels/547043336465154049/1167322754991800390/1341341539431092378 (2025-02-18)
- Suspected code: not located (C&A adds `ItemType.Artifact` and hooks `items/item.getDescription`, `camps_and_artifacts/scripts/!mods_preload/mod_camps_and_artifacts.nut:61-72`).
- Repro: create `scripts/items/weapons/oriental/handgonne`, assert `!isItemType(Named)` and the description has no "Famed".
- Not reproduced: vanilla (`known_bugs::CA-KB7`): a handgonne isn't Named, nor Artifact, its description has no
  "Famed", and no single-bit item type shares Artifact's bit. Legends 19.4.23 (`legends_bugs_ca::CA-KB7 legends: a plain
  Handgonne isn't Famed` passes): no Named/Artifact flag, no "Famed" in the tooltip. The report also had SSU, which
  doesn't boot on Legends 19.4.

### KB8. Ice arrows tooltip says "freeze", effect is Chilled — unclear (cosmetic), reproduced
- Source: https://discord.com/channels/1006908336991645757/1180373120415178854/1273624779231989894 (2024-08-15)
- Repro: tooltip of the imbued freezing ammo vs the applied effect id (`effects.chilled`).
- Test (fails, low): `known_bugs::CA-KB8: freezing arrows chill, and their tooltips say so`. Observed:
  `PROBE tooltips = ["Freezing Arrows", "Freezes target on hit", "Will freeze a target on hit"]`; a hit adds
  `effects.chilled` (asserted, passes).
  ```
  ASSERT CA-KB8: tooltips promise freezing: expected [null, null], got [1, 6]
  ```
- Cause: `scripts/items/ammo/artifact_ammo.nut` (`effects.ice.Tooltip`) and
  `scripts/skills/special/campart_ice_ammo.nut` (`onQueryTooltip`, `m.Description`).

### KB16. Legends: artifact armor isn't layered, camp-dropped armor attachments don't fit layered armor, big camps use static vanilla spawn lists — open, reproduced (acknowledged limitation; hackflow considers dropping armor for Legends)
- Sources: Legends thread https://discord.com/channels/547043336465154049/1167322754991800390/1522381465512443979
  (hackflow 2026-07-02: "maybe I should just drop weapons and ammo only for Legends. Unless someone will implement and
  test layered armors"), .../1522579506345545788 ("aside from SSU and armor being not layered it works"),
  .../1567729950360866977 (lilpod13 2026-11-05: "Artifact armors are not layered, and armor attachments dropped from
  camps don't work with layered armor. Some camps have specific outdated spawn lists … noble castles will only have
  vanilla enemies and never any legends elite enemies"). Same static-party remark for Reforged in 2024
  (https://discord.com/channels/1006908336991645757/1180373120415178854/1194987482018754590).
- Setup: Legends 19.x.
- Symptoms: artifact armors behave as single-piece vanilla armor; attachments from camp loot can't be attached; camp
  garrisons never contain faction-rework units.
- Suspected code: `camps_and_artifacts/scripts/items/armor/artifact/artifact_armor.nut` (vanilla `armor` base);
  static party definitions in `camps_and_artifacts/camps_and_artifacts/config/spawnlist_*.nut`.
- Repro: with a Legends stub/real Legends, roll 50 artifact armors and the camp loot tables; assert each armor is
  wearable with Legends' layer system (or that no armor is rolled when Legends is present, if that's the chosen fix);
  spawn a noble castle and assert its party uses the faction's current spawn list.
- Tests, two fail on Legends 19.4.23: `legends_bugs_ca::CA-KB16 legends: artifact body armors are Legends layered
  armor`: all 9 artifact body armors are vanilla `armor`, none a `legend_armor` (a starting Legends bro wears
  `legend_armor_gambeson`). `legends_bugs_ca::CA-KB16 legends: armor attachments C&A camps drop fit a bro's layered
  armor`: each of the 8 vanilla `armor_upgrades/*` the C&A locations put in their loot (e.g.
  `bandit_usurper_location.nut:81-88`) throws `the index '-1' does not exist` in its `onUse` on a bro in Legends armor:
  Legends' `legend_armor.setUpgrade` (`scripts/items/legend_armor/legend_armor.nut:444`) indexes
  `m.Blocked[_upgrade.getType()]`, and a vanilla upgrade's type is -1. So camp-dropped attachments are unusable (a
  script error in the real game) under Legends. The garrison part (camps using static vanilla spawn lists) isn't tested.

### KB17. SSU ≥ 8.0 (Legends) incompatible, "maybe because of the Dryad faction" — unclear (no log, no details), not feasible to test
- Source: https://discord.com/channels/547043336465154049/1167322754991800390/1522597775790047373 (silverwolf63,
  2026-07-03, reply to hackflow's "there were some discussion in SSU thread, maybe that was fixed").
- Suspected code: C&A's per-faction hooks (`camps_and_artifacts/camps_and_artifacts/factions/faction.nut`,
  `config/faction_traits.nut`) assume a fixed faction set; a new faction type may lack the hooked methods (cf. KB2
  `ca_getCamps`).
- Repro: if SSU is loadable, Legends + SSU 8 new campaign; iterate all factions, run `update()` 50 times; assert no
  error; enter one C&A location.
- SSU 8.5.2 doesn't boot on Legends 19.4.23 (`~/projects/bbm/bbtales/mods/VERSIONS.md`). With Legends alone
  `legends_bugs_ca::CA-KB17 legends: every faction updates without errors, also after a load` passes.

### KB18. Legends: a cultist bro in artifact armor or helmet makes the save unloadable — open, reproduced (found 2026-12-15)
- Source: Breaky on the Legends Discord, 2026-12-15 ("has a high chance of bricking your game"); a 2024-02-04
  report (lost save after clearing late camps) and the 2024-03-23 Nexus log with `'Upgrades' does not exist` in
  `perk_legend_specialist_cult_hood.nut` may be this.
- Cause: Legends' cultist perks read `item.m.Upgrades` of the worn head/body item in `onAfterUpdate`, assuming layered
  armor: `perk_legend_specialist_cult_hood` / `_cult_armor` (19.4), `perk_legend_dedication` / `perk_legend_penance` (20).
  An artifact item has no `Upgrades`; the error leaves `skill_container.m.IsUpdating` true, so the bro's skills stop
  updating; on load it throws out of `skill_container.onDeserialize` and `loadCampaign` fails.
- Symptoms: the game: "Class/Structure with key ... is not registered", "the save is probably corrupt".
- Test: `legends_bugs_ca::CA-KB18 legends: a cultist bro takes artifact armor and helmet without errors` fails on
  Legends 19.4.23 and 20.0.0: equipping `artifact_wolf_helmet` and `artifact_black_leather_armor` on a bro with the
  cultist head/body perks throws `the index 'Upgrades' does not exist` and leaves his skill container `IsUpdating`, so a
  trait added after it never lands. Loading the save then throws from `skill_container.onDeserialize`: in code out of
  `loadCampaign`, in engine the load never ends, in the game (`--env game`) a critical error "the save is probably corrupt".
- Not tested: a bro without these perks in the same items; Legends' `perk_legend_small_target` (with Fashionable)
  calls `getUpgrade()` of the worn items too.

## Fixed

### KB3. Battle maps sometimes generate as the arena floor → crash/infinite loading entering a C&A location — fixed in C&A 3.6.1 (vanilla root, V2 in `../../VANILLA_BUGS.md`)
- Source: https://discord.com/channels/1006908336991645757/1180373120415178854/1253396125524955156 (2024-06-20, log
  `logs/Reforged/1253396125524955156/log.html`), .../1489654728131608680 (2026-04-03), .../1300450498653978698
  (fortress not destroyed after win); `discord_search.jsonl` msg 1356535692657950921 (Reforged dev: known random crash
  entering locations with C&A or Crock Pot). More logs with the same stack: `discord_logs/reforged_1359204856799301632_log.html`
  (https://discord.com/channels/1006908336991645757/1359204856799301632/1359204856799301632, 2025-04-08, contract to destroy
  "New Turmfeste"; Darxo: "common but harmless crash when using mods that add new locations, reload"),
  `discord_logs/reforged_1201375913405849712_log.html`
  (https://discord.com/channels/1006908336991645757/1201375913405849712/1201375913405849712, 2024-01-29, C&A 3.3, camp during
  the Undead crisis).
- Setup: Reforged; undead necropolis / artifact camps. A reload usually avoids it.
- Symptoms: `the index 'setFlipped' does not exist` at `fill -> scripts/mapgen/templates/tactical/locations/tactical_arena_floor.nut : 101`
  `<- initMap -> scripts/states/tactical_state.nut`; or an endless loading screen.
- Root cause, Darxo (2026-05-06, Reforged thread "LocationTemplate"):
  https://discord.com/channels/1006908336991645757/1501460748554207273/1501461583422034011 and
  https://discord.com/channels/1006908336991645757/1501460748554207273/1501597634421325985 — vanilla
  `location.create()` does `this.m.CombatLocation = clone this.Const.Tactical.LocationTemplate`, a shallow clone, so
  every location shares one `Template` array with the global; contracts/events (vanilla `arena_contract.nut`) write
  `Template[0] = "tactical.arena_floor"` into it, and locations that don't set `Template[0]` themselves then generate an
  arena floor → `the index 'setFlipped' does not exist` at `tactical_arena_floor.nut : 101`. Darxo's repro: new campaign →
  arena fight → save → load → attack the Black Monolith → stuck loading. Lord Midas opened a vanilla bug report and a
  Modular Vanilla fix PR (https://github.com/Battle-Modders/mod_modular_vanilla/pull/96,
  https://discord.com/channels/1006908336991645757/1501460748554207273/1502533348772282418).
  C&A side: four C&A locations never set the template — `camps_and_artifacts/scripts/entity/world/locations/barbarian_sacred_grove_location.nut`,
  `bandit_usurper_location.nut`, `goblin_warrens_location.nut`, `undead_damned_city_location.nut` (each `create()` only
  calls `this.location.create()` at line 10; a hint before the root cause was known: vanilla treats null as "no
  template"). Darxo also claimed all the others write `this.m.CombatLocation.Template[0] = ...` into the shared array
  (e.g. `noble_tower_location.nut:14`), tainting it for vanilla unique locations, and proposed assigning a fresh array,
  `this.m.CombatLocation.Template = ["tactical.human_camp", null]` (and `[null, null]` or an explicit template in the four).
- Repro: spawn each C&A location type, start combat on it N times with different seeds (`World.State.enterLocation`/
  `startScriptedCombat` with `LocationTemplate = loc.getCombatLocation()`), assert that the map template is not
  `tactical.arena_floor` and `initMap` throws nothing. Then the arena path: headless campaign; run `arena_contract`'s
  template setup (or set `::Const.Tactical.LocationTemplate.Template[0] = "tactical.arena_floor"` the way it does via a
  cloned table); create each C&A location class and assert `loc.m.CombatLocation.Template[0] != "tactical.arena_floor"`
  and `::Const.Tactical.LocationTemplate.Template[0] == null` after creating every C&A location.
- Not reproduced without an arena fight (`reforged::CA-KB3: ...`): 33 fights (11 C&A location types × 3 map seeds,
  Reforged) built their maps without errors, with the location's template (or none, for the 4 types without one).
  Started through `startScriptedCombat` with the location's `CombatLocation`, not by walking into the location.
- Reproduced via the arena, cause verified with a correction: `discord_bugs::CA-KB3: after an arena fight C&A locations
  don't get the arena floor`, `discord_bugs::CA-KB3: after an arena fight and a reload, a goblin warrens fight gets its
  own map` — `./bbtales.py ../mods/camps_and_artifacts/tales/tale_discord_bugs.nut` (vanilla, launch `discord`). Observed:
  ```
  PROBE global Template after an arena fight = ["tactical.arena_floor", null]
  PROBE vanilla locations without a template = {abandoned_fortress = "tactical.arena_floor", battlefield = "tactical.arena_floor", undead_monolith = "tactical.arena_floor"}
  ASSERT CA-KB3: C&A locations with the arena floor: expected [], got ["bandit_usurper", "barbarian_sacred_grove", "goblin_warrens", "undead_damned_city"]
  PROBE goblin warrens template after the load = ["tactical.arena_floor", null]
  ASSERT CA-KB3: fights on the arena floor (arena spectators on the map): expected [], got [["tactical.forest", 2, 103], ["tactical.steppe", 1, 156], ...]
  ```
  After the save/load (Darxo's path) the global stays tainted for the session, a new goblin warrens gets
  `tactical.arena_floor`, and fights started with its `CombatLocation` are arena maps (100–157 spectators). The users'
  crash didn't happen headless: it needs `tile.spawnObject` to return null on a tile the template can't use, which never
  happened in these 5 maps. Vanilla `arena_contract.nut:557-560` ("Start" option) does
  `p.LocationTemplate = clone this.Const.Tactical.LocationTemplate; p.LocationTemplate.Template[0] = "tactical.arena_floor"`,
  a shallow clone, so it writes into the global `::Const.Tactical.LocationTemplate.Template`. `location.create()`
  (`entity/world/location.nut:196-197`) clones the table *and* its `Template`, so every location created later copies
  the tainted `[0]`; those that never set `Template[0]` keep it: C&A's `bandit_usurper`, `barbarian_sacred_grove`,
  `goblin_warrens`, `undead_damned_city` and vanilla's `undead_monolith`, `abandoned_fortress`, `battlefield`.
- The "others taint the global" part is wrong for vanilla 1.5.2: `discord_bugs::CA-KB3: C&A locations keep their
  template arrays to themselves` passes (a control test): each location has its own array, the global stays
  `[null, null]` after creating all 11, because `location.create()` clones `Template` too.
- Fix: the four set `this.m.CombatLocation.Template[0]` to the map of their vanilla kin — goblin warrens
  `tactical.goblin_camp` (as goblin_city), bandit usurper `tactical.human_camp` (bandit_hideout), sacred grove
  `tactical.barbarian_camp` (barbarian_sanctuary), damned city `tactical.ruins` (undead_necropolis).

### KB9. Artifact armor +2 fatigue recovery stacked every battle — fixed in 3.5.0 ("fixed stacking stamina regen")
- Source: Nexus bug https://www.nexusmods.com/battlebrothers/mods/678?tab=bugs&issue_id=902060 (3.4);
  https://discord.com/channels/1006908336991645757/1180373120415178854/1296515050844192840
- Repro (regression): give an armor with the fatigue-recovery roll, run 3 battles (or `onCombatStarted`/`onCombatFinished` x3), assert `FatigueRecoveryRate` bonus stays +2.
- Regression test `known_bugs::CA-KB9` passes.

### KB10. Head-hit chance overflow (200%+ armor ignore / "200% chance to hit head") — fixed in 3.5.1 (on deserialize; see KB1 for the leftover)
- Source: https://discord.com/channels/1006908336991645757/1180373120415178854/1273622454421553162

### KB11. Item Spawner / Origin Maker show no items: `the index 'Flags' does not exist` — fixed in 3.4 (Item Spawner) and 3.5.2 (Origin Maker)
- Source: Nexus bug https://www.nexusmods.com/battlebrothers/mods/678?tab=bugs&issue_id=767420; posts
  https://www.nexusmods.com/battlebrothers/mods/678?tab=posts&jump_to_comment=132535238 and ...=135512145; another
  Origin Maker report with the stack through `scripts/!mods_preload/mod_camps_and_artifacts.nut : 32` →
  `mod_origin_maker_helper_process...`: https://discord.com/channels/965324395851694140/1390298133002584065/1390790898161422528
  (BB Modding, 2025-07-04, C&A 3.5.1), predates the 3.5.2 fix (2025-10-23).
- Error: `the index 'Flags' does not exist` at `scripts/!mods_preload/mod_camps_and_artifacts.nut : 27` — creating artifact items in the main menu, without `World`.
- Repro (regression): with no world loaded, `::new()` every script in `scripts/items/**/artifact/` → assert no error.
- Regression test `menu::CA-KB11` passes.

### KB12. Noble/city-state camps spawned endlessly, blocking other camps — fixed (Nexus bug status Fixed; 3.6.0 "spread camps out more")
- Source: Nexus bug https://www.nexusmods.com/battlebrothers/mods/678?tab=bugs&issue_id=850446; https://discord.com/channels/1006908336991645757/1180373120415178854/1391729940831146044

### KB13. Legends 18.1.1 stuck at world generation (stray `orc_fortress_location.cnut`, `the index 'Type' does not exist` at `camps_and_artifacts/factions/actions/build_orc_camp_action.nut : 40`) — fixed in 3.1
- Source: https://discord.com/channels/547043336465154049/1167322754991800390/1168294391744581653

### KB14. 3.1 regression requiring stdlib (`the index 'std' does not exist` at `scripts/items/armor/artifact/artifact_armor.nut : 31`) — fixed in 3.2
- Source: https://discord.com/channels/547043336465154049/1167322754991800390/1173993455232483328

### KB15. Artifact Three-Headed Flail rolls with very low / negative damage — fixed in 3.5.1 (`346bed5`, "fixed artifact 3-headed flail")
- Source: https://discord.com/channels/1006908336991645757/1006909310615441508/1327138610033721385 (Reforged #general,
  2025-01-10; Darxo: "This is a bug with your camps and artifacts mod"; reply to the screenshot msg 1327098886925324462),
  author: https://discord.com/channels/1006908336991645757/1006909310615441508/1327145742308999283 ("base values for
  artifact three headed were set low — ancient base script").
- Setup: Reforged; C&A < 3.5.0 (item still labelled "Famed Item", fixed in 3.5.0).
- Symptoms: artifact 3-headed flail with damage far below the plain weapon (negative rolled damage shown). Already
  rolled items keep the bad values after the fix (author: needs Dev Console to edit).
- Code now: `camps_and_artifacts/scripts/items/weapons/artifact/artifact_three_headed_flail.nut:27-28` (`RegularDamage = 30`, `RegularDamageMax = 75`).
- Repro (regression): create `artifact_three_headed_flail` 50 times; assert `m.RegularDamage > 0`, `m.RegularDamageMax >= m.RegularDamage`
  and min/max not below the vanilla `three_headed_flail`'s ×0.8. No regression test yet.

## Not bugs / skipped

- No artifacts (Tweaks and Fixes "See Named Items"), item loss after 200 days (out of memory), errors from Fantasy/nggh,
  duplicate zip in data, Legends goblin camps not counting for the legendary location, balance threads.
- Reproducible save corruption with Flesh and Faith+ / Stronghold / C&A + Lushken patch (Darxo could reproduce,
  culprit never identified, https://discord.com/channels/1006908336991645757/1283857645492502549/1298968825169186836, 2024-10-24);
  item with `ItemSlot.None` crash where Darxo guessed C&A, user had no artifacts
  (https://discord.com/channels/1006908336991645757/1284036971341025345/1284159549787344990); Legends abduction location
  "C&A tries to add gear" (vanilla placement bug per Legends dev,
  https://discord.com/channels/547043336465154049/1219677793990737960/1219835309081104535); Stronghold attack loop (fixed by
  reinstalling SSU); Legends/SSU "famed items break saves" (no log); difficulty/balance complaints; Lushken edited versions.
- C&A city-state camps in an odd place with World Parameters (Reforged 2024-11-01, …/1180373120415178854/1301832429991886890):
  no log, "looks like a bug", likely World Parameters.
- C&A items missing from Item Spawner (Legends 2026-07-03): broken NgGH install in the log
  (`discord_logs/legends_1522671554058653696_log.html`), no C&A errors.
