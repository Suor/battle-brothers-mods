# Hackflow's Fixes — headless game-scenario tests

Through `~/projects/bbm/bbtales`.

```bash
cd ~/projects/bbm/bbtales
./bbtales.py -j 4 ../mods/fixes/tales/tale_*.nut
```

- `tale_core.nut` (vanilla, with stdlib and without) — the Ammunition tooltip's "Short of N ammo" line, Nimble's armor fatigue line, a hook
  pull completing without a script error, sickness in the roster tooltip with its days left.
- `tale_ru.nut` — `--lang ru`: sickness's days left in Russian.
- `tale_reforged.nut` — Reforged 0.8.18 and 0.9.3: Nimble's and Poise's armor fatigue line is added only before 0.9.3,
  which shows it itself.
- `tale_restore_dropped.nut` — vanilla, Reforged, Legends: with Restore equipment on, a sword dropped in a battle and
  looted goes back on, the spear picked up instead to the stash; a broken shield goes back on once repaired, a load
  between; under Legends it's lost.
- `tale_smoke.nut` — boot, AI battle, days, save/load.
- `tale_new_campaign.nut` — the New Campaign screen restores the settings the last campaign started with.
- `tale_ui_popup.nut` — Esc in the perk unlock popup leaves the character screen open.
- `tale_ui_tooltip.nut` — with MSU's nested tooltips: a tooltip too tall for either side of its element once its
  images load moves to the window's top.
- `tale_ui_event_tooltip.nut` — Reforged 0.8.18 and 0.9.3: a sellsword who leaves in an event, off the roster before its
  screen shows, still has a tooltip on his name.
- `tale_ui_bro_lists.nut` — vanilla, Reforged 0.9.3, Legends, Breditor: a bro's portrait and name listed in a temple,
  training hall, barber, Legends' camp healer and painter and Breditor show his roster tooltip.
- `tale_ui_shop.nut` — V7: Alt+click repair of a whole stash item in a shop changes nothing and throws nothing.
- `tale_free_perks.nut` — Background Bonuses 1.16.1 and our The Shorn, a Shorn campaign: perks given to a bro
  being made keep his perk points, a later unlock spends one.
- `tale_arena_collar.nut` — vanilla, Reforged, Hardened, Legends: an arena collar put on over a dog, taken off or gone
  after the arena fight, a load between or not: the same dog goes back on, not one like it; under Legends it stays off.
- `tale_camera_focus.nut` — `--env game` only: the turn a mortar shell lands, the camera heads to show the impact
  before it whistles down; a blow at the top of the screen is brought out from under the round counter.

Not covered: enemies shown right after a load (rendering), despawning units without a home
settlement.
