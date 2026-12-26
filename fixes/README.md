# Hackflow's Fixes

A collection of bug fixes and minor UI tweaks to smooth the game.

Fixed bugs:

1. Show enemies right after loading a game, without unpausing first.
2. Perk points lost on starting perks (helps with any mod giving starting perks).
3. Tall tooltip over bottom (with Nested Tooltips).
4. Do not error out when roaming group has nowhere to return to.
5. Do not error out on hook pull.
6. Do not error out when a shop refuses a repair.

Fixed annoyances:

1. Put back dropped weapons and shields after battle if "Restore equipment" is on. A broken shield goes back on once repaired a bit, or the same one from the stash is taken: in the company colors if it was, a named one is never replaced.
2. Put back the accessory an arena collar replaced once the collar is off: the same dog, not another one.
3. Esc in a character screen popup (level up or rename) closes only the popup.
4. Remember New Campaign settings (difficulty, crisis) across game restarts (with MSU).

Improvements:

1. Show how much ammo needed when at 0 ans still need to resuply bros.
2. Show the total armor fatigue in Nimble and Poise tooltips.
3. Show the days left of sickness in the roster tooltip, as for injuries.
4. P opens perks on the character screen, I goes back to the stash and closes the screen from there.

Cook and blacksmith speed and delayed events are fixed in separate mods: [Cook and Blacksmith Fix][cook] and
[Events and Ambitions Delayed Fix][events].


## Compatibility

Is safe to add and remove midgame. Compatible with most other mods.


## Install

Download a zip from [NexusMods][] and put it into the `data` dir. Requires [Modern Hooks][ModernHooks]; with [MSU][] the
New Campaign screen also remembers its settings.

To use the built-in Russian translation also install [Rosetta][] and the Russian translation of the game itself
(data_014 and fonts). Once that is done the mod switches to Russian automatically.


## More ...

...


[NexusMods]: https://www.nexusmods.com/battlebrothers/mods/...
[cook]: https://www.nexusmods.com/battlebrothers/mods/668
[events]: https://www.nexusmods.com/battlebrothers/mods/666
[ModernHooks]: https://www.nexusmods.com/battlebrothers/mods/685
[MSU]: https://www.nexusmods.com/battlebrothers/mods/479
[Rosetta]: https://www.nexusmods.com/battlebrothers/mods/802
