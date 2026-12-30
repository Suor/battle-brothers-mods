# Autopilot New

*This mods stems from Autopilot by AdamMil01 but came a long way since then.*

This mod adds some automation and quality-of-life improvements to battles: fast item switching, auto-passing, auto-shieldwalling, ignoring bros and AI control. Also automatically uses some skills at the end of your turn - reload, break free, wake up ally, bandage and recover when it makes sense.


## Install

Download a zip from [NexusMods][] and put it into `data` dir. Requires [stdlib][], [Modern Hooks][ModernHooks] and [msu][].


## Configuration

Press Esc -> Mod Options -> Autopilot New. Consult field tooltips there for more info. It is possible to configure:

- how eagerly bros unleash dogs: never, to chase, when hard pressed or at will
- whether they throw nets and backup weapons (Legends)
- whether they throw bombs and flasks and coat weapons with poison
- whether they use bandages
- whether they free themselves and other bros from nets, webs and sleep
- whether they auto reload and recover
- whether badly wounded bros stay back
- whether Autopilot's AI fixes apply to enemies too
- AI debug for auto bros

AI bugs it fixes for auto bros, and for enemies by the setting:

- a default attack weighs every skill against every target, no turn ends idle with a short-range skill picked
- Split Man is valued as it hits
- shooters heed taunt and their targets' value
- necromancers raise the dead more sensibly


## Hotkeys

- `Q` - Switch to Auto
- `H` - Mass Wait Turn
- `N` - Mass Shield Wall
- `X` - Ignore
- `V` - Cancel Auto or Mass Action
- `Enter` / `Esc` - confirm / dismiss a popup dialog


## Compatibility

Is always safe to add or remove. Only uses hooks now, no overwritten files.

Plays nice with:

- Swifter
- Reforged (most active skills are used)
- Legends (many skills used, many not)
- Hardened (plays the lute)
- [Proper Necromancer][necro] (uses Raise Undead and Possess)
- [Proper Druid][druid] (summon, entangle and regrowth)
- Proper Bard (plays the lute, horn and drums)
- Accessory Companions (including Legends)
- Pandora's Hobby (new skills work)
- North Expansion (beat the drums)
- Heroic Scenario Pack
- Fantasy Brothers (only some custom skills will be used)
- NgGH Magic Origins (hired beasts use their skills)
- [Non-Human Recruits][nonhuman] (same)
- Guts (Dragonslayer skills are used)
- Time-Crossing Commando (sniper rifle shots and reload)


## Limitations

AI mode uses military melee and ranged agents to control your bros. Some behaviors and fixes are added on top, see in the next section, however, some behaviors are just not there and I did't have time to implement them myself - doing this as well as testing them is really time consuming.

So, what auto bros won't do currently (probably, not an exhaustive list):

- use active skills from other mods, unless added here (many skills are added though),
- same for custom weapon skills

The last two points might be fixed easy enough if there are behaviors in that mod. So *contact me* to add those to autopilot agent.

Another thing with AI is its evaluation happens in parallel to whatever is shown on the battlefield, i.e. an archer thinks about next move/target, while arrow is still in the air, this may lead to the archer finishing his turn because no AP left, lossing possible +4 AP from Berserk. So enemies dying, zombies raising might not be accounted when a behavior is calculated. It may lead to suprising and funny behavior or on kill effects not used properly as in the archer example. Most often this simply makes game crash, i.e. when that archer tryies to shoot a dead enemy. Autopilot New fixes the vast majority of such crashes.

There is a `::Const.AI.ParallelizationMode` constant in the game, which might be set to false to make many of such crashes/bugs go away, but the delayed effects of some actions, like ranged attacks, will still go in parallel to some thinking, so the archer above will still try to shoot dead enemies, which crashes. Autopilot fixes some of such crashes but not all. Also, setting that to false makes combat slower, everybody takes their time to think, mostly noticable on ranged units.


## Changes from the Original Mod

Aside from better compatibility my modifications to auto bros behavior include:

- better attack default behavior, especially for weapons with several significantly different skills and throwing bros
- use rally the troops, adrenalin, line breaker, lunge, deathblow skills
- pick up a weapon
- throw nets, unleash dogs, beat the drum
- bandage, free and wake allies
- melee bros shoot a bow or sling from the bag
- badly wounded bros stay back while others can fight
- archers rotate out of melee
- guests of a contract fight too, unarmed ones keep safe
- equip a net or a shield from bag (completely new behaviors)
- swap for a new quiver or bundle of javelins from the bag
- much better Raise Undead behavior
- better ranged target selection (no more shooting at geists)
- mind spent fatigue more when thinking of using shield wall, split shield, adrenaline, rotation, knock back and disengage
- specific improvements to 2-tile bros:
    - more active overall, move and attack more, wait less
    - do not hide behind throwing and whip bros
- specific improvements to throwing bros:
    - lock into melee less
    - do not be afraid of throwing over the shoulder of an ally
    - do not move next to an ally to protect him, i.e. like a melee bro
    - account for missile diversion properly
    - step to where there is a clear throw
- some hotkeys added

Support some skills from third-party mods:

- many skills from Reforged are used
- Root, Quick Step, Leap, backup weapon throws and wolves, hounds and bears from Legends
- Poison Pot, Dreadwolf, Spin to Win and some weapon skills from Pandora's Hobby
- Dragonslayer skills from Guts
- the sniper rifle from Time-Crossing Commando
- Laying on Hands from BP Augmenteds
- support custom weapons from CleverFool's mod
- use custom active skills from Heroic Scenario Pack
- beat the barbarian drum from North Expansion
- unleash companions and tame from AC (Accessory Companions)
- some skills from Fantasy Brothers
- many sorts of necromancers will do their thing
- summon beasts, root foes and bestow regrowth for the [Druid][druid] background

Other additions:

- a way to debug AI for bros, not only for enemies
- hand only the active bro to AI from the AI popup
- MSU Mod options to enable and disable some behaviors

Fixes:

- no disappearing buttons or status icons anymore
- removed always active "Run them down" / "It's over" in AI mode
- hide skills and other UI buttons when auto waiting, skipping turn or on AI
- immediately act after switching to auto, no skipping turn anymore
- fixed many many crashes in combat AI
- more compatibility, see above


[NexusMods]: https://www.nexusmods.com/battlebrothers/mods/675
[ModernHooks]: https://www.nexusmods.com/battlebrothers/mods/685
[stdlib]: https://www.nexusmods.com/battlebrothers/mods/676
[modhooks]: https://www.nexusmods.com/battlebrothers/mods/42
[msu]: https://www.nexusmods.com/battlebrothers/mods/479
[original]: https://www.nexusmods.com/battlebrothers/mods/62

[necro]: https://www.nexusmods.com/battlebrothers/mods/775
[druid]: https://www.nexusmods.com/battlebrothers/mods/1061
[nonhuman]: https://www.nexusmods.com/battlebrothers/mods/1326
