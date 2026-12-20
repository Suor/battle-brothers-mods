# Fun Facts — bugs

Reports collected 2026-11-11 from: Nexus Posts/Bugs tabs (https://www.nexusmods.com/battlebrothers/mods/764), Discord
mod threads (Reforged `1333021288096075786`, BB Modding `1283059183465529506`), Discord search for "fun facts" in
Legends/Reforged/BB Modding, `service/data/logs/` (user logs with `fun_facts/` stack frames), `service/jobs/`
(`hardened-fun-facts`, `broke-reforged-nested-tooltips*`), CHANGELOG, git history and the uncommitted working tree.
Discord deep search 2026-11-12: all hits of "fun facts", "fun_facts", "funfacts", "hackflow" mentions of Fun Facts on
Legends, Reforged and BB Modding (39 messages after 2023-09, ~12 contexts read, 7 logs downloaded to
`service/tools/discord_deep/discord_logs/`, `discord_logs/` below), plus a sweep of the 300 newest Discord logs: no new
Fun Facts bugs, five entries gained evidence. Released: 1.0.3 (tag `fun-facts-1.0.3`, 2025-06-14); at collection HEAD
had ~8 unreleased commits (temple/buys tracking, kill verbs, Pandora's Hobby compat) plus an uncommitted fix in
`scripts/mods/fun_facts/fun_facts.nut` (`setPlayer` no longer calls `getName()`, see KB1).

Headless scenario tests in this dir (2026-11-12/13, on the working tree), commands run from `~/projects/bbm/bbtales`;
each failing test was checked packed and with `--isolate`, and against the vanilla scripts
(`~/projects/bbm/base/scripts-base/`) to rule out an engine divergence. "1.0.3" says whether a test fails with the
released zip. Test ids: `KB<n>` is entry #n, `F<n>` are bugs the tests found that nobody reported. None of the F findings
depends on the uncommitted `setPlayer` change. Real third-party mods from `bbtales/mods/` (`VERSIONS.md`): Legends
19.4.23, Reforged 0.9.3, Hardened 1.26.3, Career Stats 1.0.2 (Nexus 569, newest; copied as
`mod_career_stats-1.0.2.zip`); with them `--isolate` and packed agree (all pass), no engine divergence met. The whole
suite in the page (`--env ui`, headless Chromium) and in jsdom gives the same statuses as headless and the page logged
no errors of the mod's; one exception in jsdom: `economy::ammo: what an archer shot` failed on `the index 'getActor' does
not exist` in vanilla's `shield.nut` (`applyShieldDamage` from `skill.onShieldHit`), a Squirrel error on a battle path
the page's timing led to (an arrow on a thug's shield), no page error.

Code refs: `ff.nut` = `fun_facts/scripts/mods/fun_facts/fun_facts.nut`, `fun_facts/<file>.nut` = hooks dir,
`preload` = `fun_facts/scripts/!mods_preload/mod_fun_facts.nut`.

Verification runs of the fix batches (pass/fail/skip):
- F1–F8, 2026-11-12: engine suite 63 → 67 tests (4 new), failures 16 → 9, the rest unchanged; bug tests also with
  `--isolate`. Code tests: F1, F2 (2), F5, F5b, F6, F7 (2) and saves F8 flip to pass. Mocks: F2, F5, F6, F7, F8 flip.
  Save compatibility: a campaign saved by old code (a struck-down survivor with the double count, a fallen bro, kills)
  loaded with the new code (put in place of the launch's `--snapshot` file): every bro's and fallen's packed stats and
  tooltips identical to what old code showed, no errors; a battle, save and load after it count right. `make check`:
  syntax, `test.nut` and gfx pass; the Rosetta check fails, as before the fixes, only because `rosetta -c … .` also
  extracts strings from `tales/`, `codetests/` and `mocktests/` (same in other mods with test dirs); on the mod's
  sources alone it's OK. `test.nut` opens its files fine under make; run bare (`squirrel test.nut`) it lacks
  `STDLIB_DIR` and `ROSETTA_DIR` from `../.env`, hence "cannot open the file". "Old" code in these runs = HEAD plus the
  uncommitted `setPlayer` change, built as `~/projects/bbm/bbtales/work/ff_old/` and mounted instead of the working copy.
- KB2, KB3, KB4, KB6, KB9, 2026-11-13: `./bbtales.py --env all -j 8 ../mods/fun_facts/tales/tale_*.nut` before → after:
  code 46/7/18 → 51/2/18, engine 60/8/2 → 66/3/2, jsdom 61/9/0 → 67/4/0, ui 61/9/0 → 67/4/0; exactly KB2 (engine,
  jsdom, ui), KB3, KB4, KB6, both KB9 (every env) flip to PASS, nothing else changes (still failing: F3 and both F4 as
  before, KB8 in jsdom/ui). `make test` passes; `mocktests` as before but KB9 renamed (F4 still fails there).
- KB8, 2026-11-13, the same run before → after: code 53/2/18 → 53/2/18, engine 67/4/2 → 67/4/2, jsdom 68/5/0 →
  69/4/0, ui 69/4/0 after; only `ui_career_stats::KB8` flips to PASS (jsdom, ui), `career_stats::KB8` passes with its
  new expectation. The before run's ui lost its bugs and economy launches (F2, ammo ERROR); they ran as usual after.
- F3, F4, 2026-11-13: `taskset -c 0-11 bbtales --env all -j 8 ../mods/fun_facts/tales` before → after: code 52/3/18 →
  56/0/18, engine 68/3/2 → 72/0/2, jsdom 70/3/0 → 74/0/0, ui 70/3/0 → 74/0/0; exactly F3 and both F4 tests flip to
  PASS in every env, plus the new F3 test. With `-r 'mod_fun_facts==1.0.3'` the three fail in all four envs. `make
  test` passes. The F4 flag rework: code 64/1/8 → 65/0/8, engine 70/1/2 → 71/0/2, jsdom 72/1/0 → 73/0/0, ui 72/1/0 →
  73/0/0; only `F4: battle ids aren't reused…` flips to PASS. ui's launches timed out under a load average of ~40
  (other suites); their files rerun with `-j 2` all pass.

## Open

### KB5. Roster tooltip error "string expected for the specified format" — unclear (likely a third-party translation)
- Source: Nexus post https://www.nexusmods.com/battlebrothers/mods/764?tab=posts&jump_to_comment=155999725
  (flyflyflyflyflyfly, 2025-06-25).
- Symptoms: after a bro was struck down by a friendly arrow, his roster/payroll tooltip stops working:
  ```
  Script Error: string expected for the specified format
    extendTooltip -> scripts/mods/fun_facts/fun_facts.nut : 328
    (fromBros = 1, text = 死亡2次, deaths = 2)
    -> fun_facts/player.nut : 38   (getRosterTooltip)
  ```
  Line 328 of the English 1.0.3 has no `format()`, so this is a modified (Chinese) build; the author suspected an old
  translated version.
- Suspected code: `ff.nut` `extendTooltip` deaths block (`deaths > 1`, `KilledByBros == 1` branch, around lines 320-330).
- Versions (2026-11-15): no English release 0.5.0–1.0.3 has `format()` on that line; the report (2025-06-25) came after
  1.0.3 (2025-06-14), whose line 328 is exactly the `fromBros != deaths` branch the locals show
  (`text += ". " + (fromBros == 1 ? "One" : fromBros) + " of them from a hand of a bro."`). So a Chinese build of 1.0.3
  with that line rewritten as `format()`; Squirrel's `%s` given an integer (`fromBros`) throws exactly this error.
- Repro idea: bro with `Stats.Deaths` = 2 records, one with `IsPlayer = true, Self = false` (killed by a bro); build
  `bro.getRosterTooltip()` in English and with Rosetta Russian. Assert no error and the line reads "Died 2 times. One
  of them from a hand of a bro."
- Not reproduced (2026-11-12): `tooltips::death lines`, `rosetta::KB5: …` pass in English and with Rosetta 0.4.0's
  Russian ("Умер 2 раза. Один из них от руки товарища."); the reported `format` error needs a modified build.
- Related, not filed: a struck-down bro (`Unconscious`, survives) counts as a death ("Died once …"), and his struck-down
  by a brother as that brother's player kill ("Unwittingly killed X" while X lives). Bros struck down by their own
  bleeding get a `Self` record in `Kills`. Looks deliberate (this report's "Died 2 times" is such a bro), the wording
  isn't.

### KB7. Saves/loads get slower in long campaigns until load hangs (Legends) — unclear
- Source: Legends help https://discord.com/channels/547043336465154049/1422862672625406032/1422862672625406032
  (vektort, 2025-10-01, around day 110–117; the Legends compat checker flagged Fun Facts as "can cause weird issues";
  OneDrive write path and an incompatible retinue mod were also in play). Not attributed to Fun Facts by anyone.
- Suspected code: per-bro history grows without bound — `BattlesLog`, `Kills`, `Injuries`, `InjuriesDealt` arrays
  (`ff.nut:29-50`), packed to bro flags on every save (`fun_facts/player.nut:95-99`), plus every fallen bro
  (`statistics_manager.nut:16-23`).
- Repro idea: synthetic stress test: 20 bros + 100 fallen, each with 300 battles and 500 kills recorded through the real
  hooks (`onCombatStart/onCombatEnd/onKill`); time `onSerialize`/`onDeserialize` and measure packed flag size. Assert a
  bound (e.g. under N KB per bro) or at least a linear, not quadratic, growth.
- No bug found in the mod's data (2026-11-12): `known_bugs::KB7: packed size grows linearly with history` passes:
  100/200/400 battles with 2 kills each pack to 4596/9096/18096 bytes, linear, ~45 bytes a battle; nothing quadratic.
- Not reproduced on real Legends 19.4.23: `legends_bugs::KB7/KB10: long histories through a Legends save and load`
  passes: 300 battles/600 kills on each bro and 100 fallen with 50 battles each round-trip; 13296 packed bytes a bro.
  Save time not measurable headless (`Time.getRealTimeF` doesn't advance during a call).

## Fixed

### KB1. Crash creating an event bro with Reforged nested tooltips: `getID` does not exist — fixed
- Sources: logs `service/data/logs/Reforged/1498684242287268021/log.html`, `.../1499517118150869013/log.html`,
  `.../1501835667401998416/log.html` (Reforged help, "Black Pyramid" thread, Fun Facts 1.0.3); job
  `service/jobs/broke-reforged-nested-tooltips/request/log.digest.txt` (hackflow's own TMP builds, Reforged 0.8.x).
- Mods: Reforged (MSU nested tooltips) ± Hardened.
- Error:
  ```
  Script Error: the index 'getID' does not exist
    at getName -> mod_reforged/msu_systems/nested_tooltips.nut : 28
    at setPlayer -> scripts/mods/fun_facts/fun_facts.nut : 102
    at -> fun_facts/player.nut : 11                      (player.create hook)
    at start -> scripts/events/events/master_no_use_apprentice_event.nut : 64
  ```
  (job log: `cultist_origin_flock_event.nut : 55`). Reforged wraps `actor.getName()` during event screens to emit
  `[name|EventActor+<getID()>]`; inside `player.create()` the entity has no `getID` yet. The bro is left half-built.
- Suspected code: 1.0.3 `ff.nut:102` `this.m.Name = _player.getName();` in `setPlayer`, called from
  `fun_facts/player.nut:10`. The working tree drops that line (name is set later via `setName`/`onDeserialize`).
- Repro idea: Reforged loaded; fire an event that does `::new("scripts/entity/tactical/player")` inside a screen's
  `start` (e.g. `master_no_use_apprentice_event`, or a test event that sets `::Reforged.NestedTooltips` "applying
  nesting for events" and creates a player). Assert no script error, bro has `m.FunFacts != null`, and after
  `setName`/`setTitle` `m.FunFacts.m.Name == bro.getName()`.
- Tests (2026-11-12): fixed in the working tree (uncommitted): `reforged::KB1: …` (2 tests, Reforged 0.8.18) pass; with
  `mod_fun_facts_1.0.3.zip` the event test fails with the users' stack (`getID` at `nested_tooltips.nut:28` ←
  `setPlayer` `fun_facts.nut:102` ← `master_no_use_apprentice_event.nut:64`).
- On Reforged 0.9.3 + Hardened 1.26.3: `hardened_bugs::KB1: ...` (2 tests) pass on HEAD. The released 1.0.3 zip fails
  both with the users' stack, now via `mod_hardened/api/hooks/events/event.nut:67`; after that event error Reforged's
  event nesting stays on, and the next save load fails too (`LoadingScreen.onScreenShown: the index 'getID' does not
  exist`, from `setPlayer` in `loadCampaign`).
- Side effect, not filed: with the change `FunFacts.m.Name` is `"<not-set>"` until `setName`, `setTitle` or a load
  (starting bros and event recruits keep it until the first load). Only the pre-v3 migration reads it, after a load, so
  nothing shows; Debug output would.

### KB2. Scenario mode: killed enemies stay alive, unarmed and untargetable — fixed
- Source: Nexus post https://www.nexusmods.com/battlebrothers/mods/764?tab=posts&jump_to_comment=147333916
  (OrbitalOverdose, 2024-12-10, Fun Facts 0.5.0/1.0.0 era; "possibly with Autopilot New"). Author asked for a log; none
  given.
- Symptoms: only in main-menu Scenario fights. A killed enemy leaves a corpse but keeps standing and keeps its place in
  the turn order; on its turn it attacks as if unarmed; it cannot be targeted. Campaign fights are fine.
- Background: in Scenario mode (main-menu tactical scenarios) `::World` is not set up, but scenario bros are `player`
  entities, so they get a FunFacts object too. Several hooks write `World.getTime().Days` and call
  `::FunFacts.getBattleId()` (→ `::World.getPlayerRoster()`, `::World.Statistics`).
- Suspected code: `fun_facts/actor.nut:9-16` — the `actor.onDeath` hook calls `killer.m.FunFacts.onKill()` *before*
  the original. Subclasses (e.g. `human.onDeath`) spawn the corpse and drop items first, then call the base
  `actor.onDeath`, so the corpse already exists. `onKill` (`ff.nut:205-228`) calls `::FunFacts.getBattleId()`
  (`preload:17-33`, uses `::World.getPlayerRoster()` and `::World.Statistics.getFallen()`) and
  `this.World.getTime().Days`. If those throw in Scenario mode, `actor.kill()` aborts before the entity is removed from
  the map.
- Repro idea: start a tactical scenario (`Tactical.State` with `isScenarioMode() == true`, e.g.
  `scenario_combat_basics`) with Fun Facts loaded; have a player bro kill an enemy (`enemy.kill(bro, skill)`). Assert
  no script error, enemy `!isAlive()`, `!isPlacedOnMap()`, and it is gone from the turn sequence. Control: the same
  kill in a campaign battle.
- Reproduced, cause confirmed (2026-11-12): `scenario_mode::KB2: a kill in a main-menu scenario` failed with `the index
  'Statistics' does not exist` from `getBattleId` (`preload:21`) aborting `actor.kill`; the killed enemy stayed alive,
  on the map, in the turn order.
- Fix (2026-11-13, author: "fix"): `getBattleId` (`preload:18-19`) returns 0 when `::World.Statistics` is missing or
  null (a main-menu scenario, also after a campaign was left: `world_state.onFinish` nulls it). `World.getTime()` works
  there in the engine, so the records go to the scenario bros' throwaway Fun Facts and `actor.kill` completes. KB2 passes
  in engine, jsdom, ui (code skips: no scenario map).

### KB3. Player bro injured by an attacker-less effect crashes in `onInjury` — fixed
- Source: derived from the fixed report KB11 (corpse explosion, `_attacker = Null`). 1.0.2 (`dace7dd`) guarded only
  the attacker side.
- Suspected code: `fun_facts/actor.nut:31` still calls `this.m.FunFacts.onInjury(_attacker, injury)` with a null
  `_attacker`, and `ff.nut:259-260` read `_attacker.ClassName` / `_attacker.getName()`. Expected error:
  `the index 'ClassName' does not exist` at `fun_facts.nut : 259`.
- Mods: Reforged (corpse explosion via scheduled callback passes null attacker) or vanilla 1.5.1 effects that call
  `onDamageReceived(null, ...)`.
- Repro idea: tactical battle; call `bro.onDamageReceived(null, null, hitInfo)` with a hitInfo that injures (high
  damage to head/body, `InjuryThresholdMult` raised), or detonate a Reforged corpse explosion next to a player bro.
  Assert no script error and `bro.m.FunFacts.m.Stats.Injuries` grew by one, with null attacker fields.
- Reproduced (2026-11-12): `known_bugs::KB3: a bro injured by an attacker-less hit` failed with `the index 'ClassName'
  does not exist` (`fun_facts.nut:259`).
- Fix (2026-11-13, author: "fix"): `onInjury` takes a null attacker as `onDeath` does (`AttackerClass`/`AttackerName`
  null). KB3 passes in every env.

### KB4. "Failed to load fallen FunFacts: Packed string ... does not start with a magic string" — fixed
- Source: Nexus post https://www.nexusmods.com/battlebrothers/mods/764?tab=posts&jump_to_comment=158058592
  (solinger, 2025-08-13). Errors for `FallenFunFacts.0` … `FallenFunFacts.21` on load. Reporter had commented out the
  TCO part; author asked whether the mod was added to an existing save (no answer).
- Suspected code: `fun_facts/statistics_manager.nut:16-23` writes `this.m.Flags.set("FallenFunFacts." + i, null)` for
  fallen without FunFacts; on load (`:32-43`) `::std.Flags.unpack` throws the "magic string" error when the stored value
  is a string shorter than or not starting with the packer magic (`stdlib/stdlib/flags.nut:24-38`). Hypothesis: the
  engine stores the `null` as an empty string, so every fallen bro who died before Fun Facts was installed (22 here)
  logs an error on each load. Harmless (caught), but noisy.
- Repro idea: campaign; add 2–3 entries to `World.Statistics.m.Fallen` without a `FunFacts` key (or kill bros with the
  hook removed); save; load. Assert no `Failed to load fallen FunFacts` log line and that the fallen tooltip
  (`FunFacts_getTooltipForFallen`) still works. Also try a value written by Fun Facts 0.5.0 (pre-1.0.0 format).
- Reproduced, hypothesis confirmed (2026-11-12): `known_bugs::KB4: fallen without fun facts load without errors` failed
  with the user's message on every load.
- Link to KB10: on 1.0.0+ the broken fallen data that corrupted saves in KB10 produces this caught error instead.
- Fix (2026-11-13; author: "is it being overwritten later and stuff works? should fix" — it worked, only the error was
  false): the engine saves the `null` that `onSerialize` sets for a fallen without facts as the string
  `"(null : 0x00000000)"` (seen in the test); `unpack` threw on it, the catch logged it, the fallen stayed without
  facts, and the next save wrote the same again. So nothing was lost or overwritten wrongly: fallen with facts have
  packed strings at their own index, rewritten on every save. The load (`fun_facts/statistics_manager.nut`) now skips
  a value that starts with neither `Packer.magic` nor `Flags.ChunkMagic`; real errors (a broken packed string) are
  still logged. Saving is unchanged, so old saves load the same way; `KB4` is that round trip and passes in every env.

### KB6. Missing stdlib gives a cryptic error instead of a dependency message — fixed
- Sources: logs `service/data/logs/Reforged/1524605783260532757/log.html`, `.../Reforged/1568349721926311988/log.html`,
  `.../Legends/1462649371081441332/log.html`; job https://bb.hackflow.ru/log/hardened-fun-facts
  (`service/jobs/hardened-fun-facts`, hackflow on Reforged Discord: "Broken Fun Facts is masking it",
  https://discord.com/channels/1006908336991645757/1568349721926311988/1569959747019477074); also
  https://discord.com/channels/1006908336991645757/1489560524818743298/1489562956642648227.
- More from the Discord search: Reforged dev report
  https://discord.com/channels/1006908336991645757/1568349721926311988/1568411733716901930 (Darxo, 2026-11-06): "Funfacts
  uses features from stdlib before it registers via MSU in order to register its mod requirements … error happens in
  line 16 and you only queue your mod (and define requirements) in line 42". Hackflow (…/1568414752315809885): "can wrap
  uses, but not really a bug". Logs `discord_logs/reforged_1568349721926311988_log.html` (FF 1.0.3) and
  `discord_logs/reforged_1489560524818743298_log.html` (FF 0.5.0,
  https://discord.com/channels/1006908336991645757/1489560524818743298/1489560524818743298, 2026-04-03); the second
  report's freeze turned out to be unrelated (it persisted with stdlib installed, see
  `discord_logs/reforged_1489564376838180924_log.html`, no FF error). Log sweep: two more Reforged logs with the
  preload line 16 error — `discord_logs/reforged_1529687086964277269_log.html`
  (https://discord.com/channels/1006908336991645757/1529687086964277269/1529687086964277269, 2026-07-22) and
  `discord_logs/reforged_1525567185580196161_log.html`
  (https://discord.com/channels/1006908336991645757/1523224802016366714/1525567185580196161, 2026-07-11).
- Error:
  ```
  Script Error: the index 'std' does not exist
    at main -> scripts/!mods_preload/mod_fun_facts.nut : 16
  Script Error: the index 'std' does not exist
    at main -> scripts/mods/fun_facts/fun_facts.nut : 1
  Failed to execute script file "scripts/mods/fun_facts/fun_facts.nut"
  ```
- Suspected code: `scripts/mods/fun_facts/fun_facts.nut:1-2` and `preload:16` use `::std` at file load time, before
  `::mods_queue`'s `stdlib(>=2.4)` check can report the missing mod.
- Repro idea: load the mod set without stdlib. Assert the only Fun Facts complaint is a mod_hooks / Modern Hooks
  "missing stdlib" message, with no script errors from `fun_facts/`.
- Reproduced (2026-11-12): `tale_no_stdlib.nut` failed at boot, `::std` at `mod_fun_facts.nut:16`.
- Fix (2026-11-13; author: "Will the fix lead to huge code changes?" — no): one line moved and two one-line guards
  (with a comment each). `mod.Debug` (the only `::std` use at preload level) moved into the queue function; that
  function returns at once without `::std` (Modern Hooks runs it even with a requirement missing, then its popup
  quits); `scripts/mods/fun_facts/fun_facts.nut` returns at the top without `::std` (the game runs every `scripts/` file
  at boot, the users' line 1 error). Now the only complaint is the "requires stdlib" popup; `tale_no_stdlib.nut` passes
  in every env.

### KB8. Conflict with Career Stats — confirmed (JS), fixed: Fun Facts' tooltip shows Career Stats' lines too
- Sources: Reforged https://discord.com/channels/1006908336991645757/1036777416309358643/1500358933762674779
  (Lord Midas, 2026-05-03: "perhaps Career Stats and Fun Facts are both incompatible"; removing did not clearly help),
  Fun Facts thread question
  https://discord.com/channels/1006908336991645757/1333021288096075786/1383259133905604698 (author: "no idea …
  might be an issue with graveyard tooltips"); one more user claim, unconfirmed:
  https://discord.com/channels/1006908336991645757/1036777416309358643/1500404083776032768 (devoratrix_lux, 2026-05-03,
  Reforged): Career Stats panel doesn't show with Fun Facts 1.0.3 installed ("they don't work together"). Its log
  `discord_logs/reforged_1500358165550731335_log.html` has no Fun Facts or Career Stats errors (only the arquebus mod's
  `AddGenericSkill` and missing LushkensLoneWolf UI files). Both mods add rows to the bro tooltip.
- Repro idea: load both; open roster and obituary tooltips for a living and a fallen bro; assert no errors and both
  mods' lines are present.
- First run (2026-11-12) not tested: Career Stats wasn't installed. Squirrel side, Career Stats 1.0.2 (2026-11-12): no conflict. `career_stats::KB8: ...` (2 tests) pass: both mods count
  the battle, both tooltip lines, the fallen carries both, obituary row data has both `FunFacts_Idx` and
  `CareerStats_Idx`, all after save/load. The roster tooltip has duplicate entry ids (6 and 7 twice), harmless (ids only
  name DOM nodes).
- JS side, obituary tooltip clash: both mods' `world_obituary_screen.js` wrap `addListEntry` and call `bindTooltip` on
  the same row; vanilla `TooltipModule.bindToElement` first does `unbindFromElement` (`off` of all its handlers), so
  only the mod whose wrapper runs last shows its obituary tooltip. Matches the author's guess "graveyard tooltips".
  Fix options considered: bind a tooltip only if none from the other mod, or combine (e.g. add Fun Facts lines to the
  MSU generic tooltip when `CareerStats_Idx` is present).
- Confirmed in the page (2026-11-12), headless Chromium (`bbtales.py --env ui`, `~/projects/bbm/bbtales/UI_VARIANTS.md`)
  with Career Stats 1.0.2 (Reforged 0.9.3, Modern Hooks 0.7.0, MSU 1.9.0): the obituary row's tooltip shows only Fun
  Facts' lines, `"<name> \| Died once"`; Career Stats' ("DMG Dealt …"), which Squirrel returns for the same fallen,
  never shows. Test `ui_career_stats::KB8: the obituary row's tooltip carries both mods' lines` (failed while open).
  In jsdom (`bbtales.py --env jsdom`, "Variant 1" in `UI_VARIANTS.md`; `./bbtales.py
  ../mods/fun_facts/tales/tale_ui_js_*.nut`): a fallen bro's hovered obituary row shows Fun Facts' lines and none of
  Career Stats'; with Career Stats' binding put back on the row by hand, all of Career Stats' lines and none of Fun
  Facts': the later `bindTooltip` wins. Test `ui_js_kb8::KB8: a fallen bro's obituary row shows both mods' tooltips`
  (failed while open). Passing page checks alongside: `ui_page::obituary row tooltip: the fallen's facts, drawn`
  (`"Remembered \| Died once \| Chopped 3 heads"`, the bbui example's check) and `ui_js_obituary::obituary rows: Fun
  Facts' tooltip on hover` (`["Remembered", "Died once"]`, `["Old Timer", "Noone remembers anything fun about this
  dude."]`).
- Fix (2026-11-13; author: "They were never compatible, we can't show both or can we?" — "ok, do that, do proper queue
  >mod_career_stats"): Fun Facts' fallen tooltip appends Career Stats' lines (`CareerStats_getTooltipForFallen(_idx)`
  without its title, the same index) when that function exists, and `>mod_career_stats` in the `mods_queue` makes Fun
  Facts' JS load last, so its tooltip is the one bound. `ui_career_stats::KB8` passes in jsdom and Chromium, fails on
  1.0.3 (`-r 'mod_fun_facts==1.0.3'`: Career Stats' lines missing); `career_stats::KB8 …` now expects Fun Facts' fallen
  tooltip to be its own lines plus Career Stats' (the tooltip's texts compared whole: `FFT.fallenHints` drops ids ≤ 2,
  and Career Stats' first line has id 2). Without Career Stats nothing changes (`ui_page::obituary rows` and the rest
  pass as before).

### KB9. Player-kill hint punctuation (unreleased HEAD) — fixed: parts joined with commas
- Source: a screenshot of a player's tooltip and `mods/TO_RELEASE.md` ("test killed/chopped … some punctuation issues"). Russian
  tooltip shows `… Каблук. снёс башку … . выпотрошил …` — sentences joined with ". " but not capitalized.
- Suspected code: `::FunFacts.PlayerKillsHint` in `fun_facts/kill_verbs.nut` (unreleased).
- Repro idea: bro with 3 `PlayerKills` records with different Fatality; build the tooltip in English and Russian;
  compare the hint text with the expected string.
- Reproduced (2026-11-12) in English and Russian: `tooltips::KB9: …`, `rosetta::KB9: …`.
- Fix (2026-11-13, author: "use comma ,"): `PlayerKillsHint` joins parts with ", " ("Unwittingly chopped Hans, stabbed
  Bob and Jon"). The Russian rule splits on ", " and glues a chunk starting with a color tag (a name) back to the
  previous part, since names in a list are comma-joined too ("Нечаянно снёс башку Hans, Ulf и Jon, заколол Bob", a new
  case in `rosetta::KB9`). The KB9 tests expect commas now, renamed "parts joined with commas", and pass in every env;
  `mocktests` too.

### F1. A bro struck down who survives gets the battle counted twice — medium (HEAD regression), fixed
- Test: `bugs::F1: a bro struck down who survives counts the battle once` —
  `./bbtales.py -k F1 ../mods/fun_facts/tales/tale_bugs.nut`
- Observed: a bro struck down by a thug (survives with a permanent injury, company wins):
  ```
  ASSERT Fun Facts battles: expected 1, got 2
  ASSERT battle log ids: expected [1], got [1, 1]
  ```
  Vanilla's `LifetimeStats.Battles` is 1. His "Killed N in a single battle", "Fled" counts and
  the "Slacked for … of total" total all take the extra record.
- Expected: one `BattlesLog` record per battle.
- Cause: commit 15ea53d ("fix last combat not recorded") calls `onCombatEnd` in the
  `player.onDeath` hook for every non-guest death (`fun_facts/player.nut:47-49`), including
  `FatalityType.Unconscious` (struck down, `actor.kill` → `isReallyKilled` false). On a victory
  vanilla's `gatherBrothers` revives the survivor and calls `onBeforeCombatResult()` on him
  (`states/tactical_state.nut:660-663`), hooked at `fun_facts/player.nut:30`: a second record.
- 1.0.3: passes (its `onCombatEnd` in `onDeath` excluded Unconscious).
- Fix (2026-11-12; author: "unconscious not always survive the battle, i.e. if you run he turns dead, then the event
  should not be lost for obituary"): `onDeath` still records the battle of every struck-down bro (so one left to die
  keeps it); `onBeforeCombatResult` (`fun_facts/player.nut:30`) skips the bro if he is in the survivor roster, i.e. a
  struck-down survivor vanilla revives on a victory. New test `bugs::F1: a bro struck down and left to die keeps the
  battle and the death` (struck down, then `Tactical.State.flee()`: "Left to die", the fallen has the battle, the
  Unconscious death, "Died once", all after a save/load). It passes on old code too and fails on 1.0.3 (`[0, []]`): this
  is what 15ea53d fixed. Both F1 tests pass on vanilla, Reforged 0.9.3 (`-r mod_reforged==0.9.3`) and Legends 19.4.23
  (`-r mod_legends==19.4.23`). Vanilla's own obituary `Battles` misses that battle for the left to die
  (`gatherBrothers` uses `LifetimeStats.Battles` without the +1 of `getFallen`); Fun Facts now counts it.

### F2. Kill verbs: "gutted" and "smashed" swapped — medium (HEAD, unreleased), fixed
- Test: `bugs::F2: kill verbs: a gutted bro is gutted, a smashed one smashed` —
  `./bbtales.py -k F2 ../mods/fun_facts/tales/tale_bugs.nut`
- Observed: a bro who disembowels a brother and one who smashes another's head:
  ```
  ASSERT tooltip of the one who gutted: expected ["Unwittingly gutted …Bertel…"], got ["Unwittingly smashed …Bertel…"]
  ASSERT tooltip of the one who smashed: expected ["Unwittingly smashed …Lothar…"], got ["Unwittingly gutted …Lothar…"]
  ```
- Expected: `Const.FatalityType` is Decapitated 1, Disemboweled 2, Smashed 3
  (`config/character.nut:465`); `extendTooltip` maps them right (`ff.nut:336-338`).
- Cause: `fun_facts/kill_verbs.nut:5-6` map 2 to "smashed %s" and 3 to "gutted %s". The Russian
  hint on that screenshot showed the same swap ("выпотрошил" for a smash).
- Fix (2026-11-12, author: "+1"): `fun_facts/kill_verbs.nut:5-6` swapped; the Russian verb pairs in `rosetta_ru.nut`
  follow (`rosetta::F2: kill verbs in Russian`: "выпотрошил" / "размозжил башку").

### F3. A shield destroyed in battle is charged as armor parts — low, fixed
- Test: `bugs::F3: a shield destroyed in battle isn't charged as armor parts` —
  `./bbtales.py -k F3 ../mods/fun_facts/tales/tale_bugs.nut`
- Observed: a wooden shield broken by `applyShieldDamage` (unequipped by vanilla, nothing left
  to repair, `getRepairRequired().ArmorParts == 0`):
  `ASSERT parts charged to the bro: expected 0, got 1.608` (24 condition × 0.067). The AI
  battle in `tale_core.nut` shows the same: 7.973 parts charged vs 6.365 for the gear still worn.
- Expected: parts for the condition the game will repair.
- Cause: `onCombatEnd` skips lost items only when their weak reference is null
  (`ff.nut:188`), and a destroyed shield isn't freed yet: it sits in a reference cycle until
  the next garbage collection. The engine collects when the battle ends; the original every
  60 s (`modern-bb-engine/docs/differences.md:77`), so there too the result depends on timing.
  Checking that the item is still in the bro's container would be deterministic.
- 1.0.3: fails the same.
- Analysis (2026-11-12; author: "1,608 запчасти — not sure about this number, but that doesn't sound like a bug. The
  shield needs to be replaced or otherwise fixed. Not sure"): 1.608 = the wooden shield's `ConditionMax` 24 ×
  `ArmorPartsPerArmor` 0.067. On destruction vanilla (`items/shields/shield.nut:256-265`) unequips the shield; with the
  Blacksmith retinue (`IsBlacksmithed`) it drops it on the tile at condition 0, it comes back as loot and repairing it
  costs exactly those 1.608 parts. Without it the shield is gone, the real cost is a new one: Value 100 crowns before
  the seller's markup, while 1.608 parts at the TCO's default 12 crowns a part (`Buys.getAvgPrice("Parts", 12)`; an
  armor parts item is 200 crowns for 20) is ~19 crowns. Destroyed armor stays equipped at 0 and is charged its full
  condition the same way, so charging the shield is consistent with that. What is wrong is only that the charge is up
  to garbage-collection timing (the weak ref `isNull()` check): 0 or 1.608 for the same battle. Options: always charge
  (consistent, as for armor), never charge lost items (check the item is still in the bro's container), or charge the
  item's value for lost ones.
- Fix (2026-11-13, author: "yes" to never charging vanished shields): `onCombatEnd` (`ff.nut`) skips an item that has
  no container and lies on no tile: a shield destroyed without the Blacksmith is gone whatever the GC does. With the
  Blacksmith vanilla drops it on the bro's tile at condition 0 (`gatherBrothers` runs before `gatherLoot`, so it is
  still there) and it is charged its full condition, as before. New test `bugs::F3: a destroyed shield the Blacksmith
  keeps is charged its repair` (passes on 1.0.3 too: it guards the kept case). `tale_core`'s parts probe now matches the
  repair the game will do.

### F4. Battle ids carry over into a loaded save — low, fixed
- Test: `bugs::F4: battle ids restart from the loaded save` —
  `./bbtales.py -k F4 ../mods/fun_facts/tales/tale_bugs.nut`
- Observed: save, fight (id 1), load the save, fight again:
  ```
  ASSERT the loaded campaign's first battle: expected [1], got [2]
  ASSERT its kill: expected [1], got [2]
  ```
  By the code, a new campaign started after another in one session continues the old ids too
  (not tested).
- Expected: ids continue from the loaded campaign's records (`getBattleId` computes exactly
  that, max + 1, when the cache is empty).
- Cause: `::FunFacts.BattleId` (`preload:10`, `:17-36`) is a root-table cache that nothing
  resets on load or new campaign. `::FunFacts.LastFallen` and `::FunFacts.Buys.Stats` (when the
  save has no `FunFactsBuys` flag) live the same way. Ids only order records now, so the effect
  is gaps and, after loading a later save, repeated ids.
- 1.0.3: fails the same.
- Investigated (2026-11-12; author: "Hard to believe, that should have breaking things. Need to check on old save, i.e.
  does it have numbers borked"): no number is wrong, only ids. New test `bugs::F4: counts stay right through saves
  loaded out of order`: save A, battle, save B, load A, two battles, save C, load C; reset the cache (a game restart),
  load B, battle; load C (later than the session's ids), battle, save D, load D. After each step every bro's Fun Facts
  `Battles`, `BattlesLog` length and `Kills` count equal vanilla's `LifetimeStats.Battles`/`Kills`: passes. The ids do
  go wrong: `[2, 3]` for the first two battles after loading A (a gap), `[2, 3, 3]` after the restart then loading C (a
  repeat). Nothing reads the ids but `getBattleId()` itself (the max of each bro's last id), so no tooltip number
  changes.
- Fix (2026-11-13; author: "still fix those, don't need to migrate old shit"): the counter lives in the campaign's
  `World.Flags` (`FunFacts.BattleId`, `preload:11`, `:17-41`), saved with it and fresh in a new campaign, so ids grow
  through saves and loads whoever holds the last one; a save without the flag (older version, the mod added
  mid-campaign) starts once from max + 1 of its records. The root-table cache and the `statistics_manager.clear`
  wrapper that reset it are gone: deriving from records reused an id once the bro who fought the last battle left
  (author: "Battle id should continue incrementing throughout the same campaign"). Old saves keep their ids. Counts were
  right before because they come from the records' lists (`Battles`, `BattlesLog`, `Kills`). New tests `bugs::F4:
  battle ids aren't reused after the bro with the highest one leaves` (fought alone, dismissed, save/load: `[1, 3]`, was
  `[1, 2]`) and `bugs::F4: an old save without the counter continues from its records` (passes on the old code too: it
  guards the migration); `counts stay right through saves loaded out of order` now asserts the ids: `[1, 2]`, `[1, 2]`,
  `[1, 2, 3]`.

### F5. Food is charged to bros when nothing is eaten — low, fixed
- Tests: `economy::F5: no food counted while the company doesn't eat its provisions`,
  `economy::F5b: no food counted when there is none to eat` —
  `./bbtales.py -k F5 ../mods/fun_facts/tales/tale_economy.nut`
- Observed: one day with `setUseProvisions(false)` (vanilla does it in the caravan escort and two
  other contracts) or with an empty stash: the stash loses nothing, the bros are charged
  `Spent.Food` 6.6 in total.
- Expected: Spent.Food matches the food eaten, as it does in normal travel (`economy::food`
  passes: 2 days, sums equal to 0.01).
- Cause: the `consumeFood` hook (`fun_facts/assets_manager.nut:5-15`) computes the demand
  before the original runs and charges it unconditionally; vanilla `consumeFood` returns early
  when `!IsUsingProvisions` and eats only what the stash holds
  (`states/world/asset_manager.nut:771-807`). The TCO line takes these units at the food price.
- 1.0.3: fails the same.
- Fix (2026-11-12; author: "+1, unless they catch up later" — they don't): no catch-up in vanilla: with provisions off
  `consumeFood` sets `LastFoodConsumed` to now and returns (`states/world/asset_manager.nut:771-775`), the time is
  dropped; with no food the demand is simply not met, nothing remembers a deficit. The hook
  (`fun_facts/assets_manager.nut`) now measures what the stash's fresh food lost through the call and splits that by
  `getDailyFood()`; spoiled food the call throws away isn't counted. `economy::food` still matches the stash to 0.01.

### F6. Counts of one in the plural — low (cosmetic, English), fixed
- Test: `tooltips::F6: counts of one read in the singular` —
  `./bbtales.py -k F6 ../mods/fun_facts/tales/tale_tooltips.nut`
- Observed: "Suffered 1 injuries", "Inflicted 1 injuries", "Fled 1 times in 1 battles",
  "Slacked for 1 battles of total 1", "Was stunned 1 times".
- Expected: singular forms (the Russian translation has plural rules for all of these).
- Cause: fixed plurals at `ff.nut:390`, `:394`, `:422`, `:428`, `:441`; "Died once",
  "Used nine lives once" already special-case one.
- 1.0.3: fails the same.
- Fix (2026-11-12; author: "+1, but don't break russian version" — Russian unchanged): one → "injury", "time",
  "battle" in `fun_facts.nut` (injuries, fled, slacked, effects). `rosetta_ru.nut` patterns take both forms
  (`injur<_:word>`, `time<_:str>`, `battle<_:str>`, the "Was … time…" split rule); new `rosetta::F6: counts of one and
  many in Russian` gives the same Russian on old and new code ("Получил 1 травму", "Бежал 1 раз в 1 битвах",
  "Профилонил 1 битву из 1", "Был спутан 2 раза, оглушён 1 раз"). On Rosetta 0.4.0, the zip the suite pins. Left as is:
  "в 1 битвах" (the Russian TODO there), and stdlib's `Text.plural` (the "Died N times" and "Killed N enemies" lines)
  picks the singular for 21, 31… ("Died 21 time"), a Russian rule in an English helper.

### F7. Deaths that vanilla deals with no killer log an error — low, fixed
- Test: `bugs::F7: deaths vanilla deals with no killer log no errors` —
  `./bbtales.py -k F7 ../mods/fun_facts/tales/tale_bugs.nut`
- Observed: `bro.kill(null, null, FatalityType.Suicide)`, as `tactical_state.onBattleEnded`
  does to charmed or sleeping bros on a defeat (`states/tactical_state.nut:2003`):
  `ASSERT errors logged: expected [], got ["ff: no killer in FunFacts.onDeath"]` plus a stack
  trace. By the code, the same for bros devoured at the end of a battle (`:1944`,
  `onDeath(null, …)`) and deaths from damage with no attacker.
- Expected: a normal, quiet death record (it is recorded right, with `Name = null`).
- Cause: `ff.nut:232-235` logs an error and prints the stack for every null killer. In a
  user's `log.html` this reads as a mod error.
- 1.0.3: fails the same.
- Fix (2026-11-12, author: "+1"): the error and stack trace for a null killer removed from `FunFacts.onDeath`.

### F8. A fallen bro's pre-v3 self-inflicted death turns into friendly fire on load — low, fixed
- Test: `bugs::F8: a fallen bro's pre-v3 suicide isn't taken for friendly fire` —
  `./bbtales.py -k F8 ../mods/fun_facts/tales/tale_bugs.nut`
- Observed: the same v2 stats (a death record with `IsPlayer = true`, the bro's own name, no
  `Self`) on a living bro and on a fallen one, saved and loaded: the living one migrates to
  `Self = true`, the fallen one to `Self = false`:
  ```
  ASSERT fallen bro: expected [true, 0], got [false, 1]
  ASSERT obituary tooltip: expected ["Died once"], got ["Died once from a hand of a bro"]
  ```
  By the same code, kill records too (a pre-v3 self-kill becomes "Unwittingly killed
  <himself>"; not tested).
- Expected: the migration (`ff.nut:520-528`) compares record names with the bro's name.
- Cause: `fun_facts/statistics_manager.nut:41-42` calls `unpack` before `setName`, so
  `m.Name` is still `"<not-set>"` during the migration; `player.onDeserialize` sets it first.
  Affects saves with stats written before v3 (1.0.0).
- 1.0.3: fails the same.
- Related, not filed: a bro never loaded packs `Stats.Version = 1` (the default), so every first load runs the v1→v3
  migrations over current records. They are no-ops on them.
- Fix (2026-11-12, author: "+1"): `fun_facts/statistics_manager.nut:41-42` set the name before `unpack`. The unit tests
  `codetests/bugs.nut` F8 (a bare `unpack` with no name) can't pass with any fix: nothing tells a nameless FunFacts
  whose record is his own; the bug is the caller's order. It was dropped when the code tests merged into the scenarios;
  `bugs::F8` (a save/load, both envs) covers the fix. `mocktests/test.nut` F8 now goes through the `statistics_manager`
  hook (fails on old code, passes now).

### KB10. Save corrupted after a fight on a long campaign (Legends) — fixed in 1.0.0
- Source: Legends help https://discord.com/channels/547043336465154049/1300948096183701525/1300960647118590024
  (awa200710039, 2024-10-29, day 127; "removing Fun Facts rescues my save"). Fun Facts 0.5.0.
- Another log, Legends, Fun Facts 0.5.0 (russian-translated build):
  https://discord.com/channels/547043336465154049/1288018399515115531/1288018399515115531 (txkpbica, 2024-09-24, "latest
  save corrupted, older ones load"). Hackflow's reply (…/1288045993698394216) blamed the modified FF build and suggested
  removing it or using the Nexus version. Log: `discord_logs/legends_1288018399515115531_log.html`:
  ```
  Script Error: Broken pack string
    at unpack -> stdlib/packer.nut : 76
    at unpack -> scripts/mods/fun_facts/fun_facts.nut : 346
    at -> fun_facts/statistics_manager.nut : 32     (onDeserialize, fallen i = 0)
    at onDeserialize -> scripts/states/world_state.nut : 4077
  [critical] Corrupt data before FoW. This means that your save is corrupt ...
  ```
  A fallen bro's packed FunFacts that didn't survive the flag round-trip, the same class.
- Fix: 1.0.0 "fixed possible SAVE CORRUPTION on very long running campaigns" — `07e1350` "support however big bro
  fun facts blobs" (chunked packing in stdlib Flags) and `eab7a0c` (same for fallen: chunked `::std.Flags.pack`, plus a
  `try/catch` that logs "Failed to load fallen FunFacts" instead of aborting the load, now at
  `fun_facts/fun_facts/statistics_manager.nut:32-43`). On 1.0.0+ the same broken data produces KB4's caught error
  rather than a corrupt save.
- Repro idea: bro whose packed `FunFacts` exceeds one flag-string limit (thousands of kill records); save; load.
  Assert load works and the record counts are unchanged.
- Regression passes: `known_bugs::KB10: a huge fun facts blob survives save/load` (3000 kills, > 64000 chars, chunked,
  round-trip); on real Legends 19.4.23 `legends_bugs::KB7/KB10: ...` passes (see KB7), not reproduced there.

### KB11. Freeze when an attacker-less hit injures someone (corpse explosion, Reforged) — fixed in 1.0.2
- Sources: Reforged thread https://discord.com/channels/1006908336991645757/1333021288096075786/1374354008679907398
  (2025-05-20, battle vs cultists); Lord Midas https://discord.com/channels/1006908336991645757/1283857645492502549/1374016305421619222
  (Flesh Golem death breaks Reforged `onAnySkillExecutedFully`); test build `mod_fun_facts_1.0.1_FIX1.zip`; `dace7dd`.
- Error: `the index 'm' does not exist` at `fun_facts/actor.nut : 32` (`_attacker = Null`), from
  `corpse_explosion_skill.nut : 220` via Reforged `scheduledCallbackWrapper`.
- Repro idea: as KB3 but with a non-player victim: Reforged, explode a corpse next to an enemy. Assert no error.
- Regression passes: `known_bugs::KB11: an enemy injured by an attacker-less hit`; on Reforged 0.9.3 + Hardened
  `hardened_bugs::KB11: ...`.

### KB12. Kills/deaths not tracked in Reforged (null `_killer` in `onDeath`) — fixed in 1.0.0
- Source: Reforged https://discord.com/channels/1006908336991645757/1327651957657305099/1327651957657305099
  (hackflow, 2025-01-11: Reforged's loot change passes `_killer = null` to `actor.onDeath`); `87147ef`, `a17d8fb`.
- Upstream side: Reforged reverted the loot change in 0.6.15 (Darxo
  https://discord.com/channels/1006908336991645757/1327651957657305099/1339237971123114079, Lord Midas "Fixed in
  0.6.15" …/1341701424190591007, 2025-02-19). Lord Midas (…/1332229903285882911) said Reforged also set `_killer = this`
  when the player's faction dealt <50% of the damage, which would record a self-kill. FF filters self-kills
  (`fun_facts.nut` ~line 67 at `21a5f38`).
- Code now: `fun_facts/actor.nut:2-16` remembers the killer from `actor.kill()`.
- Repro idea: Reforged battle; bro kills an enemy; assert `bro.m.FunFacts.m.Stats.Kills.len() == 1` and the enemy's
  record names the bro.
- Regression passes: `reforged::KB12: …` (2 tests); Reforged 0.8.18 no longer passes a null killer, so these can't
  catch a regression of the `ff_killer` fallback itself. On Reforged 0.9.3 + Hardened `hardened_bugs::KB12: ...` passes.

### KB13. "Incompatibility with Legends" — fixed in 1.0.1 (`d5b4664`)
- Sources: Nexus bug https://www.nexusmods.com/battlebrothers/mods/764?tab=bugs&issue_id=918766 (Zayode, 2025-03-03,
  status Fixed); Legends help https://discord.com/channels/547043336465154049/1346090426565922846/1346216010209955844
  (same user; author: "This was fixed in Fun Facts 1.0.1"). 1.0.1 fixes: Deaths/Injuries/InjuriesDealt facts, adding to
  an existing campaign (`a24c041`), Vala bug (`d5b4664`).
- The log, found by the Discord search:
  https://discord.com/channels/547043336465154049/1346090426565922846/1346215317344358482 (zayode, 2025-03-03, Fun
  Facts 1.0.0, Legends), saved at `discord_logs/legends_1346215317344358482_log.html`. The only script error:
  ```
  Script Error: the index 'Start' does not exist
    at onCombatEnd -> scripts/mods/fun_facts/fun_facts.nut : 158
    at -> fun_facts/player.nut : 30                         (onBeforeCombatResult hook)
    at -> mod_legends/hooks/states/tactical_state.nut : 479 (alive bros loop, _isVictory = True)
    at -> mod_legends/hooks/states/tactical_state.nut : 193
    at -> fun_facts/tactical_state.nut : 21
    at onUpdate -> scripts/states/tactical_state.nut : 443
  ```
  In 1.0.0, `onCombatEnd` reads `this.m.TmpCombat.Start`, but `TmpCombat` is null when `onCombatStart` was never
  called for that bro. Legends calls `onBeforeCombatResult` on every alive roster bro (a Vala, or a bro who was added
  mid-battle). `d5b4664` "ff: fix Vala bug" (shipped in 1.0.1) added the fallback
  `local tmpCombat = this.m.TmpCombat || {Start = ...}`, now at
  `fun_facts/scripts/mods/fun_facts/fun_facts.nut:162-170`.
- Repro ideas: Legends campaign started without Fun Facts, then load with it (mid-save install); fight one battle with
  a Vala in the roster; open roster tooltips; assert no errors. And a Legends-like battle end where one roster bro
  skipped `onCombatStart` (set `bro.m.FunFacts.m.TmpCombat = null`, then call `bro.onBeforeCombatResult()` /
  `m.FunFacts.onCombatEnd(bro)`); assert no error, `Battles` is incremented, and the record has the default `Start`.
- Regression passes, simulated: `known_bugs::KB13: adding the mod to an existing campaign` (a save without any Fun
  Facts flags loads, a battle is tracked; no Legends/Vala). On real Legends 19.4.23 `legends_bugs::KB13: ...` (2 tests)
  pass on HEAD; the 1.0.0 zip fails with the users' stack: `the index 'Start' does not exist` at `fun_facts.nut:158` ←
  `fun_facts/player.nut:30` ← `mod_legends/hooks/states/tactical_state.nut:788`.

## Not bugs / skipped
- Feature requests and wording: "struck down", "Inflicted", TCO not fun, ideas (kills by type, tiles travelled, drugs,
  donkeys, hexe charm count, total cost, selectable stats, lifetime bonuses); a russian translated build using stdlib
  (Legends 2024-09); Hackflow's Perks bug masked by Fun Facts' `onAdded` (that was a Perks bug).
- "Fun Facts doesn't go well with Lifetime Stats" (sss1897, Reforged #general 2025-11-21,
  https://discord.com/channels/1006908336991645757/1006908337981509725/1441232572729397381): hearsay, no details.
- Legends "fun facts is not compatible afair" (2024-11-14, …/616566479306883073/1306599949672251423): the log
  (`discord_logs/legends_1306598679972413460_log.html`) shows errors from a specialist-skills mod (`SpecialistStaffTree` …).
  FF frames only pass through (`fun_facts/player.nut : 96` onDeserialize).
- Legends enemy-turn freeze thread 1428830061212991508: the cause was "Craftable Siege Weapons", and the freeze stayed
  after FF was removed.
- Reforged "maybe remove fun facts" (2025-04-07): the cause was Modern Hooks queueing / an MSU update.
- FF icon size in tooltips, solved with CSS by hackflow (BB Modding 2025-01-17): not a user report.
