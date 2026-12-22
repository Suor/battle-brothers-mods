# Elite Few (Master Bros) — bugs

Reports collected 2026-11-11 from: a fresh full crawl of the Nexus Bugs and Posts tabs of
https://www.nexusmods.com/battlebrothers/mods/665 (`bugs.jsonl`/`posts.jsonl` in the session scratchpad, cross-checked
with `service/data/nexus_hackflow.jsonl`), per-mod Discord threads (`service/data/discord_reforged_mods.jsonl`,
`discord_legends_bbmodding_mods.jsonl`), Discord searches (`discord_search.jsonl`, `discord_help_hidden.jsonl`,
`norm/*.jsonl`), the user logs in `service/data/logs/**` (grepped for stack frames inside the mod's dirs), and the fix
history (CHANGELOG, tags with their dates, `FIX.md`, `TO_RELEASE.md`). A Discord deep search on 2026-11-12 (KB8–KB10)
covered Legends, Reforged and BB Modding: every mod's display name, short forms, id and zip name, "hackflow",
hackflow's own messages (author id; BB Modding capped at 1000 of 1772) and mentions of him; plus a sweep of the 300
newest log.html attachments not collected before (120 Legends, 120 Reforged, 60 BB Modding) for stack frames in
hackflow mods' files; logs in `service/tools/discord_deep/discord_logs/` (listed in its `INDEX.md`), scripts
`service/tools/discord_deep/discord_deep*.py`. Pure feature requests, install errors (missing stdlib/Modern Hooks, mod
unzipped) and "another mod is the culprit" threads are skipped or get one line.

Links: Nexus posts `https://www.nexusmods.com/battlebrothers/mods/665?tab=posts&jump_to_comment=<id>`, Nexus bugs
`...?tab=bugs&issue_id=<id>`; Discord `https://discord.com/channels/<guild>/<thread>/<msg>`, guilds: Legends
547043336465154049, Reforged 1006908336991645757, BB Modding 965324395851694140. Entries from `discord_search.jsonl`
or `discord_help_hidden.jsonl` have no channel id in the data, so they are cited by file + message id.
"Fixed in X" is inferred from CHANGELOG entries plus tag dates against report dates; where the match is not
explicit it says so. Code paths are relative to `mods/`.

Tests: headless scenario tests in this dir (overview with commands in `~/projects/bbm/bbtales/OTHER_MODS_RESULTS.md`),
commands from `~/projects/bbm/bbtales`; test ids `EF-KB<n>` are entry <n>, `EF<n>` are bugs the tests found. First run
2026-11-12 on the working tree (2.5.0), Reforged 0.8.18 (Legends/SSU/Hardened/PTR not available); then with the real
mods from `~/projects/bbm/bbtales/mods/VERSIONS.md`: Reforged 0.9.3 + Hardened 1.26.3, Crock Pot 0.10.6, Legends
19.4.23, Clever Recruiter 2.1.8 (2026-11-12). Every status below is the same packed and with `--isolate`. "Reproduced"
= a test fails naming the bug; "passes" = regression test green. Code refs: `preload` =
`elite_few/scripts/!mods_preload/z_elite_few.nut` (line numbers as of 2.5.0).

## Open

### KB4. SSU: city view / recruit list doesn't open — unclear, no reply
- Source: https://discord.com/channels/547043336465154049/1179715231803514910/1339048585873985588 (2025-02-12)
- EF-KB4 not feasible: SSU 8.5.2 doesn't boot on Legends 19.4.23.

### KB9. Legends 18 + PTR: new campaign fails, `wrong number of parameters` in the `fillTalentValues` wrapper — unclear, not reproduced (EF 2.4.0; a helper said EF works with PTR+SSU; no author reply)
- Source: https://discord.com/channels/547043336465154049/1206361038258438205/1206361038258438205 (Legends help,
  2024-02-11, "every time I start a new world"); https://discord.com/channels/547043336465154049/1206361038258438205/1206391669554155582
  ("Elite Few error. Remove mod"). Log `discord_logs/legends_1206361038258438205_log.html` (also lacks Modern Hooks).
  ```
  Script Error: wrong number of parameters
    at concat_call -> scripts/!mods_preload/z_elite_few.nut : 58
    at -> scripts/!mods_preload/z_elite_few.nut : 116            (_num = 3, _force = False)
    at concat_call -> scripts/!mods_preload/z_elite_few.nut : 58
    at -> mod_ptr/hooks/entity/tactical/player.nut : 113
    at onSpawnAssets -> scripts/scenarios/world/rangers_scenario.nut : 44
  ```
- Suspected code: `elite_few/scripts/!mods_preload/z_elite_few.nut:117-118` (`fillTalentValues` wrapper → `call.super()`
  forwards the caller's args to the wrapped function via `concat_call`, lines 55-58); the wrapped (PTR/Legends 18)
  function rejects the arg count. Not reproducible without PTR; Legends 18 is obsolete.
- Repro: stub `player.fillTalentValues(_num)` with one parameter, call it through EF's wrapper as `fillTalentValues(3)`
  and `fillTalentValues(3, false)`; assert no error and that the stub got the same args the caller passed.
- Not reproduced: `legends_bugs_elite_few::EF-KB9 legends: ...` passes: Legends 19.4's `fillTalentValues(_num, _force =
  false)` through EF's wrapper with `(3)`, `(3, false)`, `(2, true)`. PTR has no current version.

### EF2. With Clever Recruiter 2.1.8 every recruit is rolled for master twice — medium, reproduced (found by the tests)
- Test: `cr218_cr_bugs_elite_few::EF2 cr218: Elite Few rolls a recruit's master once` (vanilla + CR 2.1.8).
- Observed (selectMode roll, multiplier 20, 40 sellswords): 80 rolls, 38 masters (Legends, one roll each: 23);
  `ASSERT EF2: recruits whose master trait doesn't match the real roll: expected 0, got 5`.
- Cause: CR 2.1.8's `character_background.buildAttributes` hook (`clever_recruiter/character_background.nut`) calls
  the original twice for every player (its `CleverRecruiter_MaxAttributes` is set in `player.create`): once with
  every `Math.rand` pinned to its max, then for real. Elite Few's `buildAttributes` wrap (preload:178-200) is inside
  it and rolls (its own rng) and adds `trait.master` each time, so the master chance is roughly doubled and a bro
  can keep the trait from the max pass with non-master attributes. Under Legends the wrap order differs and only
  one roll happens (`legends_cr_bugs_elite_few::EF2` passes). EF-side fix: skip `rollMaster` while
  `::CleverRecruiter.RealRand != null` (CR's pinned pass).

## Fixed

### KB1. Hardened: negotiating contract pay leads to an empty dialog, soft lock — fixed in 3.0.0 (`96a3a9a`, "fixed Hardened's negotiation rounds not restarting")
- Source: `discord_search.jsonl` msgs 1509702330881147011 (2026-05-28) and 1460221863920668756 (2026-01-12), Reforged
  "Hardened" thread. Darxo reproduced it
  (https://discord.com/channels/1006908336991645757/1138845062969704509/1460237401640275988, 2026-01-12) and again
  (https://discord.com/channels/1006908336991645757/1138845062969704509/1509951256125243582, 2026-05-29: "already got
  reported… couldn't make sense of the passage"); Darxo 2026-08-23: "only aware of a compatibility issue with Elite Few and
  Hardened in those negotiation screens" (https://discord.com/channels/1006908336991645757/1283857645492502549/1541115185232744480).
- Setup: Reforged + Hardened + Elite Few 2.5.0.
- Suspected code: `elite_few/scripts/!mods_preload/z_elite_few.nut:55-77` — `markInScreen` wraps `setScreen` in anonymous
  `concat_call` functions. Hardened's `contract.setScreen` hook (`3rdparty/Hardened/mod_hardened/hooks/contracts/contract.nut:75`)
  checks `::Hardened.getFunctionCaller() != "processInput"` and otherwise forces `_restartIfAlreadyActive = false`; behind
  Elite Few's wrapper the caller is never `processInput`, so re-entering the same negotiation screen doesn't restart it.
  The wrapper also drops `setScreen`'s return value.
- Repro (engine-agnostic): hook `contracts/contract.setScreen` innermost with a probe recording `getstackinfos(2).func`;
  call `contract.processInput(option)` that calls `setScreen` → assert the recorded caller is `processInput`. With Hardened: negotiate twice on the same screen, assert `ActiveScreen` has options.
- Reproduced with a stub (medium): `hardened_stub::EF-KB1: ...` — `./bbtales.py ../mods/elite_few/tales/hardened_{stub,control}.nut`,
  with `mod_hardened_stub` (Hardened's hook and its `getFunctionCaller`, copied):
  ```
  ASSERT callers seen by the hook: expected ["processInput"], got ["acall"]
  ASSERT screen restarted by the option: expected 2, got 1
  ```
  Without Elite Few (`hardened_control.nut`) the same test passes. `markInScreen` (preload:72-77) replaces `setScreen`
  with `wrap()`, which calls the original through `concat_call` → `acall`; Hardened's hook (applied inside it) walks the
  stack to the first named frame and finds `acall` (on the original maybe `concat_call`; neither is `processInput`).
- Reproduced with the real Hardened 1.26.3: `hardened_bugs_elite_few::EF-KB1 real Hardened: a negotiation round landing
  on the same screen restarts it` and `...: vanilla negotiation, asking for more pay restarts the screen` failed:
  `::Hardened.getFunctionCaller()` (spied) returned `acall`, so Hardened's `contract.setScreen` hook
  (`mod_hardened/hooks/contracts/contract.nut:79-90`) forced `_restartIfAlreadyActive = false`, and "We need to be paid
  more for this." (vanilla `negotiation_templates.nut`, returns `"Negotiation"`) didn't run the screen's `start()` again:
  `ASSERT EF-KB1: the next negotiation round ran start(): expected 2, got 1`. The screen kept the previous round's
  text and options: the users' soft lock. Control `tale_hardened_real_control_ef.nut` (same tests without Elite Few):
  both pass, caller `processInput`.
- Fix: event bros are told by the stack, not by a `setScreen` wrapper.
- 2026-12-21: Hardened 1.27.1 still lists this in its `documentation.txt` ("Compatibility with mods"); both
  KB1 tests pass on it with Elite Few 3.0.1 (`--env code` and `--env game`) and fail with 2.5.0.

### KB2. Exception inside an event/contract screen leaves every later bro rolled as an "event bro" — fixed in 3.0.0 (`96a3a9a`, "fixed an error in any event making all later bros roll as event ones"); found from code + logs, not user-reported as such
- Source: logs show `inEventOrContract = True` in frames when other mods throw inside `setScreen`
  (`logs/Reforged/1374197549677936663/log.html`, `logs/Legends/1383870213740695573/log.html`); possibly related to
  Nexus post https://www.nexusmods.com/battlebrothers/mods/665?tab=posts&jump_to_comment=147597215 (Legends 19: "brothers get master trait and full stat")
- Suspected code: `elite_few/scripts/!mods_preload/z_elite_few.nut:74-77` — `inEventOrContract = true; call.super(); inEventOrContract = false;` without try/finally.
- Repro: set `eventAll = true`; fire an event whose `start()` throws (a mock); then generate town recruits → assert none got `trait.master` because of `eventAll` (i.e. `inEventOrContract` is false again).
- Test (reproduced, medium): `core::EF-KB2: an error in an event screen doesn't leave the event flag on`. Observed
  (selectMode none, eventAll on): after an event whose screen throws, a plain recruit:
  `ASSERT a town recruit after the broken event is a master: expected false, got true`. The deliberate `a broken event`
  error passes the native `acall` of the wrapper and is logged as a SCRIPT_ERROR even though caught; the test expects
  it (`t.expectErrors`).

### KB3. Endless loading on Reforged while rolling a master for `MSU_dummy_player_character` — fixed in 3.0.0 (`25848b5`, "fixed MSU's dummy player made a master sometimes"); the endless loading itself unclear (workaround: select mode "none")
- Source: `discord_search.jsonl` msg 1391784028390035586 (Reforged #technical-help, 2025-07-07); the report thread:
  https://discord.com/channels/1006908336991645757/1283857645492502549/1391784088117182474 and
  https://discord.com/channels/1006908336991645757/1283857645492502549/1391799341701922848 (2025-07-07, "disabling the rolling
  for elite brothers in mod settings fixed it"; another user with EF has no issue).
- Suspected code: `elite_few/scripts/!mods_preload/z_elite_few.nut:178-200` (`buildAttributes` wrap runs `rollMaster` and adds `master_trait` to MSU's dummy player).
- Repro: Reforged + MSU; with selectMode "all", trigger MSU's dummy player creation (main menu → new campaign) → assert it finishes and the dummy has no `trait.master`.
- Test (partly reproduced, low): `reforged_all::EF-KB3: ...`. With selectMode "all" set before the campaign, the
  campaign starts normally (no endless loading here, Reforged 0.8.18) and `::MSU.getDummyPlayer()` has `trait.master`:
  `ASSERT dummy player is a master: expected false, got true`. Cause: the `buildAttributes` wrap rolls every
  background, including MSU's `msu_dummy_player_background` (whose `setStartValuesEx(.., false)` means "no traits").

### KB5. Legends 19.0: elite bros get only 1 talent / odd stats — probably fixed in 2.5.0 (Legends 19 support, 2025-04-28); not reproduced on Legends 19.4
- Source: Nexus posts https://www.nexusmods.com/battlebrothers/mods/665?tab=posts&jump_to_comment=147750068, ...=147597215
- `legends_bugs_elite_few::EF-KB5 legends: ...` passes: 30 masters have 4 talents each (plain bros 3) and higher mean
  attributes on all 8 (e.g. Melee Skill 58.1 vs 51.7).

### KB6. Tutorial contract not completing (return to village) — fixed in 2.4.1
- Source: Nexus post https://www.nexusmods.com/battlebrothers/mods/665?tab=posts&jump_to_comment=131992190; https://discord.com/channels/547043336465154049/1179715231803514910/1216358460325888030
- Repro (regression): tutorial scenario, finish the first fight, enter the village → assert the contract advances to the next screen.
- Not tested: needs the tutorial's first fight played.

### KB7. "Exclude dubious traits" ignored for event bros (Double Tongued) — fixed in 2.4.1
- Source: https://discord.com/channels/547043336465154049/1179715231803514910/1230523083971100725, ...1195757016749191349

### KB8. Clever Recruiter + Elite Few: `No overload matching this argument list found` while generating recruits — Clever Recruiter's bug (it patches `Math.rand`), fixed in Clever Recruiter 2.1.8
- Sources: BB Modding https://discord.com/channels/965324395851694140/965324396317278240/1257622395435352074 (Enduriel,
  2024-07-02: CR "switcheroos rand", EF wraps `buildAttributes`, master roll → `actor.setDirty` → `::Math.rand() + ::Math.rand()`
  breaks under CR; depends on queue order; author: "This is why I shy away from patching Math.rand()"; Enduriel said
  he'd fix it on his side); BB Modding
  https://discord.com/channels/965324395851694140/1222072028417364059/1278620446576873513 (2024-08-29, filed as "Bro
  Studio + CR", logs show Elite Few); Legends https://discord.com/channels/547043336465154049/1179715231803514910/1370681997558681720
  (2025-05-10, "been around for a while"; existing skipped log `logs/Legends/1370364408278286408/`);
  https://discord.com/channels/547043336465154049/616566479306883073/1416051379604160532 (2025-09-12, "tell hackflow master bros is incompatible with clever recruiter").
- Logs: `discord_logs/bbmodding_1278620446576873513_log_46.html`, `discord_logs/bbmodding_1278620446576873513_log-329.html` (Legends):
  ```
  Script Error: No overload matching this argument list found
    at -> scripts/!mods_preload/mod_clever_recruiter.nut : 43      (_a = NOT_A_NUMBER, _b = NOT_A_NUMBER)
    at setDirty -> scripts/entity/tactical/actor.nut : 457
    at onUpdateInjuryLayer -> scripts/entity/tactical/player.nut : 815
    ...
    at -> scripts/!mods_preload/z_elite_few.nut : 177              (master = True)
    at concat_call -> scripts/!mods_preload/z_elite_few.nut : 58
    at -> clever_recruiter/world_state.nut : 10
  ```
- Suspected code: `elite_few/scripts/!mods_preload/z_elite_few.nut:178-200` (`buildAttributes` wrap adds `trait.master`
  while CR's temp player is being built, which triggers `setDirty` inside CR's patched rand). EF-side mitigation: add
  the master trait without `setDirty` side effects, or skip rolling for CR's temp player.
- Repro: only with Clever Recruiter available: Legends/vanilla, `selectMode = "all"`, refresh a town's recruits through
  CR's `world_state` hook; assert no script error and recruits generated.
- CR 2.1.6 tests (`discord_bugs_cr.nut`, since removed; both passed, packed and `--isolate`): `EF-KB8: Clever
  Recruiter's temp player with Elite Few on all masters builds without an error`: with `selectMode = all` the campaign
  start (CR's `world_state.onInit`) and a repeat of its temp-player block make the temp player a master without an
  error; `EF-KB8 mechanism: a zero-argument ::Math.rand() under CR's swapped rand throws the users' error` — it does.
- Why vanilla is safe: both users' logs are Legends 18.2.7, where `skill_container.update` calls
  `setHitpointsPct` → `onUpdateInjuryLayer` → `actor.setDirty` (`this.Math.rand() + this.Math.rand()`).
  CR no-ops only `setHitpoints` on its temp player, so in vanilla adding `trait.master` never reaches
  `setDirty`. CR's swapped `Math.rand` calls the saved native as `::CleverRecruiter.RealRand()`, and the
  overload dispatcher looks the arity's leaf up on `this` (the CR table), so any zero-argument call fails.
  CR's bug, triggered by EF adding a skill during CR's swap; EF could skip rolling while
  `::CleverRecruiter.RealRand != null`. Engine note: CR 2.1.6's `::World.createRoster("mod_clever_recruiter")` fails
  headless (the engine wants an integer id); the test wrapped `createRoster`/`getRoster`/`deleteRoster` with `::toHash`.
- Not reproduced with CR 2.1.8: `legends_cr_bugs_elite_few::EF-KB8 cr218: ...` (Legends) and
  `cr218_cr_bugs_elite_few::EF-KB8 cr218: ...` (vanilla) pass: CR's `initBaseAttributes` and a town's
  `updateRoster(true)` with selectMode all. CR 2.1.8 calls the saved native as `RealRand.call(::Math)`, so a
  zero-argument `Math.rand()` no longer fails, and uses an integer roster id (`::toHash`), so the runner's roster-id
  workaround isn't needed.

### KB10. Legends/SSU-reworked bad traits still allowed on master bros (Deathwish with −3 MDef per surrounding enemy) — fixed in 3.0.0 (`4c0c151`, "Deathwish is a dubious trait under Legends")
- Source: https://discord.com/channels/547043336465154049/1179715231803514910/1197433918941560842 and
  .../1197479626272952330 (frederikn0912 + hackflow, 2024-01-18; Legends + SSU; author: "might be fixed in the mod
  too, just need to detect Legends and add to the list"). Double Tongued from the same report was made dubious in 2.4.1 (KB7).
- Suspected code: `elite_few/scripts/skills/traits/master_trait.nut:14-50` (Excluded) and `:52-69` (dubious) list no
  `trait.deathwish` / `trait.legend_deathwish`.
- Repro: Legends stub where `trait.deathwish` has a negative effect; roll 500 master bros; assert none gets Deathwish
  (or that the list is chosen per Legends presence).
- Reproduced on Legends 19.4.23: `legends_bugs_elite_few::EF-KB10 legends: no master rolls Deathwish`: 39 of 600
  masters got `trait.deathwish` (plain sellswords: 17 of 600). Legends gives it −3 Melee Defense
  (`mod_legends/hooks/skills/traits/deathwish_trait.nut`); `master_trait.nut` neither excluded it nor made it dubious.

### EF1. The master bonus to party strength doubles after a load — low/medium, fixed in 3.0.0 (`a2b6862`, "fixed party strength bonus of masters doubled after loading a save"); found by the tests
- Test: `core::EF1: master strength bonus stays the same across loads`
- Observed: a level 5 master farmhand adds 2.56 to `player_party.m.Strength`; after a load 5.12:
  `expected [2.56, 2.56, 2.56], got [5.12, 5.12, 5.12]` (packed: every test after the first
  already runs on a reloaded campaign; isolated: `[2.56, 5.12, 5.12]`). Enemy scaling is
  then computed from the doubled bonus for the rest of the session.
- Cause: `mods_hookNewObject("entity/world/player_party", ...)` (preload:206) wraps the party's
  `updateStrength` per object; on a campaign load Adam's mod_hooks fires the "new" hook for the
  player party twice — from its `World.getPlayerEntity` override (a new party object) and from
  its `onCampaignLoaded` pass over all parties (`!!redirect.nut` in `mod_hooks`, the same code in
  21.2 as in the runner's copy). `tale_newobject_control.nut` shows it without Elite Few
  (`[1, 2, 2]` wrapper calls per `updateStrength`). Not an engine divergence: script-only code
  paths. A class hook (`mods_hookExactClass`/Modern Hooks) or a guard like VAP's would avoid it.
- Fix: the bonus is hooked on the class.

## Not bugs / skipped

- Kingsguard event broken (Nexus bug 760647, actually Starting Perks by Background, see background_perks KB2), Clever
  Recruiter errors passing through Elite Few's wrapper (`logs/Legends/1370364408278286408/`), master bros' wage giving
  them away (changed in 2.5.0).
- "elite few appears in all errors" (user retracted: another error,
  https://discord.com/channels/547043336465154049/1179715231803514910/1226615116024516778); freeze starting a fight with
  Specialist Rework (`discord_logs/legends_1273234913545551954_log.html`: `calculateSpecialistBonus` in
  `specialist_skills_hooks`, not EF); Reforged seed freeze (`discord_logs/reforged_1285467978229354498_log.html`: `tnf_revisedNamedItems`,
  `mod_rpgr_raids`); Legends logs `legends_1371869457802199111_log.html`, `legends_1395739707823886396_log.html` (EF only in
  the mod list); "increase master chance over time", wrong mod name on the Legends compat list (feature/questions).
- Recruit's 4th talent only in the engine (2026-11-13) — low, a test harness difference, not a mod bug.
  `reforged_all::selectMode all under Reforged: a recruit is a master with 4 talents` failed only in the original
  (`--env game`): `expected [true, 4], got [true, 3]`. The master trait comes from a `mods_hookExactClass` on the
  background (applies everywhere); the extra talent from `mods_hookNewObject("entity/tactical/player")` (preload:132),
  which legacy mod_hooks fires only for `create()` of the rosters its `World.getRoster`/`getPlayerRoster` wrappers
  return, not of `World.createRoster`'s. `::Tales.recruit` made the roster with `createRoster` once
  `World.getRoster(id)` raised (the original), so no hook; the engine returns a roster for a missing id, so it went
  through the wrapper. `probes/game/ef_roster_hooks.nut`: `[master, talents]` for createRoster / getRoster /
  getPlayerRoster are `[true, 3]`, `[true, 4]`, `[true, 4]` in both, Tales.recruit `[true, 4]` engine vs `[true, 3]`
  original. Settlements make recruits through `getRoster`, so players get the talent. `::Tales.recruit` now creates
  through `getRoster` too.
