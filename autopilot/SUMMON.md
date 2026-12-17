# Summons: the druid's beast and the dogs share what they see

## User requests

- `FIX.md`: "join unleash/druid_summon"
- "on druid, if there are those running or we need protection or other cases from unleash will he summon?"
- "I wonder if we should join or just make lib funcs, so that say we can reuse some behaviors for druid summon. This is
  framework/lib, they call us/we call them distinction"
- "write it to some plan, like SUMMON.md, but, yes lib is better, will get to the thing later though"

## Facts

- Unleash (`autopilot/scripts/ai/autopilot_unleash_dog.nut`) scores by the situation: a rout to chase (2+ fleeing foes),
  more foes than friends next to the bro, the bro wounded with a foe adjacent, weak foes within 7 tiles (goblins, geists,
  alps, spiders, ranged, fleeing, foes under 25% HP), and "play with the dog" at full AP. The `dogsMode` setting picks
  among never / chase / defensive / at will (`autopilot/scripts/!mods_preload/mod_autopilot_new.nut:49`).
- Summon (`autopilot/scripts/ai/autopilot_summon_beast.nut`) has none of these: with the Hatch perk it summons on any
  free tile at double score, without it only when the nearest foe is within the druid's ideal range
  (`autopilot/autopilot/beasts.nut`, `summonSpot`); `dogsMode` doesn't apply to it
  (`autopilot/autopilot/hooks/player.nut:220`).
- The druid's summon has one charge a battle; Hatch banks a new one every third round
  (`druid/scripts/skills/actives/druid_summon_beast.nut:77-78`). A dog comes from an item the bro carries.
- Both already share `summonSpot`: the tile toward the nearest foe and the eagerness by its distance.

## Plan

### Goals

The druid summons in the situations a dog is unleashed in, where they fit a single precious charge.

### Decisions

- **Library, not a joined behavior.** Unleash and Summon stay two behaviors; the situation checks move next to
  `summonSpot` as functions both call, each returning a weight or zero. The behaviors differ in their decisions (charges,
  Hatch, item vs skill), so one behavior with flags would mix their control flow.

### Stages

1. Move unleash's situation checks into the library, unleash composing them as now. Check: autopilot's tales pass
   unchanged, unleash scores the same in them.
2. Summon composes the same checks for a druid. Check: tales where a druid without Hatch summons on a rout, when
   outnumbered and when wounded, and holds the charge with foes far off.

### Open questions

- Q1. Which of unleash's cases fit the druid without Hatch, whose summon is a single charge: "play with the dog" surely
  not, chasing a rout maybe not.
- Q2. Does `dogsMode` govern the druid's summon too, or is it the dogs' setting alone?
