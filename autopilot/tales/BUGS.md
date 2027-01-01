# Autopilot New — bugs

Reports collected 2026-11-11 from: Nexus Bugs (9 issues) and Posts (62 threads) tabs of
https://www.nexusmods.com/battlebrothers/mods/675, Discord mod threads (Reforged `1171689544916156426`, Legends
`1171689990439321620`, BB Modding `1159048664333963305`), Discord search for "autopilot", user logs in
`service/data/logs/` with `autopilot/` stack frames, `service/jobs/`, CHANGELOG, git history, and the test zips in this
dir (`_FIX*`, `_DEBUG*`, `_EXPERIMENTAL*`). Entries 31–37 come from a systematic Discord deep search on 2026-11-12
(`autopilot`, `autopilot_new`, `hackflow`, author/mentions) over Legends, Reforged and BB Modding: ~600 autopilot hits
after 2023-09, ~20 contexts read, 10 logs downloaded to `service/tools/discord_deep/discord_logs/`. AP versions by tag
date: 2.3.1 2024-09-12, 2.4.0 2024-10-03, 2.5.0 2024-11-23, 2.5.3 2025-01-13, 2.6.2 2025-05-26, 2.7.0 2025-11-20.
Discord guilds: Legends `547043336465154049`, Reforged `1006908336991645757`, BB Modding `965324395851694140`.

Released at collection time: 2.9.0 (tag `autopilot-new-2.9.0`, 2026-07-04); HEAD had unreleased work (three dog
modes, bandages/heal ally, Pandora's Hobby, more Reforged skills, 8 commits after 2.9.0) touching none of the bugs open
then. Code refs are relative to `autopilot/` (`~/projects/bbm/mods/autopilot/`).

Read logs carefully: `autopilot/verbose.nut : 15/21/22` (`wrapper`) and `autopilot/hooks/tactical_state.nut : 92`
show up in almost every AI stack, because they wrap `agent.evaluate/execute` and `updateCurrentEntity`. On its own
that does not make an error Autopilot's. Many reported hangs were Legends, SSU, NgGH or Reforged skill bugs that
autopilot merely exposed by giving player bros enemy AI.

Tests: the headless scenario tests in this dir (`README.md`), run from `~/projects/bbm/bbtales` on 2026-11-12 on the
working tree and on the released 2.9.0 zip (`run_released.sh`, same result for every finding), packed and with
`--isolate`, each failure checked against the vanilla scripts (`~/projects/bbm/base/scripts-base/`) for an engine
divergence. Tests named `KB<n>` are entry n, `A<n>` are bugs the tests found that nobody reported; a failing test
means the bug is open. With real third-party mods: Legends 19.4.23, Reforged 0.9.3 + Hardened 1.26.3 (zips and sources:
`~/projects/bbm/bbtales/mods/VERSIONS.md`) with Modern Hooks 0.7.0 + MSU 1.9.0 + stdlib, in `tale_legends_summons.nut`,
`tale_legends_summons_noap.nut` (the same input without Autopilot), `tale_legends_bugs.nut`, `tale_hardened_bugs.nut`,
helpers `lib/legends_helpers.nut`; summons raised with Legends' own `legend_spawn_skeleton_low_skill` /
`legend_spawn_zombie_low_skill` and a stash item, as a necromancer does (then toughened so the thugs don't kill them
before their turn); 17 tests, 8 failed then, packed and `--isolate` gave the same statuses and asserts, three packed
runs in a row too. SSU 8.5.2 and NgGH 3.0.0-beta.90 don't boot on Legends 19.4.23 (see KB11), so entries needing them
are untested; so are KB13, KB15, KB17, KB18, KB22–KB24, KB30 (mods or UI not available).
In the real UI page (`--env ui`, headless Chromium; files marked `// needs: ui`,
`~/projects/bbm/bbtales/UI_VARIANTS.md`): `tale_ui_page.nut`, its vanilla control `tale_ui_page_vanilla.nut` (no
Autopilot), shared body `lib/ui_page_body.nut`; in jsdom under Node (`--env jsdom`, "Variant 1" there):
`tale_ui_js_buttons.nut`, `tale_ui_js_kb4.nut` (`./bbtales.py ../mods/autopilot/tales/tale_ui_js_*.nut`).

## Open

### KB7. Recover used while swallowed by a Nachzehrer — unclear (probably fixed in 2.5.0), not reproduced
- Source: Nexus post https://www.nexusmods.com/battlebrothers/mods/675?tab=posts&jump_to_comment=154445911
  (warmdecember, 2025-05-21: "at least on previous versions … a bro with recover is swallowed by a tier 3 nacho … uses
  recover while he is swallowed"). Author: "funny bug, never saw it myself".
- Suspected code: `autopilot/hooks/actor.nut:38-40`. The `isPlacedOnMap()` guard added in `3f44046` (2024-11-12, 2.5.0
  "speculative crash fix") should skip a swallowed (removed from map) bro, but this is untested.
- Repro idea: bro with full AP and fatigue above `FatigueRecoveryRate`; a Nachzehrer (`nachzehrer_alpha`) uses
  `actives.swallow_whole` on him during his turn, or end his turn after `removeFromMap`. Assert no `actives.recover`
  use and fatigue unchanged.
- Tests (2026-11-12): not reproduced, not testable as such: a swallowed bro gets no turn in vanilla, so no end of turn;
  guard `isPlacedOnMap()` at `autopilot/hooks/actor.nut:40`. Ghoul stress battles pass.

### KB8. Stronghold mod fights: allied mercenaries are not automated — unclear / by design
- Sources: Nexus bug https://www.nexusmods.com/battlebrothers/mods/675?tab=bugs&issue_id=947209 (Needs more info, +1
  in 2026-02); posts https://www.nexusmods.com/battlebrothers/mods/675?tab=posts&jump_to_comment=154264770 and
  https://www.nexusmods.com/battlebrothers/mods/675?tab=posts&jump_to_comment=170094812 (2026-05-25: player-controlled
  town mercenaries are not auto, "68 vs 37" fights). Author: Stronghold has an option to let them fight on their own.
- Suspected code: `canAuto` in `autopilot/hooks/turn_sequence_bar.nut` requires a `player_agent`/no agent; Stronghold
  allies controlled by the player are probably non-`player`. Guests are automated (`tale_guests.nut`).
- Repro idea: a player-controlled ally that is not `scripts/entity/tactical/player` , turn AI on.
  Assert the documented behavior: it is skipped and does not block the turn order (turn passes to the player, no hang).

### KB10. Wait-all confirmation popup becomes unresponsive — not reproduced, open, cause unknown
- Source: Nexus post https://www.nexusmods.com/battlebrothers/mods/675?tab=posts&jump_to_comment=136011837
  (Thefighter52, 2024-04-10, log on mediafire, not answered). Occasional; music plays, Yes/No buttons don't react.
- Suspected code: `autopilot/hooks/turn_sequence_bar.nut:30-40` `onWaitTurnAllButtonPressed` (popup callback calls
  `initNextTurnBecauseOfWait`).
- Repro idea: press wait-all (`onWaitTurnAllButtonPressed` → confirm) at different moments: during the active bro's
  move animation, at round end, when the active entity is the last one. Assert the dialog closes and the turn moves on.
- Tried mechanism, test `known_bugs::KB10…` (2026-11-12): wait-all requested twice before the popup is shown (the UI
  shows it asynchronously, `DialogScreen.isVisible()` is false meanwhile) pushes two `MenuStack` backsteps; one Yes
  leaves one, which holds the battle's end (`onBattleEndedDelayed` waits for no backsteps) and the keys. One press works
  (control). Autopilot's `H`/`N`/`Q` handlers don't check `MenuStack.hasBacksteps()` (`turn_sequence_bar.nut:30-52,
  87-90`); vanilla's `showDialogPopup` guard has the same gap. This failed only on the engine, whose
  `DialogScreen.show` starts animating a frame late; the real page and the original drop the second request.
- In the original game (2026-11-13): both KB10 tests pass (`bbtales.py --env game -k KB10`, Autopilot 2.9.0 from the
  store): the second request pushes no second backstep, so no stale menu entry and nothing holds the battle or the keys.
  The original answers `DialogScreen.show` inline, like the real page in `--env ui` and unlike the engine's headless
  stub: right after the first press, in the same frame, `DialogScreen.isAnimating()` is true, so vanilla's guard drops
  the second press. Probes (`[when, isVisible, isAnimating, menu stack depth, frame]`):
  ```
  ["before", false, false, 0, 261], ["after 1st press", false, true, 1, 261], ["after 2nd press", false, true, 1, 261],
  ["waiting", false, true, 1, 262] … ["waiting", false, true, 1, 270]
  menu stack depth after the presses, after Yes = [1, 0]
  ```
  So the engine's fail was an engine divergence and this mechanism isn't the users' case. The file's KB10 tests can't
  run in the original as written: a closure made inside a test (a generator) sees the test's locals as null there once
  the test has yielded (`seen` in the `before` steps: "indexing null with string"); the run used a copy keeping that
  state in a root-table slot (`~/projects/bbm/bbtales/probes/game/kb10/known_bugs.nut`). Since then
  `known_bugs::KB10: wait-all pressed twice…` passes in every env: code and the engine report a screen animating
  inside its `show`, as the original does (parity probe `campaign/screen_animating`), and KB10 reads the menu stack
  after the popup's fade-out.
- Hypothesis, a second Enter binding (2026-11-13): Autopilot binds `keyup.autopilot_dialog` on every `DialogScreen`
  JS `show` and unbinds on `hide` (`autopilot/ui/mods/autopilot_new.js:105-128`). Checked whether two shows without a
  hide bind twice so that Enter confirms twice and leaves the popup stuck
  (`~/projects/bbm/bbtales/probes/game/kb10/kb10_bind.nut`, `--env ui` with the real page and `--env game`):
  1. `DialogScreen.show` called twice in one frame (no caller does this; vanilla's and Autopilot's go through
     `showDialogPopup`, whose `isVisible() || isAnimating()` guard holds in both): both run the JS `show`
     (2 `onScreenAnimating` calls, 1 `onScreenShown`), and the page has **2 bindings**. Enter then calls OK twice. The OK
     callback runs once (vanilla clears the listener after the first call). Both fade-outs end (ui: `onScreenHidden`
     twice, so a caller popping its menu backstep there pops twice). Bindings 0 and the popup is gone. In the original
     (no page access; the two bindings' OKs called directly) the result is the same: OK callback once, popup gone,
     menu stack back to its depth, no stale backstep.
  2. Wait-all pressed twice, then Enter (ui) or OK (the original): one show, one binding. The waiting round is on,
     the popup is gone, and no backstep is left.

  So the double binding needs a double show that nothing in Autopilot or vanilla makes, and even then it doesn't leave
  the popup stuck. The hypothesis doesn't explain the Nexus report.

### KB11. Freeze after SSU Lorekeeper / Fallen Hero bros end their turn (Legends + SSU) — unclear, not testable
- Source: Legends thread https://discord.com/channels/547043336465154049/1171689990439321620/1292528729460834405
  (oldbudss, 2024-10-06, 2.4.0, logs attached; suspects SSU "Stoic Focus"). Author: "might be some SSU
  incompatibility". No follow-up.
- Repro idea: only with SSU loadable: Lorekeeper origin, AI on; assert those bros' turns end.
- Not feasible (2026-11-12): SSU 8.5.2, the newest, doesn't boot on Legends 19.4.23
  (`the index 'BanditVeteran' does not exist`, `mod_sellswords/config/spawnlist_bandits.nut:1`, then
  `IsLowerVanity` in Legends' crafting); the Legends versions it was made for need vanilla < 1.5.2. Legends'
  Discord thread is titled "Sellswords Updated (SSU) (incompat since 19.3)".

### KB32. Reforged ≥ 0.8 (Kata Step removed): AP ≤ 2.6.2 tries `ai_rf_kata_step` on every AI setup; freeze on end turn — fixed in 2.7.0 (log noise), freeze unclear
- Source: Reforged #hardened https://discord.com/channels/1006908336991645757/1138845062969704509/1467875389979496519
  (guardianspear, 2026-02-02, "freeze on me trying to end my turn"), Darxo's diagnosis
  https://discord.com/channels/1006908336991645757/1138845062969704509/1468453775462371462 (user: "didn't do any
  autopilot"). Log `service/tools/discord_deep/discord_logs/reforged_1467875389979496519_log.html` (AP 2.6.2).
- Mods: Reforged + Hardened.
- Symptoms: at 22:31:51, 18 s into bro Hjalmar's turn, 12 back-to-back
  ```
  Failed to load script file "scripts/ai/tactical/behaviors/ai_rf_kata_step.(nut/cnut)". Reason: File not found.
  Failed to create new instance from "scripts/ai/tactical/behaviors/ai_rf_kata_step". Reason: Script not found.
  ```
  then the player quits to menu. No script error; the only other error is Hardened's `possessed_undead_effect.nut : 115`
  (`isAlive` on a dead weakref). So 12 AI-agent setups happened at once (AP's AI button/hotkey or all-auto), the
  missing script itself is guarded (`addBehavior(..., false)`), the freeze cause is not visible.
- Code: AP 2.6.2 `autopilot/autopilot/hooks/player.nut:145`; replaced by `AIBehaviorID` lookup in `66f068b` (2.7.0).
- Repro idea: Reforged (current) + AP HEAD: start a battle, enable AI for all bros, assert no "Failed to load script"
  for `scripts/ai/tactical/behaviors/*` in the log and every bro's agent has its skill behaviors; let one full round
  run and assert the round advances (no stuck turn).
- Tests (2026-11-12): `tale_reforged.nut`'s AI battle on HEAD; AP 2.6.2 not available here. `hardened_bugs::KB32`
  passes: an AI battle under Reforged 0.9.3 + Hardened, 37–47 behaviors per bro, no `Failed to load script`, no stuck
  turn.

### KB36. Critical exception on a skill hotkey (Aimed Shot) — unclear, probably not AP, tests pass
- Source: Legends AP thread https://discord.com/channels/547043336465154049/1171689990439321620/1330914917917659240
  (oldbudss, 2025-01-20, AP 2.5.x); log `service/tools/discord_deep/discord_logs/legends_1330914917917659240_log10.html`.
- Mods: Legends 19.0.
- Error:
  ```
  [critical] Core: Script Stacktrace:
    at selectSkillById -> scripts/ui/screens/tactical/modules/turn_sequence_bar/turn_sequence_bar.nut : 763
    at setActionStateBySkill -> scripts/states/tactical_state.nut : 1168
    at setActionStateBySkillIndex -> scripts/states/tactical_state.nut : 1094
    at -> autopilot/hooks/tactical_state.nut : 62
    at helper_activateSkillByKey -> scripts/states/tactical_state.nut : 3011
    at helper_handleContextualKeyInput -> scripts/states/tactical_state.nut : 4037
    at -> autopilot/hooks/tactical_state.nut : 16
  ```
  Native crash inside vanilla `selectSkillById` (`JSHandle.asyncCall`); AP only forwards (`__original(index)`).
- Suspected code: `autopilot/autopilot/hooks/tactical_state.nut:59-68` forwards when `isInputLocked()` is true too,
  vanilla returns early then anyway — so likely not AP.
- Repro idea: AP bro on AI control (input locked) — press a skill hotkey; assert no `asyncCall`, no error.
- Tests pass: `edge::KB36…` (a skill key during an Autopilot turn changes nothing), `legends_summons::KB36 Legends`
  (same on Legends).

## Fixed

### KB1. AI freeze: `getAmmoType` does not exist in swap-quiver behavior — fixed (2026-11-15: only Ammo-slot items are quivers)
- Source: Reforged thread https://discord.com/channels/1006908336991645757/1171689544916156426/1528466390758199316
  (lukesolas, 2026-07-19, 2.9.0; log on Google Drive; screenshot in
  https://discord.com/channels/1006908336991645757/1171689544916156426/1528466667506765896). Author asked "You don't have
  a quiver but you need one?"; reporter: the quiver was empty. No reply after.
- Error (repeats every think, the turn never ends):
  ```
  Script Error: the index 'getAmmoType' does not exist
    onEvaluate -> scripts/ai/autopilot_swap_quiver.nut : 29   (ammoType = 1)
    evaluate -> scripts/ai/tactical/behavior.nut : 97
    wrapper -> autopilot/verbose.nut : 22
  ```
- Cause: `scripts/ai/autopilot_swap_quiver.nut:26-28`. The bag filter checks
  `item.isItemType(ItemType.Ammo) && item.getAmmo() > 0 && item.getAmmoType() == ammoType`. Throwing weapons
  (javelins, throwing axes, spiked balls) and the firelance are also `ItemType.Ammo` and have `getAmmo()`, but only
  `items/ammo/ammo.nut` defines `getAmmoType()`.
- Repro idea: tactical battle, bro with a bow and an equipped quiver with `m.Ammo = 0`, throwing axes (or javelins) in
  the bag, no enemy in melee range; enable AI control (`Tactical.TurnSequenceBar.onAIButtonPressed` + confirm, or
  `bro.enableAIControl()`), run the bro's turn. Assert no script error and the turn ends within N think ticks. Variant:
  a second quiver with arrows in the bag → assert it gets equipped.
- Tests `kb1_throwing::KB1…`, `kb1_firelance::KB1…` (`tale_kb1_throwing.nut`, `tale_kb1_firelance.nut`) reproduced the
  users' stack exactly, on HEAD and 2.9.0: `getAmmoType` at `scripts/ai/autopilot_swap_quiver.nut:26` (the `filter` at
  :26-28), thrown from `onProcessAI` every think, so the turn never ends; there the engine stopped the frame. Control
  `known_bugs::swap quiver…` (full quiver in the bag) passes. Regression passes in engine and game since the fix.

### KB2. Quick-switch hotkeys still swap items when the buttons are hidden — fixed (2026-11-17)
- Source: Reforged thread https://discord.com/channels/1006908336991645757/1171689544916156426/1529467787523653702
  (lukesolas, 2026-07-22, 2.9.0 with Extra Keybinds: "despite the hotkeys being hidden they still work to switch
  weapons").
- Cause: `autopilot/hooks/tactical_state.nut:59-68` `setActionStateBySkillIndex` mapped indexes past the active
  skills to `querySwitchableItems()` regardless of `::Autopilot.quickSwitch`. The flag is set to false for Extra
  Keybinds / Legends quickly_swap_items in `scripts/!mods_preload/mod_autopilot_new.nut:89-95` and was only checked in
  `turn_sequence_bar.nut:152`. `turnsequencebar_onEntitySkillClicked` (`tactical_state.nut:48-57`) likewise swapped any
  item id.
- Repro idea: set `::Autopilot.quickSwitch = false`; bro with K active skills and a spare weapon in the bag; call
  `Tactical.State.setActionStateBySkillIndex(K)` (number key K+1). Assert the mainhand item is unchanged and no AP spent.
  Control: with `quickSwitch = true` the weapon gets swapped.
- Tests `known_bugs::KB2…` ×2 reproduced it: with `quickSwitch = false` the number key and a click with a bag item's
  id both swapped (`got [false, 4]`: weapon changed, 4 AP). Fix: with `quickSwitch` off both input hooks fall to the
  original (Legends' / quickly_swap_items' own input handling); passes code, engine and game.

### KB3. Auto Recover at end of turn bypasses Reforged Unstoppable — fixed (2026-11-17)
- Source: Reforged thread https://discord.com/channels/1006908336991645757/1171689544916156426/1514633702917931079
  (.drglord, 2026-06-11: "autopilot bypasses unstoppable meaning you can end your turn and recover without losing the
  stacks"); Lord Midas pointed at Unstoppable's `isActiveEntity` check
  (https://discord.com/channels/1006908336991645757/1171689544916156426/1515624706714243192).
- Mods: Reforged.
- Suspected code: `autopilot/hooks/actor.nut:38-80`. `onTurnEnd` uses `actives.recover` (line 79) before the original
  `onTurnEnd`. Reforged `perk_rf_unstoppable.onAnySkillExecuted` resets stacks on recover only
  `if (::Tactical.TurnSequenceBar.isActiveEntity(actor))`. Recover also spends the AP, so `unstoppable.onTurnEnd` no
  longer sees "more than half AP left" and keeps (or adds) stacks.
- Repro idea: Reforged battle; bro with `perk.rf_unstoppable` at `m.Stacks = 3`, fatigue above
  `FatigueRecoveryRate`, all AP unspent; "Auto reload/recover" defaults on; end the bro's turn manually
  (`initNextTurn`). Assert `Stacks == 0` afterwards (same as using Recover by hand). Also check
  `TurnSequenceBar.isActiveEntity(bro)` at the moment autopilot's `onTurnEnd` runs.
- Tests `reforged::KB3…` ×4 (`tale_reforged.nut`: the bro's first turn, ended by hand with all AP left). Verified
  cause: the bar sets `IsLocked` before calling `onTurnEnd`, so `getActiveEntity()` is null and end-of-turn skills ran
  with `isActiveEntity(bro) == false`: Unstoppable ignored the Recover (kept 3 stacks), and Recover's
  `HasMovedOrUsedSkill` ignored an auto bandage, so a bro could auto-bandage and then Recover in one turn
  (`got [bandage_ally, recover]`). A skill used by hand before already blocked the auto Recover (control). Vanilla's
  Recover has no such condition (9 AP is its only limit), Reforged 0.9.3 adds it.
- Fix: `actor.nut` `onTurnEnd` unlocks the bar while the auto skills run when he is first in `CurrentEntities`: Recover
  resets Unstoppable, no Recover after an auto bandage. Passes code, engine, ui and game.
- The stacks lost to the auto Recover are by design, as to Recover used by hand; "Auto recover"
  (on by default) turns the auto Recover off to keep them:
  `reforged::KB3: "Auto recover" off keeps Unstoppable stacks…`.

### KB4. Turn-order status bar shows the previous actor's effect icons — medium (visible), fixed (2026-11-17)
- Sources: BB Modding https://discord.com/channels/965324395851694140/965325048015646770/1421869893275353099
  (ranger.eu, 2025-09-28: a bro with no effect icons gets the previous bro's icons, e.g. a morale debuff, once you hover
  a tile; tooltips on them are empty); confirmed still present on 2.9.0:
  https://discord.com/channels/965324395851694140/1159048664333963305/1531790681763221725 (2026-07-28). Earlier
  variant via Lord Midas (Reforged, 2025-05-15, `log_10.html`):
  https://discord.com/channels/1006908336991645757/1171689544916156426/1372715905850544128 ("Removing AutoPilot solved
  the issue"). "The status effect bug is still happening" after 2.5.0 (KB26's fix), 2025-01-20:
  https://discord.com/channels/547043336465154049/1171689990439321620/1330914917917659240.
- Author: "Don't do nothing to status bar but hack around active entity". Candidates were
  `autopilot/hooks/tactical_state.nut:73-98` (`updateCurrentEntity`),
  `autopilot/hooks/turn_sequence_bar.nut:138-163` (`convertEntityToUIData` / `convertEntitySkillsToUIData`) and
  `ui/mods/autopilot_new.js`.
- Repro idea (UI-data level): two player bros, A with `effects.shaken` (or any status effect), B with none. A acts and
  ends turn, B becomes active; collect the status-effect payload sent to JS for the active entity (spy on
  `m.JSHandle.call` of `turn_sequence_bar`, or call the routine that builds active-entity status icons). Assert B's
  payload has no effects. Compare with the mod's hooks disabled.
- Headless test `known_bugs::KB4…` passes: the Squirrel side answers each active bro's `onQueryEntityStatusEffects`
  with his own effects, so the bug is JS-side (`ui/mods/autopilot_new.js:85-93` or vanilla's JS). Each bro's ids are
  compared with his own skills (Bertel's `terrain.hidden` is his own tile's effect).
- Reproduced in the real page, test `ui_page::KB4: after a tile hover the status bar shows the active bro's own
  effects` (`./bbtales.py ../mods/autopilot/tales/tale_ui_page*.nut`, `lib/ui_page_body.nut`). Setup: the
  early-access company against 3 thugs, Torkel (acts first) with Killing Frenzy, Bertel with no effects, Wendel dazed,
  every bro in a neutral mood (no roll for a Confident start, whose morale icon `status_effect_14.png` is the bro's own,
  `special.morale.check`); on each bro's first turn a tile hover's cost preview
  (`TurnSequenceBar.setActiveEntityCostsPreview`, what hovering a tile sends), then the icons the page shows against his
  own (`onQueryEntityStatusEffects`, morale included). Observed: Bertel is shown Torkel's `perk_36.png`; Torkel and
  Wendel their own. Without Autopilot (`ui_page_vanilla::KB4`) everybody is shown his own. Both with and without
  `--no-stable-rng`. The earlier setup (Wendel dazed only) depended on who started Confident, which the morale roll
  decides; its vanilla control failed on that once the RNG followed the test's seed (Wendel's own Confident icon was
  filtered out of "own").
- Reproduced in jsdom, test `ui_js_kb4::KB4: after a bro with an effect, the next bro's status bar shows none of it`:
  Torkel gets Killing Frenzy (`perk_36.png`; no initiative change, so he still acts first), Bertel has no effects; each
  bro, on his turn, has the mouse off the page (`::BBTales_mouseOverUI(false)`) and clicks an empty tile next to him
  once (`tactical_state.onMouseInput`: the path and its costs previewed, not walked). Bertel's bar is shown with
  Torkel's `perk_36.png`; with `-r '!mod_autopilot_new'` (vanilla UI) it is hidden and empty.
- Cause: `ui/mods/autopilot_new.js:87-93` replaced vanilla's `showEntityStatusEffectbar`, whose fade-out empties
  `mStatusEffectsContainer` on completion, with an instant hide that never empties it. The previous actor's icons
  stay in the container, and the next `showStatsPanel(true, …)` (`updateCostsPreview` on a tile hover, the first
  slot's `updateStatsPanel`) shows the container because it has children
  (`turnsequencebar_module.js:1246`, `showStatusEffectbarContainer = children().length > 0 && _show`). Consistent
  with the reports' "once you hover a tile".
- Vanilla has its own race there, which the fix must not bring back: its fade-out empties the bar when it completes,
  after the next bro's icons may already be in. Without Autopilot, Wendel (after Bertel, with `status_effect_14.png`
  of his own) is shown none of his icons; the jsdom test leaves Wendel out for that reason. So the fix is an `empty()`
  in Autopilot's instant hide, not vanilla's animated one.
- Fix: `if (!_show) this.mStatusEffectsContainer.empty();` in the override (first checked by patching it into the page
  with `t.js`); `ui_page::KB4` fails before, passes after in `--env ui` and `--env game`.

### KB5. Pressing AI while a skill (Aimed Shot) is selected makes the archer shoot until out of ammo — fixed (2026-11-17)
- Source: Reforged thread https://discord.com/channels/1006908336991645757/1171689544916156426/1291318476555685960
  (sarleon_., 2024-10-03, 2.4.0, "it's helped me cheese"); author acknowledged.
- Cause: `autopilot/hooks/turn_sequence_bar.nut:87-104` `onAIButtonPressed` enabled AI without clearing
  `Tactical.State`'s selected skill/action state (`swapToItem` does, `tactical_state.nut:35-42`).
- Repro idea: bro with a bow; `Tactical.State.setActionStateBySkillId("actives.aimed_shot")`; then turn AI on; run 3
  rounds. Assert `Tactical.State.m.CurrentActionState == null` after enabling AI and shots per turn ≤ what AP allows.
- Test `known_bugs::KB5…` partly reproduced it: after AI is pressed with Aimed Shot selected, `CurrentActionState`
  stays `SkillSelected` (2) and `SelectedSkillID` `actives.aimed_shot`; but shots stay within AP (1 a round),
  "shoots until out of ammo" not seen.
- Fix: the AI press calls vanilla `cancelCurrentAction()`; passes code, engine, game.

### KB6. Quick-switch on a non-player player-faction entity crashes: `getPerkPoints` does not exist — fixed (2026-11-17)
- Source: log `service/data/logs/Legends/1434517398211264534/log.html` (Legends help, "Sellswords Updated (SSU)"
  thread, Autopilot New ~2.6.2, Legends + SSU + Bro Studio + Plan Perks).
- Error:
  ```
  Script Error: the index 'getPerkPoints' does not exist
    at addCharacterToUIData -> scripts/ui/global/data_helper.nut : 364
    at convertStashAndEntityToUIData -> scripts/ui/global/data_helper.nut : 200
    at -> autopilot/hooks/tactical_state.nut : 41   (swapToItem)
    at -> autopilot/hooks/tactical_state.nut : 51   (turnsequencebar_onEntitySkillClicked)
  ```
- Cause: `autopilot/hooks/tactical_state.nut:35-57` — `swapToItem` goes through `m.CharacterScreen.onEquipBagItem`,
  which builds character-screen UI data that assumes a `player`. Quick-switch buttons are offered to any entity with
  `querySwitchableItems` (`turn_sequence_bar.nut:150-163`).
- Repro idea: put a non-player human (e.g. charmed enemy, or a Legends/SSU summon) in the player faction with a weapon
  in its bag; make it active; click its quick-switch item id (`turnsequencebar_onEntitySkillClicked(item.getInstanceID())`).
  Assert no script error (either the swap works or no button/no-op).
- Tests: `known_bugs::KB6…` reproduced it. On Legends 19.4.23, `legends_summons::KB6 …`, `legends_summons::A1 …`
  (skeleton and zombie): the number key past the skills or a click on a bag item's id on a Legends summon's turn throws
  the users' error verbatim (vanilla `data_helper.addCharacterToUIData` via `CharacterScreen.onEquipBagItem`). Summons:
  `legends_skeleton_low` / `legends_zombie_low`, player-controlled, `idle_agent`.
- Legends' own bug as well: `tale_legends_summons_noap.nut` (Legends without Autopilot) fails the same three ways.
  Legends 19.1.20+ integrated quickly_swap_items (`mod_legends/hooks/states/tactical_state.nut:7-72`: `swapToItem`,
  `turnsequencebar_onEntitySkillClicked`, `setActionStateBySkillIndex`) and adds `querySwitchableItems` to every actor
  (`mod_legends/hooks/entity/tactical/actor.nut:32`), so Legends offers bag items to summons and swaps them through the
  player-only character screen. With Autopilot its `swapToItem` replaces Legends' (Modern Hooks warns
  `adding a new function swapToItem … already exists`), same call, same error. A1's `querySwitchableItems` error can't
  happen on Legends (every actor has it); it turns into this one.
- Fix: `swapToItem` goes through the vanilla `onEquipBagItem` for anyone, with the bro-only UI data
  (`convertStashAndEntityToUIData`) skipped for a non-`player`, whoever's `swapToItem` runs (Legends 20 replaces ours);
  the dagger is in hand, the old weapon in the bag, 4 AP paid; passes engine and game. Under Legends
  `::Autopilot.quickSwitch` is off, so both input hooks fall to Legends', which call `swapToItem`, Autopilot's, which
  replaces Legends': Legends' bug is fixed too with Autopilot installed. The three `legends_summons` tests assert the
  dagger in hand, the old weapon in the bag, 4 AP paid, no error: pass engine and game.
  `legends_bugs::Legends: Legends' quick-switch input swaps a bro's bag item…` (a bro, key and click) passes too.
  Without Autopilot (`tale_legends_summons_noap.nut`) Legends still throws: Legends' bug to report upstream.
  With `-r mod_autopilot_new@…` that tale is XPASS, Autopilot gets into its launches too: run it
  without.

### KB9. Turn stuck on an unarmed bro: `isTurnDone` does not exist in `ai_engage_melee` (Legends) — fixed (2026-11-17)
- Source: Nexus bug https://www.nexusmods.com/battlebrothers/mods/675?tab=bugs&issue_id=886381 (Needs more info;
  invernalx 2024-12-05 and DanijelSBL 2025-02-24, 2.5.1, Legends).
- Error: `the index 'isTurnDone' does not exist` at `onEvaluate -> scripts/ai/tactical/behaviors/ai_engage_melee.nut :
  1032`, then endless `resuming dead generator` at `behavior.nut : 77` via `autopilot/verbose.nut : 15`.
- Suspicion then: Legends `ai_engage_melee` (line 1032) calls `isTurnDone()` on something that is not an actor,
  probably an entry of known allies/opponents. Autopilot wraps those in a WeakTableRef descendant (delayed melee kill
  fix, `autopilot/fixes.nut` after line 236), which may lack `isTurnDone`.
- Repro idea: Legends, unarmed bro (no mainhand, fists), enemy in melee range, AI on. Assert no script error and the
  turn ends. Also call `isTurnDone()` on the autopilot ally/opponent wrappers.
- Test `known_bugs::KB9…`: an `ActorRef` whose actor is gone throws `null ActorRef, index = isTurnDone` /
  `getCurrentProperties`: `ActorFake` (`autopilot/fixes.nut:307-320`) lacked what vanilla `ai_protect.nut:70-72` asks
  of known allies.
- Reproduced with Legends' real `ai_engage_melee`, test `legends_bugs::KB9 Legends: engage melee with a gone known ally
  evaluates without an error`: a pikeman on Autopilot (ideal range 2), his agent's known allies holding an `ActorRef`
  whose actor is gone; Legends' `ai_engage_melee.onEvaluate` asks it `isTurnDone()`
  (`mod_legends/hooks/ai/tactical/behaviors/ai_engage_melee.nut:61`, also `:1178`). Observed:
  `null ActorRef, index = isTurnDone<not-set>` thrown (warning `autopilot: null ActorRef, crashing isTurnDone`). The
  users' 2.5.1 error is the same gap seen before AP's `ActorFake` existed; `ActorFake` (`autopilot/fixes.nut:310-323`)
  still lacked `isTurnDone`. The weak ref is nulled by hand: this engine collects unreachable objects only when a battle
  ends (runner README), the original's refcounting drops a dead actor at once. The natural case
  (`KB9 Legends: an unarmed bro on AI ends his turns, no error`, fists and `hand_to_hand`) passes.
- Fix: `ActorFake` has `isTurnDone() { return true }` and `getCurrentProperties` (proposed also:
  `isArmedWithMeleeWeapon`, `getIdealRange`, `getActionPoints`, which the same loops ask); known_bugs and legends_bugs
  KB9 pass in engine, game.

### KB12. Throwing nets used although "Throw Nets" is off — fixed in 2.9.0 (`8b55a13`)
- Reforged tags `throw_net` with `AIBehaviorID`. Source:
  https://discord.com/channels/1006908336991645757/1171689544916156426/1522231585854849095 (hzlt, log).
- Regression `reforged::KB12…` (+ control) passes. Its idea: Reforged bro with a net in offhand and `perk.rf_*` net
  perks, "Throw Nets" off; AI on; assert agent has no `ThrowNet` behavior and no net is thrown in 3 rounds.

### KB13. Duplicate quick-switch buttons, and AI UI missing, with Extra Keybinds — fixed in 2.9.0 (`162de44`)
- Sources: Nexus https://www.nexusmods.com/battlebrothers/mods/675?tab=posts&jump_to_comment=159408274;
  https://discord.com/channels/1006908336991645757/1171689544916156426/1521179832090628236;
  https://discord.com/channels/547043336465154049/1171689990439321620/1418394329399169137
- Not testable here (needs Extra Keybinds).

### KB14. Animals (NgGH Magic Origins spiders/wolves/ghouls, Legends donkey/horse) hang picking up a weapon — fixed in 2.7.1 (`15a8274`, test zip `_FIX_ANIMAL2`)
- Sources: https://discord.com/channels/547043336465154049/1171689990439321620/1486010438243188854 (logs); Nexus bug
  https://www.nexusmods.com/battlebrothers/mods/675?tab=bugs&issue_id=910936. Earliest report: Legends AP thread
  https://discord.com/channels/547043336465154049/1171689990439321620/1230965860034809948 (2024-04-19, "fight hangs
  when one of my spiders moves", Magic Concept charmed spiders, AP 2.2.x); log
  `discord_logs/legends_1230966452685901894_log.html` has no AP error (hang, not crash).
- Regression idea: NgGH-like non-human player entity with `ai_pickup_weapon` and a weapon on its tile; AI on; assert
  turn ends and `m._apSkipPickup` is set after the first failed pickup. Not testable here: NgGH 3.0.0-beta.90 doesn't
  boot on Legends 19.4.23 (`LegendFavouredEnemyGhoul`).

### KB15. Freeze every battle with AC Legends: `the index 'TameChance' does not exist` at `scripts/ai/autopilot_tame.nut : 17` — fixed in 2.7.0 (`13391f8`, `_AC_LEGENDS_FIX3`)
- Sources: log `service/data/logs/Legends/1426366858357117001/log.html`;
  https://discord.com/channels/547043336465154049/1171689990439321620/1426366858357117001
- Not testable here (needs AC).

### KB16. Duplicate quick-switch buttons in Legends ≥ 19.1.20 (integrated quickly_swap_items) — fixed in 2.7.0 (`cf8bdc1`, `_QUICKLY_FIX1`)
- Source: https://discord.com/channels/547043336465154049/1171689990439321620/1406556363244441681
- `legends_summons::KB16 fixed Legends` passes: one quick-switch button per bag item, Autopilot turns its own off
  (`::Autopilot.quickSwitch == false` under Legends).

### KB17. Reforged 0.7: bros idle on AI, bottom UI disappears; JS `this.mWaitTurnAllButton.enableButton` undefined — fixed in 2.6.1 (`23684ed`, `160b682`, `_FIX_REFORGED_1`, `_FIX2`)
- Sources: https://discord.com/channels/1006908336991645757/1171689544916156426/1358811039122063551; Nexus
  https://www.nexusmods.com/battlebrothers/mods/675?tab=posts&jump_to_comment=153418359; Nexus bug
  https://www.nexusmods.com/battlebrothers/mods/675?tab=bugs&issue_id=946526
- Also Reforged help thread https://discord.com/channels/1006908336991645757/1369635691516137514/1370231864517726349
  (hackflow 2025-05-09: "js errors … new clash between Reforged and Autopilot New"); log
  `discord_logs/x_1369881243751157781/log.html` (from `reforged_1369881243751157781_log.zip`): AP 2.5.3, 76×
  `TypeError: undefined is not an object (evaluating 'this.mWaitTurnAllButton.enableButton')`. Same thread: Retinue
  Promotions old release spams `faction.update` logs (hackflow 1370229959804583937) — for retinue_ups; the
  `RF_PowerShot` error is a stale Reforged perk file, not AP.

### KB18. Censer of the Diviner: bro always skips turn — fixed in 2.6.1 (`021698b`)
- Source: Nexus bug https://www.nexusmods.com/battlebrothers/mods/675?tab=bugs&issue_id=941175

### KB19. Non-player actor in player faction breaks cancel: `the index 'cancelAIControl' does not exist` — fixed in 2.6.1 (`e08b60a`)
- Legends Master Necromancer "human carrion"; at `autopilot/hooks/turn_sequence_bar.nut : 71/83`. Sources:
  https://discord.com/channels/547043336465154049/1171689990439321620/1331459683072086037; logs
  `service/data/logs/Legends/1331459683072086037/log.html`, `.../Legends/1204906255576207400/log.html`
- Regression idea: spawn a non-`player` actor into the player faction (`Const.Faction.Player`), AI on, then cancel
  (`onCancelButtonPressed`); assert no error and `IsOnAI == false`. Covered by `known_bugs::A2: AI confirmed…` (its
  `cancel` assert: `cancelAutoActions` with a non-player ally, no error), passes; on Legends' summons too.

### KB20. Weapons with several attacks of different range (Swordstaff, fencing sword) skip turns — fixed in 2.6.0 (`adf3bf9`, `_EXPERIMENTAL3/4`)
- Sources: Nexus https://www.nexusmods.com/battlebrothers/mods/675?tab=posts&jump_to_comment=132487430;
  https://discord.com/channels/1006908336991645757/1171689544916156426/1347948035648520274
- Regression `reforged::KB20…` passes: the swordstaff bro attacks (`actives.prong`). Its idea: a weapon whose attacks
  differ in range, enemy only reachable by one of the skills; assert an attack is made, not a skip.

### KB21. Unarmed-mastery bros (Legends) pick up weapons — fixed in 2.6.0 (`b3b794b`, `_UNARMED2`); regressed as A6 (low), fixed again 2026-11-17
- Source: https://discord.com/channels/547043336465154049/1171689990439321620/1328437784297345024
- A6 (test `legends_bugs::KB21 Legends: a bro with Legends' unarmed mastery gets no pick-up-weapon behavior on AI`):
  `PROBE perk id = "perk.legend_mastery_unarmed"`, `ASSERT no PickupWeapon behavior: expected false, got true`. The
  fix (2025-01-17) checked `hasSkill("perk.legend_mastery_fist")` (`autopilot/hooks/player.nut:158`); Legends renamed
  the perk to `perk.legend_mastery_unarmed` the next day (Legends `97f6434bae`, 2025-01-18, "Rename mastery fists to
  mastery unarmed"), so the check never matched since. Now both IDs are checked; passes engine and game.

### KB22. Experimental build: `the index 'mapValues' does not exist` at `autopilot/better_attack_default.nut : 20` (unreleased stdlib) — fixed in `_EXPERIMENTAL4` / 2.6.0
- Sources: https://discord.com/channels/1006908336991645757/1171689544916156426/1348236722353213462; log
  `service/data/logs/Reforged/1348236722353213462/log.html`

### KB23. Modern Hooks error: `IsWaitingRound` field already exists in `turn_sequence_bar` (Reforged) — fixed in 2.5.2 (`d37c347`; guard at `turn_sequence_bar.nut:6`)
- Sources: Nexus https://www.nexusmods.com/battlebrothers/mods/675?tab=posts&jump_to_comment=146603190;
  https://discord.com/channels/1006908336991645757/1171689544916156426/1318631696588996648

### KB24. Skills don't work when clicked (`the index 'onSkillClickedFunc' does not exist` at `autopilot/hooks/tactical_state.nut : 47`) — fixed in 2.5.1 (`db33eb4`)
- Sources: https://discord.com/channels/547043336465154049/1171689990439321620/1309922337507905618; log
  `service/data/logs/Legends/1309922337507905618/log.html`

### KB25. Delayed melee kill crash/hang (Reforged "Spinning the Flail", `ai_engage_melee.nut : 396`; ifrit arena crash `: 444`) — fixed in 2.5.0 (`autopilot/fixes.nut`, "great delayed melee kill fix")
- Sources: Nexus https://www.nexusmods.com/battlebrothers/mods/675?tab=posts&jump_to_comment=145353375,
  …&jump_to_comment=143292930
- Regression idea: kill an enemy with a delayed (scheduled) melee hit while another bro is evaluating; assert no
  access to a dead actor (no `resuming dead generator`). Covered by the AI battles in general.

### KB26. Status effect icons vanish for the next bro after manual wait — fixed in 2.5.0
- Source: https://discord.com/channels/547043336465154049/1171689990439321620/1291414807010086964
- Reported "still happening" after 2.5.0: that was KB4. Covered by the AI battles in general.

### KB27. Bannerman with banner hangs (`resuming dead generator`, `autopilot/better_behavior.nut : 26`) — tracker "Fixed" (version not stated, likely 2.5.0)
- Source: Nexus bug https://www.nexusmods.com/battlebrothers/mods/675?tab=bugs&issue_id=863000
- Covered by the AI battles in general.

### KB28. Pets/non-players without `querySwitchableItems`: `the index 'querySwitchableItems' does not exist` at `autopilot/hooks/turn_sequence_bar.nut : 155` — fixed in 2.3.0 (`8352dd6`)
- NgGH Well Trained Pets, AC; AC pets had no action buttons. Sources: log
  `service/data/logs/Legends/1204906255576207400/log.html`; Nexus bug
  https://www.nexusmods.com/battlebrothers/mods/675?tab=bugs&issue_id=745537
- Regression idea: AC/vanilla dog in player-animal faction becomes active with AI on; assert
  `convertEntitySkillsToUIData` works. `behaviors::dogs…` passes: the wardog's turn bar UI data is built every frame of
  its turns.

### KB29. Weapon broken at 0 durability: can't switch to the bag weapon / turn stuck — fixed in 2.2.0, extra fix 2.5.0
- Sources: Nexus bug https://www.nexusmods.com/battlebrothers/mods/675?tab=bugs&issue_id=838517; post
  …&jump_to_comment=136228395
- Regression `known_bugs::KB29…` passes: the hand axe breaks (`lowerCondition` after his first swing, what a hit on
  50+ armor does), the spare spear is used and the turn ends.

### KB30. Stale JS error `this.mWaitAll.button` in `autopilot_new.js:109` (UI not showing) — stale per author (code gone)
- Sources: Nexus bug https://www.nexusmods.com/battlebrothers/mods/675?tab=bugs&issue_id=950243; post
  …&jump_to_comment=158947291

### KB31. `division by zero` in `getFatigueScoreMult`, hit by an enemy — not an Autopilot bug, fixed in Hardened (`76ba4f3`)
- Source: Reforged #hardened https://discord.com/channels/1006908336991645757/1138845062969704509/1383466229917945856
  (ucross, 2025-06-14, AP 2.6.x; repeated twice, screenshot 1383469117583130727). Log too big to post; error pasted.
- Mods: Reforged + Hardened (+ Reforged AIAgentFixes experimental module).
- Symptoms: freeze when an enemy (Raider captain "Guntbert the Pickpocket") breaks free of a net and keeps AP:
  ```
  evaluate -- Guntbert the Pickpocket (919779), NextBehaviorToEvaluate: 5 (Attack.Default)
  Script Error: division by zero
    getFatigueScoreMult -> scripts/ai/tactical/behavior.nut : 893
      maxFatigue = 63, currentFatigue = 63, fatigue = 0, apPct = 0.444444
    -> autopilot/better_attack_default.nut : 48
      __original = Function, score = 0.325079
  ```
  Vanilla `0.4 + (1.0 - fatigue / (maxFatigue - currentFatigue)) * 0.6` with `fatigue` an integer `0` (from
  `Math.max(0, …)`) and fatigue full → integer division by zero. AP's rewrite replaces vanilla `ai_attack_default`
  for **every** entity whose behavior class is exactly `ai_attack_default`, enemies included (TODO "apply for our bros
  only" at the top of the hook; `autopilot/autopilot/better_attack_default.nut:48`
  `score *= this.getFatigueScoreMult(this.m.Skill)`, hook scope at lines 13–17), and picks any
  `isUsable() && isAffordable()` skill, so a zero-fatigue skill at full fatigue reaches it.
- Repro idea: an enemy brigand whose fatigue == max fatigue, one usable 0-fatigue attack and an adjacent bro; run
  `ai_attack_default.onEvaluate(enemy)`. Assert no script error and a finite score. Same for an AP bro at full fatigue.
- Tests `kb31*::KB31…` pass (`tale_kb31.nut`, `tale_kb31_vanilla.nut`, `tale_kb31_reforged.nut`, body in
  `lib/kb31_body.nut`): vanilla's `getFatigueMax()` is `Math.floor(…)`, a float in BB, so the division is a float one
  (NaN, score 0), not an error; same with Reforged 0.8.18 and without Autopilot.
- Reproduced with an integer max fatigue (2026-11-12): `discord_bugs::KB31…` (Autopilot) and
  `discord_bugs_vanilla::KB31…` (without it) fail the same way, packed and `--isolate`:
  ```
  PROBE fatigue: types, current, max = ["integer", "integer", 80, 80]
  PROBE skill picked = "actives.chop"
  ASSERT KB31: attack_default's evaluation throws: expected null, got "division by zero"
  ```
  The test gave the thug Hardened's `getFatigueMax()` as it was before its `76ba4f3` (2025-06-21, "fix: rare ai crash,
  when evaluating skills while fully fatigued"): `::Math.max(stamina, min)`, an integer
  (`3rdparty/Hardened/mod_hardened/api/hooks/entity/tactical/actor.nut`, now `::Math.maxf`, with a comment naming
  vanilla's `getFatigueScoreMult`). The user's report (2025-06-14) predates that fix.
- So: Hardened's bug (fixed a week after the report) on vanilla's unguarded division (`behavior.getFatigueScoreMult`);
  vanilla `ai_attack_default` (same `isUsable() && isAffordable()` filter, same call) throws too. Autopilot's rewrite
  only puts its own file in the stack; a guard in `better_attack_default.nut:48` would only hide it there.
  `hardened_bugs::KB31 Hardened` passes: Hardened's max fatigue is a float now. The integer tests were removed
  2026-12-03: old Hardened isn't supported, vanilla and Reforged give a float max fatigue.

### KB33. Hardened Throwing Mastery breaks AP quick-switch buttons: `the index '0' does not exist` — fixed in Hardened (bandaid; 1.26.3 passes)
- Sources: Reforged #general https://discord.com/channels/1006908336991645757/1283857645492502549/1294698028250173520
  (Darxo, 2024-10-12: "Hardened is currently slightly incompatible with Autopilot New, only with Throwing Mastery");
  log https://discord.com/channels/1006908336991645757/1283857645492502549/1294687416891736217 →
  `service/tools/discord_deep/discord_logs/reforged_1294687416891736217_log.html`; discussion in BB Modding AP thread
  https://discord.com/channels/965324395851694140/1159048664333963305/1294721320550010950 (MSU issue #435; Darxo
  "will implement a bandaid in my mod").
- Mods: Reforged + Hardened, AP 2.3/2.4.
- Symptoms: UI breaks for a bro with Throwing Mastery (turn-sequence skill bar data fails):
  ```
  Script Error: the index '0' does not exist
    at -> mod_hardened/hooks/skills/perks/perk_mastery_throwing.nut : 48   (_items = Array)
    at -> msu/hooks/skills/skill_container.nut : 511
    at -> msu/hooks/items/item_container.nut : 19
    at -> msu/hooks/items/item_container.nut : 9
    at -> autopilot/hooks/player.nut : 152                                  (querySwitchableItems)
    at -> autopilot/hooks/turn_sequence_bar.nut : 161                       (convertEntitySkillsToUIData)
  ```
  AP calls `isActionAffordable([item])` (one element when the slot is empty) and `isActionAffordable([])`; vanilla
  always passes `[current, new]` pairs, and Hardened's hook indexed into the array.
- AP code, still the same shapes: `autopilot/autopilot/hooks/player.nut:227` (`[currentItem, item] : [item]`) and
  `autopilot/scripts/ai/autopilot_swap_quiver.nut:17` (`isActionAffordable([])`, added 2.8.0).
- Repro idea: bro with Throwing Mastery, a throwing weapon in the bag and an empty hand; build
  `convertEntitySkillsToUIData(bro)` and run `autopilot_swap_quiver.onEvaluate`. Assert no error.
- `hardened_bugs::KB33` passes: Hardened 1.26.3's `perk_mastery_throwing.getItemActionCost` iterates `_items`
  (no `_items[0]` any more), as do Reforged 0.9.3's and Legends' other `getItemActionCost` implementations; with the
  free swap on, `isActionAffordable([axe])` and `([])` are true, buttons build, no error.

### KB34. Crash when auto-retreat makes AP use end-of-turn skills (ifrits) — fixed in 2.4.0
- Source: Reforged help https://discord.com/channels/1006908336991645757/1285943503469150228/1285943503469150228
  (thought_follower, 2024-09-18, "no crash with autopilot removed"; test build `mod_autopilot_new_2.3.1_fleeing.zip`
  did not help); log `service/tools/discord_deep/discord_logs/reforged_1285971228192145551_log.html`. Fix `00d60f1`
  "really do not autouse skills when retreating" (2024-10-03), CHANGELOG 2.4.0 "fixed crash when retreating".
- Mods: Reforged, MSU.
- Error:
  ```
  [critical] Core: Script Stacktrace:
    at unknown -> NATIVE : -1
    at -> msu/hooks/skills/skill.nut : 313
    at tryUseSkill -> autopilot/hooks/actor.nut : 46
    at -> autopilot/hooks/actor.nut : 80
    at initNextRound -> .../turn_sequence_bar.nut : 314
    at -> autopilot/hooks/turn_sequence_bar.nut : 21
  ```
- Code now: `autopilot/autopilot/hooks/actor.nut:39-40` checks `!::Tactical.State.isAutoRetreat() && isPlacedOnMap()`.
- Regression idea: a bro having bandages/a loaded crossbow; trigger auto-retreat (`Tactical.State` retreat); advance a
  round. Assert no skill `use()` from `onTurnEnd`, no error.
- Regression `edge::KB34…` passes: retreat while on AI: Autopilot off, auto-retreat on, no end-of-turn skill used, the
  company leaves.

### KB35. Reforged tooltip error on AP buttons: `the index 'extend' does not exist` — fixed in 2.5.0 (likely)
- Source: Reforged help https://discord.com/channels/1006908336991645757/1284950853362520218/1284950853362520218
  (uguu1220, 2024-09-15, AP 2.3.x; the reported freeze was a Hybridization weapon swap, gone after removing AP
  https://discord.com/channels/1006908336991645757/1284950853362520218/1286746147452616808, but the user also ran an
  outdated game exe); log `service/tools/discord_deep/discord_logs/reforged_1284950853362520218_log.html`.
- Mods: Reforged, Swifter.
- Error (hovering AP's turn-bar buttons):
  ```
  Script Error: the index 'extend' does not exist
    at -> mod_reforged/hooks/ui/screens/tooltip/tooltip_events.nut : 39   (_elementId = ...AIButton / ...CancelButton)
    at -> swifter/tooltip_events.nut : 6
    at -> scripts/!mods_preload/mod_autopilot_new.nut : 68
  ```
- Code now: tooltips moved to `autopilot/autopilot/hooks/tooltip_events.nut` (`534cdbe`, 2024-10-15, first in 2.5.0).
- Regression `reforged::KB35…` passes: `TooltipEvents.general_queryUIElementTooltipData(null, id, null)` for every AP
  button id in `::Autopilot.Tooltips` returns an array, no error.

### KB37. A two-hander drawn from a full bag loses the weapon in hand — fixed (2026-12-01)
- Source: Legends AP thread https://discord.com/channels/547043336465154049/1171689990439321620/1577158749053780068
  (atmus81, 2026-12-01, AP 3.0.0); logs `service/tools/discord_deep/discord_logs/legends_1577158749053780068_log.html`,
  `legends_1577159719406149702_log.html` (`Could not add Shortsword to bag because no empty slot was found` after
  `SwitchTo.Melee`).
- Mods: Legends 19.4.23, Fantasy Brothers RotU; not Legends-specific, reproduced on vanilla.
- Cause: vanilla V5 (`../VANILLA_BUGS.md`), `ai_switchto_melee`/`ai_switchto_ranged` with a shield on and both bag
  slots taken bag the shield and lose the old weapon.
- Fix: `autopilot/fixes.nut`, `getNumberOfEmptySlots` counts only unlocked bag slots; test `tale_bag_swap.nut`, KB37.

### KB38. A bro on AI choosing Recover hangs the battle under Legends 20 — high, fixed (2026-12-20)
- Source: https://bb.hackflow.ru/log/start-new-lone-wolf (2026-12-18, AP 3.1.1, Legends 20.0.8,
  Fantasy Brothers 7.2, lone wolf): "everything works as intended until my bro uses recover. then
  the game lags out".
- Test: `legends_bugs[legends20]::KB38 Legends: a bro on AI picks Recover, his turn ends`
  (`tale_recover.nut`'s first battle on Legends 20.0.0). Before the fix `Wendel uses skill Recover`
  endlessly, no other turn starts, the launch times out.
- Cause: as A6, Legends 20's `recover_skill.onUse` takes its human branch for `isPlayerControlled()`
  bros: `IsTurnDone = true` and `Tactical.State.updateCurrentEntity()` inside
  `ai_recover.onExecute`'s `m.Skill.use()`. The nested update calls `agent.think()`, which executes
  the same `ActiveBehavior` again (not done evaluating), and `use()` passes: Legends' Recover costs
  all AP left, now 0, and its first-skill flag drops only in `onAnySkillExecuted`, after `onUse`.
  Each use nests deeper. Legends' AI units take the branch with `setActionPoints(0)` only, so
  nothing re-enters.
- Fix: `updateCurrentEntity` returns when called inside itself
  (`autopilot/hooks/tactical_state.nut`); the outer AI action finishes and the turn ends as usual
  on a later frame. The guard holds the frame number, not a flag: an error inside can't leave it
  set, while a `try`/`catch` rethrow would lose the error's stack in the log.

### KB39. A bro with blocked hands hangs on his AI turn — high, fixed (2026-12-22)
- Source: Nexus post by Nyuubee, 2026-12-22, https://www.nexusmods.com/battlebrothers/mods/675?tab=posts
  (AP 3.2.0, Non-Human Recruits 1.4.1, log https://pastebin.com/FRrr878S): "it just freezes when it
  reaches my unhold's turn", fine in 3.1.1.
- Tests: `nonhuman::unhold on AI fights, no stuck turn`, `nonhuman::a knife next to an unhold…`
  (`tale_nonhuman.nut`).
- Cause: `ai_switchto_ranged.onEvaluate` in `scripts/!mods_preload/mod_autopilot_new.nut` read the
  main hand as `m.Items[Mainhand][0]`, which is `-1` in a blocked slot; Non-Human Recruits blocks
  the hands of its beasts. `ammoTypeFor(-1)` threw `the index 'isItemType' does not exist`, the
  evaluation started over each frame. Its other Unholds, Alp, Nachzehrer, Schrat and Geist hung too.
- NgGH Magic Concept's beasts (3.0.0-beta.90, mnshdw's fork, Legends 19.4.23) block hands the same
  way and hung too: Spider, Direwolf, Hyena, Serpent, Unhold, Ghoul, Luft, Schrat, Lindwurm and its
  tail, Trickster God. All go on with the fix.
- Fix: the hand is read by `getItemAtSlot()`, which gives null for a blocked slot. A bro with a
  blocked main hand gets no `ai_pickup_weapon` and `autopilot_seek_weapon` either: he walked for
  weapons he can't hold (`autopilot/hooks/player.nut`).
- Not reproduced: "orc young not working" from the same post, the mod's orcs fight armed or not.

### KB42. An item he may not equip is lost from the bag — high, fixed (2026-12-22)
- Found 2026-12-22 by us, in AP 3.1.1 as well; no reports.
- Tests: `tale_refused.nut` (no left hand), `tale_refused_mods.nut` (Challenges' bans, Druid's
  Beastform), `tale_refused_legends.nut`.
- Cause: vanilla's `ai_switchto_melee` and `ai_switchto_ranged`, our shield, net, quiver and bomb
  behaviors take the item out of the bag and don't look whether `equip()` refused it. Mods refuse
  there, a missing hand by a blocked slot. The same item on the ground drew him, new in 3.2.0,
  he failed to pick it up and went for no other till the end of battle.
- Fix: `::Autopilot.canEquip()` (`autopilot/can_equip.nut`) asks `equip()` itself without equipping;
  whatever it lets through and `equip()` still refuses goes back to the bag, `putBack()`.
- `autopilot_seek_weapon` is off without `ai_pickup_weapon`: he walked and picked nothing up.

### KB43. A loaded crossbow in the bag isn't drawn when he has no bolts — low, fixed (2026-12-22)
- Found 2026-12-22 comparing with AP 3.1.1, new in 3.2.0; no reports.
- 3.1.1 draws it and shoots the bolt it holds, 3.2.0 leaves it in the bag and fights with fists.
- Only one put away loaded during the battle: the game unloads those in the bag as it starts.
- Test: `tale_ammo.nut`, "nothing in hand, loaded crossbow in the bag…".
- Cause: `ai_switchto_ranged` hooks in `scripts/!mods_preload/mod_autopilot_new.nut` asked
  `hasAmmoFor()` of the weapon in the bag, `isLoaded()` only of the one in hand.
- Fix: `hasAmmoFor()` counts a loaded one as having ammo.

### KB44. All bros badly wounded, the foes can't come: melee bros idle — fixed (2026-12-22)
- Found 2026-12-22 comparing with AP 3.1.1, new in 3.2.0; no reports.
- Everyone at 20% HP, foes rooted: Bertel and Wendel attack in 3.1.1, never do in 3.2.0. With no
  archer such a battle has no end on AI.
- Cause: `isCareful` in `autopilot/hooks/player.nut` has them wait for the foes unless those defend
  (`foeDefends`) or a bro is engaged; foes that stay put for another reason aren't told.
- Test: `tale_wounded.nut`, "all bros wounded, the foes can't come…".
- Fix: they go for the foes once none of them came closer over a round (`foesStay`).

### KB40. NgGH's Spider Eggs can't be played: no skill bar, no AI — fixed (2026-12-22)
- Not new: the `player_agent` check is there since AP 2.0.
- Seen 2026-12-22 on NgGH 3.0.0-beta.90 (mnshdw's fork), Legends 19.4.23; no reports.
- `convertEntityToUIData(eggs).isEnemy` is true on their own turn with Autopilot, AI off, and false
  without it: the UI hides the stats panel and doesn't ask for their skills.
- Cause: `isHumanControlled` (`autopilot/hooks/turn_sequence_bar.nut`) knew a player's agent by
  `ClassName == "player_agent"`; theirs is `nggh_mod_spider_egg_player_agent`, with the player's ID
  (`::Const.AI.Agent.ID.Player`). `canAuto` is false for them too, so on AI the battle waits for the
  player on each their turn.
- Tests: `tale_nggh.nut`, "spider eggs…".
- Fix: the agent is told by its ID. On AI they hatch spiders, which act by themselves
  (`autopilot_summon_beast`), and lay one more egg if they can't hatch any.

### KB41. Hireable beasts on AI use their skills poorly — fixed (2026-12-22)
- Seen 2026-12-22 on NgGH (as KB40) and Non-Human Recruits 1.4.1, by code and battles.
- Fixed 2026-12-22: a Schrat hits a lone foe with Uproot, an Unhold with Sweep, `MinTargets` of
  their behaviors is 1 as in vanilla's `schrat_agent`, `unhold_agent`.
  Test: `tale_nonhuman.nut`, "… on AI hits a lone foe".
- Fixed 2026-12-22: a skill none of his behaviors lists brings those that do (`addSkillBehaviors`),
  an Alp puts foes to sleep. A Nachzehrer gets his feast's one.
- Fixed 2027-01-01: that one hung each turn of a recruited Nachzehrer, "the index 'getSize' does not
  exist", as his size is in his background. He feasts only where he stands: the recruit's skill is
  usable only on a corpse, so the behavior never leads him to one.
  Tests: `tale_skill_behaviors.nut`, `tale_nonhuman.nut`.
- The same fixed NgGH's Alp: with his Auto-Teleportation on he fades away when he or another alp is
  hit, by `ai_alp_teleport` of his agent, which AI control replaces. Test: `tale_nggh.nut`.
- Fixed 2026-12-22: end-of-turn help (`autopilot/hooks/actor.nut`: Recover, bandages, break free,
  reload) is for all player's descendants. Test: `tale_nggh.nut`, "a tired unhold…".

### KB45. A bro waiting next to where his walk ends hangs the battle — high, fixed (2026-12-26)
- Seen 2026-12-26 in a simulated battle (Reforged, a bro with Adrenaline): "the index 'IsEmpty' does
  not exist" via `better_behavior.nut:72`, then endless "resuming dead generator".
- Vanilla's bug, `VANILLA_BUGS.md` V19; foes hang the same. Autopilot's guards in `fixes.nut`
  against a `_tile` of 0 only moved the error on to `movementCosts.End.IsEmpty`.
- Fixed: `ai_engage_melee` with a dead generator drops it and waits, or scores 0 if he can't.
  For one under autopilot `engage_melee.nut` doesn't cut such a walk, so no error.
  Test: `tale_engage_own_tile.nut`.

### KB46. A melee bro draws a crossbow with no one to shoot and puts it away the same turn — fixed (2026-12-28)
- Found 2026-12-28 by us, no reports: a pike in hand, a crossbow in the bag; 8 AP gone, 4 with Quick
  Hands, for several turns in a row.
- Cause: vanilla's `ai_switchto_ranged` looks for a target in range unless the agent has
  `Order.EngageRanged`, an order taken for an ID: 11, the ID of `ai_attack_bow`, which we add to the
  melee agent. `ai_switchto_melee` asks by the right ID, finds no target and switches back.
- Fix: `ai_attack_bow` is hidden from that check (`mod_autopilot_new.nut`). Not for a bro with
  nothing to fight with in hand, say out of javelins: he draws at any distance, as before.
- Test: `tale_ammo.nut`, KB46.

### KB47. A melee bro doesn't reload a crossbow he drew — fixed (2026-12-28)
- Found 2026-12-28 by us, no reports. The game unloads crossbows in the bag as a battle starts, his
  agent had no `ai_reload`: only the end of turn auto reload did it, with that off he never shot.
- Fix: the melee agent gets `ai_reload`; with Quick Hands he draws, reloads and shoots in a turn.
- Test: `tale_ammo.nut`, KB47.

### A1. Number key past the skills on a non-player ally: `querySwitchableItems` does not exist — low, fixed (2026-11-17)
- Test: `known_bugs::A1: number key past the skills on a non-player ally: no error` —
  `./bbtales.py -k A1 ../mods/autopilot/tales/tale_known_bugs.nut`
- Setup: a bandit thug in the player's faction under human control (player's agent, `IsControlledByPlayer`), standing
  in for Legends/NgGH/SSU player-controlled summons; on his turn a number key one past his skills
  (`setActionStateBySkillIndex(n)`).
- Observed: `ASSERT no error: expected null, got "the index 'querySwitchableItems' does not exist"`; 2.9.0 same.
- Expected: nothing happens, as vanilla does for an index past the skills.
- Cause: `autopilot/hooks/tactical_state.nut:59-68` maps every index past the actives to
  `e.querySwitchableItems()`, which only `player` has (`autopilot/hooks/player.nut:213`);
  `convertEntitySkillsToUIData` checks `"querySwitchableItems" in _entity` (`autopilot/hooks/turn_sequence_bar.nut:152`),
  this path doesn't.
- Fix: a number key past the skills of a non-`player` falls to vanilla; passes code, engine, game. It shows no
  quick-switch buttons, so nothing is swapped (asserted: no error, weapon kept, no AP spent). Where buttons are shown
  (Legends gives every actor `querySwitchableItems`) the key swaps, see KB6.

### A2. AI button with a non-player ally under the player's control: `isGuest` does not exist — medium (modded), fixed (2026-11-17)
- Tests: `known_bugs::A2: AI button on a non-player ally's turn: no error` and
  `known_bugs::A2: AI confirmed with a non-player ally in the company: no error, bros on AI` —
  `./bbtales.py -k A2 ../mods/autopilot/tales/tale_known_bugs.nut`
- Observed: pressing AI (button or `Q`) on that ally's turn throws `the index 'isGuest' does not exist` at
  `autopilot/hooks/turn_sequence_bar.nut:17` from `onAIButtonPressed` (:87-89); pressing it on a bro's turn and
  confirming throws the same inside the popup's callback, in the loop over `AllEntities` (:95-101); 2.9.0 same.
- Expected: the ally is either automated or skipped, the bros go on AI.
- Cause: `canAuto` (`turn_sequence_bar.nut:15-20`) calls `isGuest()`, a `player` method, on any human-controlled
  entity; KB19's fix guarded `cancelAIControl` only. In the confirm loop every entity after the ally in `AllEntities`
  stays manual (in the test the ally came last, so the three bros still got AI). Legends' player-controlled summons
  and NgGH's beasts are such entities.
- Not reproduced with Legends' summons: they have `isGuest()` and an `idle_agent`, so `canAuto` is false for them
  (the AI button on a summon's turn does nothing; confirming AI on a bro's turn puts the bros on AI; KB19's cancel
  passes). A risk for summons without `isGuest` (NgGH; not loadable).
- Fix: `canAuto` takes only `player`s; NgGH minions and Hexe-charmed foes keep their own AI (NgGH has its own autopilot
  toggle for minions). Passes code, engine, game.

### A4. Attack choice goes NaN with a negative-scored option and always takes the last one — low (latent), fixed (2026-11-17)
- Test: `known_bugs::A4: attack choice with a negative-scored option still prefers the good one` —
  `./bbtales.py -k A4 ../mods/autopilot/tales/tale_known_bugs.nut` (drives the real
  `ai_attack_default.selectBestTargetAndSkill` with two stub skills and stub scores, 50 picks)
- Observed: options scored `[1.0, -0.5]`: `expected {good = 50}, got {bad = 50}`. Control `[1.0, 0.1]` picks mostly
  the good one; 2.9.0 same.
- Expected: the positive option wins; the negative one (a target next to an ally) is dropped.
- Cause: `autopilot/better_attack_default.nut:81-85` weighs options by
  `Math.pow(score, AttackRangedChancePOW = 1.9)`; a negative score gives NaN (in C's libm as in the engine's),
  `std.Rand.index` then never gets `roll <= 0` and returns the last option. `scoreRangedTarget` (:119-173, the
  subtraction at :148) makes ranged scores negative for targets with allies adjacent
  (`TargetPriorityHittingAlliesMult = -0.8`). With the bad option picked, `onEvaluate` returns `max(0, …)` = 0: the
  bro doesn't attack at all though a good attack exists. Needs a bro with two or more attack skills of which one is
  ranged (modded hybrids); vanilla weapons have one ranged skill per weapon. Latent.
- Fix: a score ≤ 0 weighs 0; passes code, engine, game.

### A5. Skill tooltip for an entity no longer in battle throws — low, fixed (2026-11-17)
- Test: `known_bugs::A5: skill tooltip for an entity that is gone: null, as vanilla` —
  `./bbtales.py -k A5 ../mods/autopilot/tales/tale_known_bugs.nut`
- Observed: `onQuerySkillTooltipData(-1, "actives.no_such_skill")` → `the index 'getItems' does not exist`; vanilla
  returns null; 2.9.0 same.
- Cause: `autopilot/hooks/tooltip_events.nut:72-77` calls `entity.getItems()` without checking
  `Tactical.getEntityByID` found one. A hover over a dying entity's skill can ask for it.
- Fix: a gone entity gives null; passes code, engine, game.

### A6. An archer on AI using Legends' Full Draw: `the index 'getDelay' does not exist` — medium (Legends 20), fixed (2026-12-16)
- Test: `legends_bugs[legends20]::A6 Legends: an archer on AI draws Full Draw without an error` —
  `./bbtales.py -k A6 ../mods/autopilot/tales/tale_legends_bugs.nut`; Legends 19.4.23 has no Full Draw.
- Observed: `SCRIPT_ERROR the index 'getDelay' does not exist at onExecute (ai_attack_bow.nut:131)` on the draw.
- Cause: `legend_full_draw_skill.onUse` takes its human branch for `isPlayerControlled()` bros, which autopilot bros
  are: `IsTurnDone = true` (or `entityWaitTurn` with bow mastery) and `Tactical.State.updateCurrentEntity()` right
  inside the AI's `SelectedSkill.use()`. Without mastery the bro is still the active entity, so his agent thinks
  again, a nested `ai_attack_bow.onExecute` fails the use (no AP left) and nulls `SelectedSkill`, and the outer one
  calls `getDelay()` on null. With mastery he waits first, so nothing re-enters; Legends' `onResumeTurn` (shot on
  resume) runs from the turn bar, outside the AI, without an error.
- Fix: a bro under Autopilot takes Full Draw's AI branch (`autopilot/better_behavior.nut`, Legends only): AP to 0, the
  shot at his next turn start, as Legends' own marksmen; human-played bros keep Legends' branch.
- KB38's guard alone also passes the test (the nested update returns); it fails with neither, in
  code and engine. Full Draw is the archer's only shot and he stands in the back row, out of its
  minimum range of 3: the random seed picking it among the shots held in engine only, code's rolls
  differ.

### A7. A tired bro on AI recovering at turn end hangs under Legends 20 — high, fixed (2026-12-16)
- Source: a Discord DM to the author (AP 3.1.1, Legends 20.0.8): a bro's turn ended with fatigue
  left, stack overflow with `Entity … is about to get removed` repeated; came with a patch mod
  `zzzz_autopilot_legends20_recover_fix` 1.0.0. Fixed in `313871a`, unreleased after 3.1.1.
- Test: `legends_bugs[legends20]::Legends: a tired bro on AI recovers on ending his turn, the battle
  goes on`.
- Cause: autopilot's `actor.onTurnEnd` uses Recover (auto recover); Legends 20's
  `recover_skill.onUse` then ends the turn itself through `Tactical.State.updateCurrentEntity()`,
  inside the `initNextTurn()` already ending it, so the next entity's turn ends too.
- Fix: `actor.nut` marks `autopilot_TurnEndingFrame` while the end-of-turn skills run;
  `updateCurrentEntity` returns on that frame. Needed besides KB38's fix: the end-of-turn Recover
  runs for every player bro, also one whose turn the player ends by the button or key, outside
  `updateCurrentEntity`.

## Not bugs / skipped

### A3. A bro charmed when AI is switched on stays manual after the charm ends — low, not a bug
- User, 2026-11-17: pressing AI again takes him in; no reports. Its test `edge::A3` is removed (2026-12-03).
- Observed: `ASSERT on autopilot's agent when the charm ends: expected ["military_melee_agent", true],
  got ["player_agent", false]`; he never acts on AI: his turns wait for the player while the rest of the company is
  on AI (`IsOnAI` true); 2.9.0 same.
- Expected then: he joins AI once he's the player's again (a bro charmed *after* AI was on does: test
  `edge::charmed on AI: back on autopilot's agent when the charm ends` passes).
- Cause: `onAIButtonPressed` (`autopilot/hooks/turn_sequence_bar.nut:87-103`) enables AI only for the entities
  `canAuto` at that moment; a charmed bro is in the hexe's faction then. Vanilla's `charmed_effect.onRemoved` restores
  the `player_agent` it saved. Nothing re-enables AI later.

### Not Autopilot bugs (errors that only pass through its wrappers)
- Legends `legend_piercing_bolt/shot_skill.getAffectedTiles()` returning null → `_nexti failed` / `cannot iterate
  null` in `ai_attack_bow.nut : 182` (Legends, fixed by Legends 2025-04):
  https://discord.com/channels/547043336465154049/1171689990439321620/1360919474169188573, logs
  `service/data/logs/Legends/1350406019276341348/`, `.../1360912928462868510/`.
- Reforged Command behavior looping (reported to Reforged by the author,
  https://discord.com/channels/1006908336991645757/1171689544916156426/1333445672686321715; also hackflow's own report
  https://discord.com/channels/1006908336991645757/1333445407417565196/1333445407417565196); Legends Vala
  spiritual bond `onDamageReceived` null arithmetic; SSU AoO crash; Sellswords `aimed_shot` `isAttackable`; MaJin's
  Retinue & Cart Expansion changing `bandage_ally_skill.onVerifyTarget` signature (Modern Hooks warning,
  Nexus …&jump_to_comment=176104680); `ai_attack_knock_out` / hitchance-adj `DefenderProperties`; translated
  launcher/Chinese files (Nexus bug 946526 follow-up); broken Reforged repack (Reforged 2025-06-22).
- Legends temp-roster crash (villagers/envoys) `updateVisibilityForFaction` at `actor.nut : 524`, AP only in the stack
  (`turn_sequence_bar.nut : 22`): fixed by Legends patch 19.0.26 —
  https://discord.com/channels/547043336465154049/1348270958191972402/1348270958191972402, log `discord_logs/legends_1348270958191972402_log.html`.
- MSU `onBeforeAnySkillExecuted` on a broken weapon (hackflow's report to MSU,
  https://discord.com/channels/965324395851694140/1288492816976318486/1307567043339358291, log
  `discord_logs/bbmodding_1307567642009145465_msu-bug-broken-weapon.html`) — MSU, AP frames are `verbose.nut` wrappers.
- MSU `skill_container.nut : 50` "value … not acceptable" in `onMovementFinished` (Legends 2024-02-19,
  `discord_logs/legends_1208949602846376006_log.html`) — AP only `verbose.nut : 21` / `tactical_state.nut : 95` wrappers.
- Magic Concept magic missile disappearing with AP (Legends 2025-06-04, 871363654610726922/1379721482082582580) — MC
  side, AP has no MC code; MC wraith.nut conflict (2023-11-16, Adam-hooks AP) — stale.
- Fleeing webknecht ZoC crash (happens without AP), "save corruption" claim with no log (2025-11-04), handgonne and
  "debug log dump" guesses by Reforged devs — no evidence.
- Archers shooting allies (Reforged 2025-12-13) — known feature request (friendly fire).

### Feature requests / by design (skipped)
Friendly fire by ranged/AoE bros (many requests; partly reduced in 2.7.1/2.8.0); per-bro auto toggle; a "don't use
ranged/AoE" option; keybind for AI start (Q added in 2.8.0); voice of Davkul, Perfect Focus, Legends Vala/Druid skills,
slingshot, Time-Crossing Commando, dragonslayer skills not used (need behaviors or `AIBehaviorID`); more defensive/aggressive modes; lute bards charging;
ranged bros not switching to melee when out of ammo until an enemy is adjacent.

## Test runs: failures that weren't mod bugs

- Engine divergences: an uncaught script error in the tactical state's update (`onProcessAI`) used to stop the
  engine's frame and the launch; since 2026-11-15 the engine logs it and goes on, as the original does. None of the
  findings depends on an engine divergence: A1, A2, A5, KB2, KB6 are plain script errors / script logic; A4 is `pow`
  of a negative base. Beyond those and KB10's popup timing, the real-mod tests found only the known garbage-collection
  timing (KB9).
- Stable RNG (2026-11-12): with the RNG following each test's seed (bbtales's default now) five tests failed; none is a
  mod bug, each test assumed something the rolls decided, and now sets it up or asserts the behaviour instead (they
  pass with and without `--no-stable-rng`, in code, engine and ui):
  1. `behaviors::unbag shield…`: `his first AI action: expected "autopilot_unbag_shield", got "ai_engage_melee"`, the
     shield still on in round 1. Which behavior scores higher first is the AI's call; now: on by his second turn, by
     the unbag behavior.
  2. `core::end of turn with AP left…`: an enemy's `Brigand Thug = ["actives.shieldwall"]` counted with the bros'; now
     the company's only. In code Wendel rolled a higher initiative than Bertel and freed himself: Bertel now acts first
     (+200 initiative), and Wendel's own `break_free` after Bertel's tries all failed (a roll) is allowed.
  3. `known_bugs::KB29 fixed…`: the hand axe never broke (4 chops, a hit breaks it only on 50+ armor); see KB29.
  4. `known_bugs::KB4…` (UI data): see KB4.
  5. `ui_page_vanilla::KB4…`: see KB4.
- Real UI page, headless Chromium (2026-11-12): `ui_page::buttons: ...` passes: the turn bar has one AI, one wait-all
  and one shield-wall button; hovering AI draws "AI Control (Q) | Give control of the party to the AI." (the bbui
  example's check). The whole suite with the page (`./bbtales.py --env ui -j 8 ../mods/autopilot/tales/tale_*.nut`, 2
  runs, identical statuses): the page logged no errors. 7 tests differed from headless, none from a mod bug:
  1. `known_bugs::A2: AI confirmed with a non-player ally…`, `legends_summons::A2 Legends…` and
     `edge::KB34 fixed: retreat while on AI…` time out, the battle ended but never left, and their launch's later
     tests are lost (its reload can't run from the stuck battle). The tests act on popups mid-animation, which the
     headless stub never shows: A2 confirms the AI popup while its fade-in still runs (`DialogScreen.hide` does
     nothing until `onScreenShown`, so `onDialogHidden` never pops the tactical menu stack); KB34's `pilot` presses
     Flee while the AI popup fades out, so the popup's `onDialogHidden` pops the flee dialog's menu stack entry and
     one entry is left for good, and `onBattleEndedDelayed` waits on it forever. A player clicking that fast would
     hit the same vanilla race; the tests should wait for `isVisible() && !isAnimating()` before acting.
  2. `behaviors::throw nets…`, `behaviors::unbag shield…`, `core::AI button: autopilot's agents play a whole
     battle` fail on an AI battle's outcome (first action, a bro killed): the page's animations take frames the stub
     didn't, so the AI's rolls fall otherwise. Run alone, `unbag shield` passes with the page.

  Since rewritten (2026-11-12): popups are answered only when `isVisible() && !isAnimating()`
  (`::APT.dialogReady`, `confirmDialog`, `cancelDialog`), Flee waits for the AI popup's fade-out, and `unbag shield`
  asserts the shield goes on by his second turn (whether he swings first is the AI's scores and the map's). With the
  stable RNG all 7 pass or fail alike in engine and ui.
- jsdom (2026-11-12): `ui_js_buttons::Autopilot's buttons in the turn bar, with their tooltips` passes: the five
  buttons (wait all, cancel, shield wall, ignore, AI) are image buttons in the bar with their icons, and hovering each
  shows the title and description `::Autopilot.Tooltips` gives it. The suite with the page
  (`./bbtales.py --env jsdom -j 8`, the files but `ui_*`, one run against a plain run right after): 9 tests changed
  status, none from a mod bug:
  1. `known_bugs::A2: AI confirmed with a non-player ally…`, `legends_summons::A2 Legends…` and `edge::KB34 fixed…`
     time out with the battle ended but never left, and their launch's later tests are lost: the popup race of the
     Chromium run above (acting on a popup mid-fade), the same here.
  2. `behaviors::unbag shield…`, `core::AI button: autopilot's agents play a whole battle` fail on an AI battle's
     outcome (the page's animations take frames, the AI's rolls fall otherwise).
  3. `stress_a::vs GoblinRaiders.` hung in round 2 (40000 frames, no script or page error) in 2 of 3 packed runs of
     `tale_stress_a.nut` with the page, the later tests lost; alone, and once packed with probes added, it passed. Not
     investigated further; not seen headless.
  4. Vanilla's turn bar logs `Cannot read properties of undefined (reading 'css'|'velocity')` at
     `turnsequencebar_module.js:996/1011` in many battles: a portrait leaves the bar while its first-slot resize
     animation runs, and the animation's end reads the removed portrait's data. Vanilla's own (no mod code on the
     stack), harmless; listed in `~/projects/bbm/bbtales/known_errors.txt`, so it doesn't fail tests.
