# Hackflow's Fixes — bugs found by the scenario tests

Found 2026-11-12 on the working tree (0.5.0, unreleased).

## FX2. stdlib isn't required — low

- The ammo tooltip uses `::std.Text` but stdlib isn't required either (the README's install
  line is commented out).
