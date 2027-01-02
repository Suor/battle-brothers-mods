# Vanilla bugs

Bugs of the game itself (1.5.2) found while testing mods: what a mod must work around, or what makes a mod's bug
show. Paths are under `~/projects/bbm/base/data_001/scripts/`.

## V1. Food bought in a market records a day of freshness less than was paid — ~1% of purchases

- The shop's buy (`ui/screens/world/modules/world_town_screen/town_shop_dialog_module.nut:386-389`, `onSwapItem`)
  charges `getBuyPrice()` with full freshness (market food has `BestBefore = 0`, `items/supplies/food_item.nut:84-87`),
  then `Stash.add` → `onAddedToStash("player")` sets `BestBefore = now + GoodForDays * 105` (`food_item.nut:179`),
  then `BoughtAtPrice = getBuyPrice()` (`:186`).
- `getSpoilInDays()` is integer `Math.max(1, (BestBefore - now) / SecondsPerDay)` (`:81`) on f32: at some times
  `now + 1260` rounds down, 11.9999981 days truncate to 11, and the value drops by a day's share (ham: 149 paid,
  136 recorded at `Time.setVirtualTime(2919.301)`). About 20 of 2056 times sampled over 0–200000 s.
- Shows as: the item tooltip's "bought for"; any mod reading `getBuyPrice()` after the purchase.
- Worked around: Fun Facts (`fun_facts/fun_facts/buys.nut`, the price taken before `onAddedToStash`); test
  `fun_facts/tales/tale_economy.nut`, "buying supplies in a marketplace".

## V2. An arena fight taints the global location template for the session

- `contracts/contracts/arena_contract.nut:557-560` does `p.LocationTemplate = clone ::Const.Tactical.LocationTemplate`
  then sets `Template[0] = "tactical.arena_floor"`: `clone` is shallow, so the global's `Template` array gets the
  arena floor. Every location created afterwards without its own `Template[0]` fights on the arena floor.
  `defend_holy_site_contract.nut:323-330` does the same with `tactical.southern_ruins`.
- Vanilla's own victims: the locations that leave `Template[0]` at the global's default, all of `legendary/` and
  `abandoned_fortress`, `battlefield`, `undead_monolith` (Darxo's repro: the Black Monolith).
- Shows as: C&A CA-KB3 (`camps_and_artifacts/tales/BUGS.md`), and in vanilla `abandoned_fortress`,
  `battlefield`, `undead_monolith`.

## V3. Unguarded division in the AI's fatigue score — latent

- `ai/tactical/behavior.nut`, `getFatigueScoreMult`: `fatigue / (max - current)` divides by zero at full fatigue.
  Vanilla's `getFatigueMax()` is a float (NaN, score 0, no error); a mod making it an integer turns it into a crash.
- Shows as: Autopilot KB31 with Hardened (`../autopilot/tales/BUGS.md`).

## V4. Esc in a character screen popup closes the whole screen

- A popup's Cancel binds Esc on `keyup` (`ui/controls/popup_dialog.js:294-310`, path under `data_001/`); its callback
  reports the popup gone (`notifyBackendPopupDialogIsVisible(false)`, e.g. the perk unlock popup,
  `ui/screens/character/modules/character_screen_right_panel/character_screen_perks_module.js:302-306`) before the
  game handles the same Esc: `states/world_state.nut:3358-3362` → `toggleCharacterScreen`, whose menu stack guard
  (`isAnimating()`, `ui/screens/character/character_screen.nut:19-22`) no longer sees the popup.
- Shows as: Esc in the perk unlock, dismiss or rename popup, or in Random Perk's cards, closes the character screen too.
- Fixed: Hackflow's Fixes (`fixes/ui/mods/fixes/character_screen.js`, the popup's end reported 200 ms later); test
  `fixes/tales/tale_ui_popup.nut`.

## V5. Locked bag slots count as empty — a weapon swap loses an item

- `items/item_container.nut:274-287`, `getNumberOfEmptySlots` counts all 4 bag slots (`config/character.nut:452-460`),
  locked ones too; `hasEmptySlot` (`:289`) and `addToBag` respect `UnlockedBagSlots`.
- `ai/tactical/behaviors/ai_switchto_melee.nut:242` (`ai_switchto_ranged.nut:230` alike): drawing a two-hander from
  a full bag with a shield on, the check passes, the shield takes the freed slot and `addToBag(oldWeapon)` (`:257`)
  fails: the old weapon is gone. `ui/screens/character/character_screen.nut:1287` makes the same check.
- Shows as: Autopilot KB37 (`../autopilot/tales/BUGS.md`), enemies lose the weapon too.
- Fixed: Autopilot New (`../autopilot/autopilot/fixes.nut`, only unlocked slots counted); test
  `../autopilot/tales/tale_bag_swap.nut`, KB37.

## V6. A page polling a closed localhost port drops the battlefield's sounds — engine, seen under Proton

- The UI page XHR-ing `http://127.0.0.1:<closed port>` every 0.5 s: sounds `Sound.play` places on the battlefield
  (shots, hits, steps; the call with a position) are lost or come late in a burst, `Sound.play` without one and the
  music play. `Sound.update()` lets the stuck ones out for a moment. The scripts ask for every sound as usual.
- Seen on x1 (Proton Experimental, PipeWire 1.6.8), 2026-12-07: gone with the polling stopped, back with it on, gone
  again with it backing off to 10 s. A request every 1 s that the server answers did no harm.
- Hit: Live Console (`live_console/ui/mods/live_console.js`), worked around by that back-off.

## V7. A refused repair in a shop throws in the page

- `ui/screens/world/modules/world_town_screen/town_shop_dialog_module.nut:121`, `onRepairItem` returns `null` when
  the shop offers no repair, the item is whole or there's not enough money; `world_town_screen_shop_dialog_module.js:995`
  reads `_result.Item` without a check.
- Shows as: `TypeError: null is not an object (evaluating '_result.Item')` in log.html, nothing else, the repair
  just doesn't happen. Seen on x1, 2026-12-09.
- Worked around in Fixes: the page skips a null repair result.

## V8. Hook's pull callback takes two arguments, `scheduleEvent` passes one

- `skills/actives/hook.nut:198` hands `onHookingComplete( _entity, _tag )` (`:211`) to `handleInvoluntaryMovement` as
  the movement callback, which goes to `Time.scheduleEvent` (`states/tactical_state.nut:1109`); a scheduled callback
  gets only the tag, as `onFollow( _tag )` of `line_breaker.nut` and `fling_back_skill.nut` expect.
- Shows as: `Script Error: wrong number of parameters` after a successful hook pull, the hooker isn't marked dirty.
  Under Reforged the stack ends in `wrapper -> mod_reforged/hooks/experimental_modules/onAnySkillExecutedFully.nut : 198`.
  Seen at ad's game, 2026-12-09, an AI hooker (`ai_defend_knock_back`) — caught by a `scheduleEvent` arity trap.
- Hit: Reforged 0.9.2's net pull and swordmaster kick, which 0.9.3 moved to `teleport` (commit 09053c0d).
  Worked around in Fixes: `onHookingComplete` takes the lone tag too.

## V9. The camera doesn't wait to show an AI action's target, nor its actor with AlwaysFocusCamera off

- `ai/tactical/agent.nut:185-196`, `isReady`: the camera counts as ready when it's centered on the actor, or with
  AlwaysFocusCamera ("Always Focus AI Movement" in the options) off when the actor is inside the screen; the target
  is never checked. A camera not ready but standing still lets the action go anyway (`:190`), and only `think`
  (`:221`) moves it to the actor, with the setting on.
- Shows as: zoomed in, AI shots and blows land off-screen, with the setting off the actor acts off-screen too.
  Seen on x1, 2026-12-14 (zoom 0.77): 7 of 10 caught cases had the target off-screen.
- Worked around: Hackflow's Fixes (`fixes/fixes/camera_focus.nut`): the camera moves only as far as it takes to show
  the actor and the target, the action waits for it. No test.

## V10. A faction left with only unique locations throws each update — not reproduced

- `factions/faction.nut:680` sends a unit with no orders home: `home = getNearestSettlement(u.getTile())`, then
  `home.getTile()`. `getNearestSettlement` (`:563`) skips `LocationType.Unique`, so when every settlement the faction
  has left is unique it returns null and `update()` throws while `m.Settlements` is not empty.
- Shows as: a script error from `faction.update` (the reason a fix exists; the error itself not seen in a log here).
- Worked around: Hackflow's Fixes (`fixes/fixes/despawn_homeless.nut`): such a unit is despawned. No test.

## V11. Greenskin and bandit defence contracts throw when one of their two enemy factions has no camps left

- The offer wants a camp of either faction near, the contract then takes the nearest camp of both and reads its tile:
  `contracts/contracts/marauding_greenskins_contract.nut:46-49` (`start()`, orcs and goblins),
  `defend_settlement_bandits_contract.nut:62-65` (the offer's `end()`, bandits and undead),
  `free_greenskin_prisoners_contract.nut:360-364`, `:471-475`, `:688-689` (screens' options).
  `faction.getNearestSettlement()` and `contract.getNearestLocationTo()` give null for a faction without camps.
- Shows as: "the index 'getTile' does not exist" opening such a contract, once the player has razed every camp
  of one faction.
- Fixed: fixes (`fixes/fixes/no_camps.nut`, the campless faction's camp is at the map's far corner); test
  `fixes/tales/tale_no_camps.nut`. Legends fixes it in its hooks on these contracts.

## V12. A reach-2 melee AI stands behind a fleeing ally instead of engaging

- `ai/tactical/behaviors/ai_engage_melee.nut:203-230`: not engaged and with no target, a reach-2 unit gathers the
  free tiles next to reach-1 allies and goes there, fleeing allies included; with that list non-empty it never heads
  for the enemy (`:352`). `:290`, `:720` count a fleeing ally as cover too, and `:85` waits for his turn.
- Shows as: a polearm or banner bro idles behind a routed ally far from the fight, turn after turn. Seen on x1,
  2026-12-15, an autopiloted bannerman (Reforged).
- Fixed: Autopilot (`../autopilot/autopilot/better_behavior.nut`, a fleeing ally reads as reach 2 while the engage is
  evaluated); test `../autopilot/tales/tale_fleeing_front.nut`.

## V13. A bro who dies of his own Wait is added to the turn bar twice

- `ui/screens/tactical/modules/turn_sequence_bar/turn_sequence_bar.nut:488-494`, `initNextTurnBecauseOfWait`: removes
  the waiter from the page, moves him to the end of `CurrentEntities`, then `activeEntity.wait()` runs
  `skills.onWaitTurn` (`skills/effects/bleeding_effect.nut:89`). If that kills him, `removeEntity` (`:243-302`)
  drops him from both lists, and `:493-494` then add `CurrentEntities`' last entry, already on the bar, to the page.
- Shows as: the page's "Entity (…) is about to get removed. Be patient!" and "Failed to add entity … already added"
  errors on a human Wait with lethal bleeding; the battle goes on.
- Worse in Autopilot before its fix: Verbose AI made an idle bro wait as a non-player one, his death skipped
  `World.getPlayerRoster().remove` (`entity/tactical/actor.nut:3511-3521`), the game kept the corpse on the map and
  the turn bar, and the battle hung on "Failed to query entity data" when his slot came up; test
  `../autopilot/tales/tale_edge.nut`, "verbose AI: a bro bleeding to death while idle …".
- Such a dead bro left on the roster: `world_state.onCombatFinished` runs his `player.onCombatFinished`
  (`entity/tactical/player.nut:778-801`), which sets him alive and errors on his items (no actor), and a save counts him
  but writes no record of his native entity `die()` destroyed (`entity/tactical/actor.nut:3565`): the game can't load
  it, as after a `die()` of a live bro on the world map, while unhooking a bro's items alone saves fine. No Squirrel call
  tells a destroyed entity; kill() unhooks the items in the same branch as `die()`, the items' actor a `WeakTableRef`
  to null that compares `!= null`. Autopilot drops him by it at the battle's end and before a save
  (`../autopilot/autopilot/hooks/world_state.nut`); test `../autopilot/tales/tale_dead_bro.nut`.

## V14. A bow or crossbow AI picks its target without the target's value: taunt doesn't pull a shooter

- `ai/tactical/behaviors/ai_attack_bow.nut:126-244`, `selectBestTargetAndSkill`: the target's value, the taunter's
  ×1000 from `behavior.nut:335` included, goes into each skill's `s.Score` (`:182`), while targets are compared by
  `score` (`:160`, `:238`), which only gets bystanders and danger. With no bystanders, the first target in range wins.
  `s.Score` counts only in the behavior's own score (`:290`). Reforged keeps it.
- Shows as: a taunted marksman shoots a bro other than the taunter; test `../autopilot/tales/tale_taunt.nut`,
  "taunt: a ranged foe shooting at a weaker ally".
- Fixed by Hardened, which rewrites the function, and by Autopilot New: it scores the targets one by one, for enemies
  under its "Fix enemy AI bugs" setting.

## V15. A mortar shell lands wherever the camera happens to look

- `ai/tactical/behaviors/ai_mortar.nut:75-82`, `onExecute`: the turn the shell lands it calls `updateImpact` at once,
  with no camera move; `ai_lightning_storm.nut:49-62` first shows its target through `adjustCameraToDestination` and
  acts on the next execute.
- Shows as: the shell whistles down and hits off-screen, or the camera reaches it only by moving on to the next actor.
  Seen on x1, 2026-12-18.
- Worked around: Hackflow's Fixes (`fixes/fixes/camera_focus.nut`): the camera shows the impact first, the shell
  waits for it; test `fixes/tales/tale_camera_focus.nut`.

## V16. A bro with a dog who dies ending his turn or waiting hangs the battle

- `ui/screens/tactical/modules/turn_sequence_bar/turn_sequence_bar.nut:430-433`, `initNextTurn`:
  locks the bar, runs the active bro's `onTurnEnd()`, then drops `CurrentEntities[0]`, taken for
  him. If bleeding kills him there, `removeEntity` (`:271-274`) stamps `LastCurrentRemoveTime` and
  leaves him in place, as the bar is locked; his collar then spawns the dog
  (`entity/tactical/actor.nut:3574`), and `insertEntity` (`:198`) puts it at 0 by that stamp. So the
  dog is dropped and the dead bro stays first.
- `:490-491`, `initNextTurnBecauseOfWait`: a bro bleeding out as he waits is out of the first slot
  already, with no stamp, so the dog goes in at 1. The page starts the dog's turn, while the
  scripts take the next one for active, whose turn hasn't started: a foe there never ends it.
- Shows as: "… is unconscious" or "has died", the dog spawned, "Turn started for <the dog>", then
  nothing and no error: on a turn's end `onEntityEnteredFirstSlotFully` (`:1037-1050`) doesn't
  find the dog in `CurrentEntities`, so never unlocks the bar. The menu still works.
- Legends since 20.0.5 replaces `insertEntity` against dog freezes, with 0 for an owner whose turn
  isn't started; `onTurnEnd` clears that flag first (`actor.nut:1358`), so this case hangs all the
  same (seen on 20.0.10). On a wait it doesn't hang.
- Worked around: Autopilot (`../autopilot/autopilot/fixes.nut`): the dog is next in the queue
  as in the page; test `../autopilot/tales/tale_dog_owner_dies.nut`. Without it the
  game hangs on a turn's end with and without Reforged, Legends 19 and 20, on a wait seen with
  Reforged and Legends 19. Without mods: `bbtales/tales/tale_dog_owner_dies.nut`.

## V17. Contracts keep a party where its ID belongs, and forget it at once

- Eight contracts do `UnitsSpawned.push(party)` instead of `party.getID()`: `contracts/contracts/`
  `confront_warlord_contract.nut:359`, `raid_caravan_contract.nut:145`,
  `root_out_undead_contract.nut:428`, `find_artifact_contract.nut:568`,
  `barbarian_king_contract.nut:498`, `slave_uprising_contract.nut:367,568`,
  `free_greenskin_prisoners_contract.nut:380`, `decisive_battle_contract.nut:861,1252`.
  Legends' own versions of some do the same.
- `World.getEntityByID(party)` is null, so the contract's next `updateSpawnedUnits`
  (`contracts/contract.nut:890`) drops the party as one that is gone. A save made before that writes
  0 for it (`:1685`) and loads fine.
- Shows as: `clearSpawnedUnits` (`:916`) at the contract's end doesn't free that party of its orders
  or make it attackable by others again.
- modern-bb-engine raised at both, and such a save didn't load: fixed in our fork.
  Test `bbtales/tales/tale_party_as_id.nut`.
- Worked around: Fixes (`fixes/fixes/contract_parties.nut`), test `fixes/tales/tale_contract_parties.nut`.

## V18. A zombie dying with no room for its corpse throws instead of rising

- `entity/tactical/enemies/zombie.nut:394-412`, `generateCorpse`: schedules `resurrect` before
  looking at `_tile`, which `findTileToSpawnCorpse` (`entity/tactical/actor.nut:3274-3344`) leaves
  null when the zombie's tile has a corpse, the tiles around are taken, have corpses or are too
  high, and the killer's isn't free next to it. `corpse.Tile` stays null, and in 1-2 rounds
  `resurrect` (`tactical_entity_manager.nut:917`) reads its `IsCorpseSpawned`.
  `human.nut:415-432` has the same roll inside its `_tile != null`.
- Shows as: "the index 'IsCorpseSpawned' does not exist" in `resurrect` in a fight crowded with
  corpses. That zombie doesn't rise, the battle and other scheduled events go on.
- Reforged's `rf_zombie_orc.nut:329-347` copies it.
- Not worked around; test `bbtales/tales/tale_corpse_no_room.nut`, same in the game and in
  modern-bb-engine.

## V19. A melee AI that waits next to where its walk ends hangs the battle

- `ai/tactical/behaviors/ai_engage_melee.nut:893-900`: a careful unit (Adrenaline or initiative 125+)
  that may still wait and whose AP end a tile short of the goal clips its walk by one more tile, to
  walk there and wait. When that End is next to its own tile, reached by a detour of 2+ steps (too
  steep to step straight), the clip distance is 0 and the path is gone. `getCostForPath` then logs
  "called with no path calculated" and gives 0 for `First`, `End` and `LastBeforeEnd`, and `:915`
  reads a tile of it.
- `ai/tactical/behavior.nut:77` keeps the generator the error has killed in `m.Thread` and resumes it
  every frame. Any error in a threaded behavior's `onEvaluate` hangs the same way.
- Shows as: "the index 'hasNextTile' does not exist" in `querySpearwallValueForTile` ('Properties' in
  `hasNegativeTileEffect` if the AI ignores spearwalls), then "resuming dead generator" for good,
  the turn never ends. With Autopilot a foe's is "the index 'IsEmpty' does not exist" in
  `ai_engage_melee`, his turn goes on.
- Legends skips such a goal in its own `ai_engage_melee` ("Illegal path after clipping" in the log).
- Worked around: Autopilot, one under it waits, then walks (`../autopilot/autopilot/engage_melee.nut`),
  so does a foe, but the error is still logged once (`fixes.nut`); test `../autopilot/tales/tale_engage_own_tile.nut`. Without mods:
  `bbtales/tales/tale_engage_own_tile.nut`, same in the game and in modern-bb-engine.

## V20. Quitting with the character screen open raises an error — harmless

- `states/world_state.nut`, `onDestroyUI` destroys the menu stack, which runs what closes each
  screen. That of the character screen (`:2708`) calls `World.Assets.refillAmmo()`, when
  `World.Assets` is gone already.
- Shows as: "the index 'refillAmmo' does not exist" at the very end of the log. Seen in the game
  with Reforged, the code is vanilla's.

## V21. One under Iron Will gets no new injuries, though its text says he does

- The effect promises that injuries "suffered, old or new" are felt once the combat ends
  (`skills/effects/iron_will_effect.nut:19`), an injury's tooltip says the same
  (`skills/injury/injury.nut:114-130`). It sets `IsAffectedByInjuries = false` (`:70`), which the
  injuries look at to do nothing, but `entity/tactical/actor.nut:1679` deals none at all to such a
  one: the flag also marks the undead and beasts who can't be injured.
- Shows as: a potion that protects from injuries for the whole battle. Reforged's adrenaline and
  any mod's effect setting the flag do the same.
- Worked around: Proper Bard, for its battle frenzy only (`bard/bard/hooks.nut`), test
  `bard/tales/tale_core.nut`, "a frenzy: injuries are suffered, felt only once it's over".

## V22. One killed while flying crashes the game

- Knocked back, hurled or teleported units are moved by `Tactical.getNavigator()`. One killed before
  he lands leaves it moving nobody: the game dies with an access violation in `Tactical.update()`
  some frames later.
- Shows as: a crash to desktop with no error in the log. Vanilla's own skills hurt a unit from the
  navigator's callback, once he has landed, so it takes a mod to hit this.
- Worked around: nothing of ours kills in flight, our tests did. Ask
  `Tactical.getNavigator().isTravelling(entity)` first. modern-bb-engine goes on with the battle, W7
  in its `docs/vanilla_weirdness.md`.

## V23. One who waits right after a kill takes away the next one's turn

- A death lets one more man into the page's turn bar (`removeEntity`,
  `ui/screens/tactical/modules/turn_sequence_bar/turn_sequence_bar.nut:283-296`), `addEntity`
  there selects the first man anew, and 0.4 s later reports him by
  `onEntityEnteredFirstSlotFully`. That unlocks the bar for anyone still in the queue
  (`:1037-1050`), so for one who has waited since too. The next one, not started yet, is active
  then, and his AI agent still holds `IsFinished` of the last round: his turn ends at once.
- Shows as: a man or a foe skips his turn with all his action points. A player hardly waits that
  fast, foes do and so do bros under autopilot: seen in 3 of 4 big battles under Reforged.
- Worked around: Autopilot (`../autopilot/autopilot/fixes.nut`): the late report of one who waits
  unlocks nothing; test `../autopilot/tales/tale_lost_turn.nut`, `--env ui` or `game`: without the
  page the turns aren't lost.

## V24. Strike Down raises an error when the target shakes the stun off

- `strike_down_skill.onUse` (`skills/actives/strike_down_skill.nut:99-109`) adds the stun, then sets
  its turns. One resistant to statuses may shake it off as it is added, `stunned_effect.onAdded`
  (`skills/effects/stunned_effect.nut:61-74`), and it's out of its container by then. `setTurns`
  (`:29`) checks `getContainer() != null`, but that is a weak reference to nothing, not null.
- Shows as: "the index 'getActor' does not exist" in the log, the stun is shaken off as it should
  be. Seen in a battle under Reforged, happens without mods as well. The blow is left unfinished:
  AI strikes the same one again, as long as it has AP, with no new choice. No turn is lost, no
  hang. Legends has a check of its own.
- Worked around: Autopilot (`../autopilot/autopilot/fixes.nut`), test
  `../autopilot/tales/tale_strike_down.nut`.

## V25. A path is counted without the fatigue multiplier, an archer too tired for it hangs

- `actor.getFatigueCosts` and `getLevelFatigueCost` (`entity/tactical/actor.nut:334-354`) leave out
  `FatigueEffectMult`, `onMovementStep` (`:2535`) applies it. `getCostForPath` then promises a step
  the unit can't make. `ai_engage_ranged` (`ai/tactical/behaviors/ai_engage_ranged.nut:393-411`)
  with all foes far off chooses such a path, `travel` refuses it, and it's chosen again for good.
- Needs a multiplier above 1, vanilla has only 1 and 0. Reforged's Heat Stroke makes it 1.25, Worn
  Down and Grieving Malaise raise it too. Seen under Reforged, in the engine and in the game; with
  the multiplier forced the same archer doesn't hang in vanilla and Legends.
- Shows as: the turn of a tired archer never ends, "No good tile in range" repeats in the log.
- Worked around: Autopilot (`../autopilot/autopilot/fixes.nut`), test
  `../autopilot/tales/tale_walk_fatigue.nut`.

## V26. One rising from the dead isn't known to AI, and others act before he is up

- `actor.riseFromGround` (`entity/tactical/actor.nut:699-712`) makes him no target for the second he
  rises. `strategy.compileKnownOpponents` (`ai/tactical/strategy.nut:540`) skips such ones and runs
  as a turn starts, so whose turn begins within that second doesn't know him till the next one. The
  first of a round starts his turn before the dead of that round have come at all.
- As a round starts the game shows each rise and waits (`tactical_entity_manager.nut:924`), but AI
  may begin to think with the last ones still to come, if the camera is slow. A necromancer raises
  with no camera and no wait (`skills/actives/raise_undead.nut:63`,
  `raise_all_undead_skill.nut:60`), a schrat's saplings come so too: the player and foes hidden from
  him act at once, others look around for 0.9 s first.
- Off the screen a rise ends only when the camera gets there, `onRender` ends it: he can't be
  attacked till then.
- Shows as: one whose turn begins then doesn't go for the raised that turn.
- Fixed: Autopilot New (`../autopilot/autopilot/fixes.nut`), test `../autopilot/tales/tale_raised.nut`.

## V27. A legendary place with no room for it leaves the world without camps

- `factions/actions/build_unique_locations_action.nut:150-640` builds one place a run, the next only
  once the previous one is built: a chain of `else if`. Its score is 10000 (`onUpdate`) against 2
  of a camp. When the Sunken Library (`:484`: desert, 18 tiles off towns, 15 off any other place)
  finds no tile, the action is run again in all 2000 cycles of `faction_manager.runSimulation`.
- Bandits, goblins, orcs, undead and zombies have it in their decks, so they get no camps, and the
  places after the library, the three holy sites and the golems', are missing too. Camps of other
  factions, laid in the same cycles, take the desert meanwhile.
- Shows as: a new campaign starts long (51 s more in the game) in a world with 0-1 camps of these
  factions. Seen with the user's mods on the map of WSXQAZCDEV, by 5 of 24 draws for the camps, with
  and without Fixes; none of 24 on that map without mods.
- Fixed: Fixes (`fixes/fixes/legendary_places.nut`), test
  `fixes/tales/tale_legendary_places.nut`. Legends places them by its own function.

## V28. A path to within a few tiles of a mate never ends when the way leads through him

- `navigator.findPath(from, to, settings, within)` is native. It keeps the goal it found in the
  node of the tile `to` itself, even when it stops short of it, and it may pass a tile an ally
  stands on. One beside that ally, with no cheaper way around, goes through `to`: its node becomes
  its own parent, and the path is put together for good, taking memory all the while.
- Shows as: the game freezes, then may die of `std::bad_alloc`, its log ends with nothing said.
  modern-bb-engine cuts such a path at the number of tiles of the map.
- The game's own AI mostly asks from farther off than `within`, or for a foe, whom one can't pass.
- Worked around: Autopilot New (`walkCost` in `../autopilot/autopilot/helpers.nut`), test
  `../autopilot/tales/tale_walk_beside.nut`.

## V29. The last aimed shot of a worn out bow, or stone of a sling, is lost

- `weapon.lowerCondition` (`items/weapons/weapon.nut:554`) drops a broken weapon 300 ms after the
  shot has been paid for. An aimed arrow leaves the bow 1000 ms after that
  (`skills/actives/aimed_shot.nut:41`), a stone the sling 500 (`sling_stone_skill.nut:44`): their
  skill has no container by then, `onPerformAttack` throws. A quick shot is out in 100 ms.
- Shows as: "the index 'setBusy' does not exist" in `onPerformAttack`, the arrow and AP are spent,
  nobody is shot at. The man's skills stay busy till the end of the battle: his turn doesn't end by
  itself when he is out of AP.
- Only the player's men wear their weapons out by shooting.
- Not worked around; test `bbtales/tales/tale_bow_breaks_shooting.nut`, same in the game and in
  modern-bb-engine.
