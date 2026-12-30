# Hackflow's Fixes

A collection of bug fixes and minor UI tweaks to smooth the game.

Fixed annoyances:

1. Put back dropped weapons and shields after battle if "Restore equipment" is on. A broken shield
   goes back on once repaired a bit, or the same one from the stash is taken: in the company colors
   if it was, a named one is never replaced.
2. Put back the accessory an arena collar replaced once the collar is off: the same dog, not another
   one.
3. The camera shows both who acts and his target on others' turns, moves only as far as needed for
   that and waits for it. Shows where a mortar shell lands too.
4. +, - and the mouse wheel work in battle on others' turns too. The first two change the camera
   level, as the tooltips always promised.
5. Shift centers the camera only when tapped alone, not in a combo, e.g. for a screenshot.
6. The mouse wheel scrolls skills, texts, the combat log and lists in town by rows, not by pages or
   to their very end.
7. A tooltip hides as the list under it scrolls. Tooltips do not cover the rows in a level up.
8. Esc in a character screen popup (level up or rename) closes only the popup.
9. Esc cancels dialogs in battle: retreat, end round, quit.
10. Remember New Campaign settings (difficulty, crisis) across game restarts (with MSU).

Improvements:

1. Show how much ammo needed when at 0 and still need to resupply bros.
2. Show the total armor fatigue in Nimble and Poise tooltips.
3. Show the days left of sickness in the roster tooltip, as for injuries.
4. Show bros' tooltips in a temple, training hall and barber, as in the roster.
5. Show an icon over the one taunted, right after the one over the taunter.
6. P opens perks on the character screen, I goes back to the stash and closes the screen from there.
7. L expands the combat log and folds it back, both are much faster now.
8. Space picks the only option of an event and goes through the battle results, but never leaves
   loot behind.

Fixed bugs:

1. Show enemies right after loading a game, without unpausing first.
2. Perk points lost on starting perks (helps with any mod giving starting perks).
3. No crash on contracts against greenskins and brigands when orcs, goblins or undead have no camps
   left.
4. No battle hanging on an enemy left with only an off-hand axe (with Legends).
5. Contracts let go of the parties they spawned once they end.
6. Tall tooltip over bottom (with Nested Tooltips).
7. A bro who leaves in an event keeps the tooltip on his name (with Reforged).
8. Do not error out when roaming group has nowhere to return to.
9. Do not error out on hook pull.
10. Do not error out when a shop refuses a repair or an item is sold while dragged.

Cook and blacksmith speed and delayed events are fixed in separate mods:
[Cook and Blacksmith Fix][cook] and [Events and Ambitions Delayed Fix][events].


## Compatibility

Is safe to add and remove midgame. Compatible with most other mods.


## Install

Download a zip from [NexusMods][] and put it into the `data` dir. Requires
[Modern Hooks][ModernHooks]; with [MSU][] the New Campaign screen also remembers its settings.

To use the built-in Russian translation also install [Rosetta][] and the Russian translation of the
game itself (data_014 and fonts). Once that is done the mod switches to Russian automatically.


[NexusMods]: https://www.nexusmods.com/battlebrothers/mods/1397
[cook]: https://www.nexusmods.com/battlebrothers/mods/668
[events]: https://www.nexusmods.com/battlebrothers/mods/666
[ModernHooks]: https://www.nexusmods.com/battlebrothers/mods/685
[MSU]: https://www.nexusmods.com/battlebrothers/mods/479
[Rosetta]: https://www.nexusmods.com/battlebrothers/mods/802
