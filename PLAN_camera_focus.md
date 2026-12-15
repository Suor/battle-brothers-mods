# Camera: show the actor and the target before an AI action

## Problem

With the camera zoomed in, AI actions (enemies' and autopiloted bros') happen off-screen: the actor or the target
isn't in view. Caught on x1 by a wrapper on `skill.use` (2026-12-14, zoom 0.77, AlwaysFocusCamera off), 10 cases:
7 with the target off-screen (mostly ranged, 5–7 tiles), 3 with the actor off-screen. The cause: V9 in
`VANILLA_BUGS.md`.

## Fix

Independent of the AlwaysFocusCamera setting ("Always Focus AI Movement"), in the spirit of its "off" mode:

1. Actor and target both on screen: the camera doesn't move, no change from vanilla.
2. Either is off-screen: move the camera to frame both (the middle between them), the action waits until it stops.
3. Both don't fit (a long shot zoomed in): show the target.

A target may be a tile, not an actor (a necromancer raising a corpse).

## Open

- Where: `agent.isReady` or a wrapper on the skill use; which mod (Fixes?).
- `agent.think` moves the camera only for `!isPlayerControlled()` actors: check how autopiloted bros fare.
