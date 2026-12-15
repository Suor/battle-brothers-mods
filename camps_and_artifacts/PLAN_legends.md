# C&A under Legends: unloadable saves and camp-loot attachments

## User requests

- "What about this? I.e. bricking Legends savegames" (on Breaky, Legends Discord 2026-12-15: "the armor is strictly
  incompatible and has a high chance of bricking your game … maybe it's time to hook named items and change the logic
  a bit")
- "try with tales"
- "what do they use instead?" (on dropping vanilla armor attachments from loot under Legends)
- "save this as plan file"

## Facts

1. Artifact body armors and helmets are vanilla `armor` / `helmet`, not Legends' layered `legend_armor` /
   `legend_helmet`: `tales/tale_legends_bugs_ca.nut` CA-KB16 fails on Legends 19.4.23 and 20.0.0.
2. Legends' cultist perks read `item.m.Upgrades` of the worn item in `onAfterUpdate`, no check for layered armor:
   - 19.4.23: `perk_legend_specialist_cult_hood.nut:16` (head), `perk_legend_specialist_cult_armor.nut:63` (body);
   - 20.0.0: `perk_legend_dedication.nut:16` (head), `perk_legend_penance.nut:54` (body).
3. The error leaves the bro's `skill_container.m.IsUpdating` true: vanilla `update()` resets it only at its end
   (`base/scripts-base/skills/skill_container.nut:433-455`), so his skills stop updating, a trait added later never lands.
4. A save with such a bro doesn't load: the error rises from `skill_container.onDeserialize` out of
   `world_state.loadCampaign`. Code env: exception; engine: the load never ends; the game (`--env game`, Legends
   20.0.0): "Class/Structure with key … is not registered", "the save is probably corrupt". Test: CA-KB18, same tale;
   write-up in `tales/KNOWN_BUGS.md` #18, `tales/FOUND_BUGS.md`.
5. Not tested: a bro without those perks wearing artifacts across a save; `perk_legend_small_target.nut:88-105`
   (with Fashionable) also calls `getUpgrade()` on the worn body/head item.
6. The 8 vanilla `armor_upgrades/*` C&A camps drop (e.g. `bandit_usurper_location.nut:81-88`) throw
   `the index '-1' does not exist` in `legend_armor.setUpgrade` (`legends/scripts/items/legend_armor/legend_armor.nut:444`)
   when used on layered armor: CA-KB16.
7. Legends has a same-named layered counterpart for each of those 8, `scripts/items/legend_armor/armor_upgrades/
   legend_<name>_upgrade` (checked in the current `legends/` checkout, not in the pinned 19.4.23 / 20.0.0). Legends
   swaps them in by hand where vanilla gives one, e.g. `mod_legends/hooks/events/events/dlc2/lucky_finds_something_event.nut:46,60`;
   no automatic swap on `::new()` found.
8. The armor/helmet code to change lives mostly in two base classes, `artifact_armor` and `artifact_helmet`; the 18
   concrete items only set data (dedup since `20d6b6c`, 2023-12-04). "50 copy pastes" is stale.

## Goals

1. A Legends save with artifact armor or helmet on any bro loads.
2. Camp-loot armor attachments are usable under Legends.

## Decisions

1. Attachments: under Legends, camps drop `legend_armor/armor_upgrades/legend_<name>_upgrade` instead of
   `armor_upgrades/<name>_upgrade`, not drop nothing (Facts 6, 7).

## Stages

1. Attachments swap under Legends. Check: CA-KB16 attachments test passes on Legends 19.4.23 and 20.0.0 with the
   legend paths; vanilla and Reforged tales still pass.
2. Artifact armor/helmets under Legends, per Q1. Check: CA-KB18 passes on both Legends versions, including the
   save/load, and once in `--env game`; CA-KB16 armor test passes or is rewritten to match the chosen approach.
3. Saves with already-dropped vanilla artifacts under Legends, per Q2. Check: a save made by the current release
   with a cultist bro in artifacts loads after the fix (a `// stages:` tale, old → dev).

## Open questions

- Q1. How artifact armor becomes safe under Legends: make artifacts layered (Breaky's "hook named items": base them
  on Legends' named layered items), or only stop the crash (make C&A artifacts look layered to those perks), or stop
  dropping artifact armor/helmets under Legends.
- Q2. Existing saves: do already-dropped vanilla artifacts need converting on load, or is "unequip before updating"
  enough? A save already unloadable (Fact 4) may only be saved by C&A handling it during load.
