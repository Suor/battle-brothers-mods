# Events and Ambitions Delayed Fix — headless game-scenario tests

```bash
cd ~/projects/bbm/bbtales
./bbtales.py -j 4 ../mods/events_delayed_fix/tales/tale_*.nut    # 12 tests, 4 launches, ~11 s
```

- `tale_core.nut` — 20 days at speed 16: events fire, no more than `GlobalMinDelay` allows, selections at most
  hourly; a retinue slot reminder keeps `LastEventTime` and a real event follows within a day; a selection
  that ends with no event because of enemies nearby doesn't restart while they stay, and does once they are
  gone; loading an earlier save in game doesn't keep a stale `LastCheckTime`; one `event_manager.update` per
  frame while walking to a town (vanilla 1.5.2 does it already, the mod doesn't add its own).
- `tale_baseline_events.nut` — the same without the mod: vanilla holds real events for `GlobalMinDelay`
  (2+ days) after the reminder and keeps `LastCheckTime` of the later time after a load.
- `tale_oldgame.nut` — the pre-1.5.1 branch on a game made to look 1.5.0.15 to the mod (`mod_edf_oldgame`):
  its walking update installs, two updates per frame on top of 1.5.2's own.
- `tale_smoke.nut` — boot, AI battle, days, save/load.

`mod_edf_probe` counts updates, selections and fired events, with or without the mod. The reminder and the
no-event selection are set up by a direct `selectEvent()` among chosen events: the chance roll can't be steered
through the game.

`probe_rate.nut` and `probe_rate_baseline.nut` (~80 s with `-j 2`, not in the suite): the event rate on 6 seeds
× 30 days, with and without the mod, as PROBE lines. On 2026-11-29: 32 vs 31 events picked by selection, 46 vs 46
fired in all.

Not covered: a real 1.5.1.x game.
