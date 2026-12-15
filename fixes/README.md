# Hackflow's Fixes

A collection of bug fixes and minor UI tweaks to smooth the game:

1. Show enemies immediately after game load, no need to unpause first.
2. Show how much ammo we are short of.
3. The New Campaign screen remembers its settings (difficulty, crisis) across game restarts (with MSU).
4. Esc in a popup on the character screen (unlock a perk, dismiss, rename) closes only the popup, not the screen.
5. P opens perks on the character screen, I goes back to the stash, and closes the screen from there.
6. A refused repair in a shop doesn't break the shop screen.
7. A tall tooltip moves to fit the window once its images load (with nested tooltips).
8. Sickness in the roster tooltip tells the days left, as an injury does.
9. A hook pull doesn't throw a script error.
10. Units of a faction with no settlement left despawn instead of breaking the faction's updates.
11. Nimble and Poise tell the total fatigue of armor worn (Reforged 0.9.3+ does it itself).
12. The accessory an arena collar replaced goes back on once the collar is off, the same dog, not another one.
13. Perks given to a bro as he is made are free, no perk point spent (The Shorn with Background Bonuses).
14. With "Restore equipment" on, a weapon or shield dropped in a battle and looted goes back on the bro who wore it,
    a broken shield once repaired a bit.

Cook and blacksmith speed and delayed events are fixed in separate mods for now: [Cook and Blacksmith Fix][cook] and
[Events and Ambitions Delayed Fix][events].

Russian localization included - need to install [Rosetta][] and it's dependencies.


## Compatibility

Is safe to add and remove midgame. Compatible with most other mods.


## Install

<!-- Download a zip from [NexusMods][] and put it into `data` dir. Requires [stdlib][], [Modern Hooks][ModernHooks] and [msu][]. -->

To use built-in russian translation will also need to install [Rosetta][] and the translation of the game itself, i.e.data_014 and fonts. Once this is done the mod will switch to Russian automatically.


## More ...

...


[NexusMods]: https://www.nexusmods.com/battlebrothers/mods/...
[cook]: https://www.nexusmods.com/battlebrothers/mods/668
[events]: https://www.nexusmods.com/battlebrothers/mods/666
[ModernHooks]: https://www.nexusmods.com/battlebrothers/mods/685
[modhooks]: https://www.nexusmods.com/battlebrothers/mods/42
[stdlib]: https://www.nexusmods.com/battlebrothers/mods/676
[Rosetta]: https://www.nexusmods.com/battlebrothers/mods/802
