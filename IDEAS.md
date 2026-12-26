# Ideas

## AC

1. Companions in the combat results screen. Shown when unleashed or leveled up during the battle,
   with the same stats as a bro: kills, damage dealt and received, XP. A level-up shows the
   vanilla level-up overlay plus two icons: the quirk gained, and an up arrow with a tooltip of
   the attributes raised and by how much. A companion killed in battle shows as dead. Wanted
   because pets' levels go unnoticed: nobody sees what a companion gained.
   - Not shown: a companion that only got XP, neither unleashed nor leveled.
   - Level-up: vanilla `leveled_up.png` with our own tooltip (vanilla's tells to pick a perk), an
     icon per quirk gained, one arrow (Keener-like) summing up all attribute gains.
   - Portrait: the battlefield sprites, as `tacticalentity(...)` for a bro. A dead one gets a
     corpse stub, as vanilla's `player_corpse_stub`, in our own casualty roster.
   - Struck down but kept (our dog_love in `3rdparty/dog_love`): red outline, as a bro with a
     fresh permanent injury. Killed for good: shown dead, maybe added to the obituary.
   - Tome-raised undead: one row, all their portraits overlapping with offsets.

## Necro

1. Nerf raising. Necro either dies early or carries the whole battle; big fights (20 vs 40) are
   his best: beasts get killed, the undead are endless.
   - Charges, as the Druid's Hatch: start a battle with 1, 2 at level 3, 3 at level 7, gain more
     over time. Stops tanking with endless raised. Favoured by both of us.
   - Cap on controlled undead: 1, 2 at level 3, ... 4 at level 11. Likely weak: with 2-3 raised
     the battle is usually won, Possess and a spear may pay off more than raising more.
   - Raise range of 1 tile: kills non-melee builds and probably works badly on autobattle.
   Open: balance for autobattle or manual play?

## Druid

1. A summoner druid is too strong as well, maybe less so than necro.

## Bard

The bannerman keeps the company from breaking, the bard restores strength and lifts what ails it:
don't bring him closer to a bannerman.

1. Songs besides Play Lute, one a round among them all. Maybe behind perks, not given at once.
   - Steady rhythm: poison, bleeding and weakness last a turn less. Not cured outright, or
     antidotes and bandages lose their worth.
   - March: allies near walk for less fatigue or get initiative for the next round. Gives him
     something to do before the lines meet.
   - Mocking: a foe near hits worse or loses initiative. No use against undead.
   - Dance: an ally near gets 2-3 more AP, for the bard's whole turn. The strongest and the
     riskiest for balance.
   - Lullaby: a chance to put a living foe to sleep. Close to what alps do.
2. Background Bonuses: its minstrel eases 3 fatigue of everybody each turn for nothing, next to
   Play Lute this doesn't read well. Maybe take it away when both mods are on.

## Autopilot

1. Engage melee for one frail in the front line: no shield, light armor or low defense, as a bard
   with a horn and a sword. Now he charges like the rest and dies first.
   - Comes in after the others, to a foe already held by an ally.
   - Picks a tile next to a single foe, steps back once more of them get to him.
   - Not a skirmisher or a backliner: he fights each turn, his weapon only reaches a tile.
