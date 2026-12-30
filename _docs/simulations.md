# Balance simulations

Before a series read the log of the past ones, after it add a row: `bard_simulations.md`.

The same battle many times under Autopilot, with one man of the company differing: who wins more.
Run in bbtales' engine (`--env engine`), the result a table of setups ("arms") with wins, ± and what
the man did.

## The company

- As players have it: 12 men with levels, stats, perks and gear that fit each other, a front row of
  shields and one-handers, two-tile weapons behind.
- Everyone whose hands hold no melee weapon has a spare one in the bag: archers, crossbowmen,
  throwers, bards with a lute. A thrower also has a second bundle, an archer a second quiver.
- A setup is a build someone would play. A thrower with Reforged takes Hybridization, as pure or as
  hybrid.
- Setups differ in the thing measured alone: the same man, level-ups and gear, a perk taken costs
  him another one. What differs besides is told with the results.
- Baselines beside the new thing: a shield bearer, a pike, a bannerman.

## The battles

- Vanilla and Reforged are measured and reported apart.
- Enemies are the game's own parties (`::Const.World.Common.addUnitsToCombat`), many kinds: bandits,
  barbarians, orcs, goblins, zombies, ghosts, skeletons, a necromancer, beasts, alps; Reforged's
  strong undead too.
- Resources are tuned per enemy so that the baseline wins about half: at 10% or 90% no setup shows.
- The same seeds for every setup, compared pair by pair: the noise is much lower.

## The results

- Every difference comes with its 95% interval; one within it is "no difference seen", not a win.
- 275 battles a setup give about ±6% wins. Tell apart closer ones only with more seeds.
- Battles hung, timed out or with script errors are counted and explained, not dropped silently.
- Before the long run a few battles by hand: does the man do what the setup is for (throws, plays,
  draws the spare weapon)? A setup the AI can't play measures the AI: say so.
- State which mod versions and commits were measured. After an AI change old numbers aren't
  comparable: rerun the baseline.
