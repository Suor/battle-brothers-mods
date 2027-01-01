# The stand

Fights the same battles under several versions of Autopilot New, in Reforged with The Rogue Vibe,
and tells who wins more, by enemies, landscape and level. General rules are in
`../../docs/simulations.md`.

```bash
python3 _sim/sim.py run base=master new=../mods_wt_foes --track foes --log "circle against thugs"
python3 _sim/sim.py run base=master 'hold=master?Autopilot.HoldRounds=2' --kinds start -n 32
python3 _sim/sim.py run base=master new=../mods_wt_foes --kinds orcs --log "..."  # other enemies
python3 _sim/sim.py run base=master new=../mods_wt_foes --check --log "..."       # the verdict
python3 _sim/sim.py trace base=master --own --kinds thugs -n 6                    # who went where
```

An arm is a name and where its mod is: a worktree, the mod's dir or a git ref, with knobs to set
after `?`, paths from the root table: `Autopilot.HoldRounds=2`, `Autopilot.Weights.NAME=0`. A wrong
path is an error, a wrong name of a weight isn't: the arm just goes as the base, all differences 0.
Each is copied as the run starts, so work on in the worktree.
Threads are taken from the shared queue, `bb.py queue`, `-j 4` by default, more is the most a run
takes: it starts with 4 free. A stopped run goes on where it was if started again: fights are kept
by blocks in `mods/_sim/_work/`, one for all worktrees.

## Companies and enemies

- **Bandits come first**, at two stages, and are the default: they show the basic moves and
  mistakes, others have ways of their own. Then `--kinds` of the rest or `all`: harm there
  switches a move off against them, doesn't reject it.
- `start`: 6, 8 and 10 men of days 3, 10 and 20. The early access origin's three, recruits of the
  near towns and gear of their markets for the money of those days on Expert, `men/start.nut`.
  Days, levels and income are rough estimates.
- The rest: 12 grown men of levels 7, 11 and 15, by the game's cards, `men/grow.nut`.
- Half of the battles begin with our attack, half with theirs: on whom we came may defend, one who
  came on us hardly ever does.
- `--own`: parties as strong as the game makes them, any, not even ones: for the start company, and
  for grown ones by `--kinds` what contracts of 1-3 skulls have against twelve of these levels on
  Expert. Most are won, so they are judged by the cost.
- `--hard`: even battles with foes 1.08 times as strong, the base wins some 3 of 10. They are judged
  by the margin and the risk.
  `--own --kinds thugs`: 7 thugs against 4, 6 and 8 of ours, where Expert players' results are
  known, `../_docs/autopilot_ai/experts_early.md`.

## How battles are chosen

- **Resources of a party** are such that we win about half, by all that was fought before:
  `sim.py strength`. It takes the kind, level, landscape and company into account.
- **Even battles only.** Even so in 40% of battles all 9 setups of a bard's series won or all lost:
  the men met, the map and the party's roll had decided it. Three tries by the base tell such ones
  and they are dropped. `sim.py calibrate` does it, `run` when it lacks some.
- Tries are never compared: the base fights the kept battles anew, 3 times, once for everybody.
  A battle is refought with other rolls, the men, foes and map stay.
- **Gains here are larger than over any battles**: these are the ones where the AI matters. Compare
  odds, they hold better.

## The verdict

- Battles go mixed by kind, side and difficulty, so that a part of them tells of the whole.
- `run` looks 4 times on the way and stops an arm that is surely better or worse (O'Brien-Fleming),
  or can't be of use: at best less than half a man saved or odds ×1.3. `--full` and `--own` don't.
- An arm fought to the end isn't a "no" yet: `run` tells its interval and how many fights it lacks.
  Give more by `--reps`, or by more battles, `-n`. Half a man, ±0.5, takes some 110-150 pairs of a
  start company; of the grown one 130 if the arm changes a fight little, 350 if all of it.
- `--check` takes other battles and other men, `men/check`, kept aside, all of them. Don't tune on
  them.
- The table has odds of a win, men alive, their health (hitpoints and armor, the dead have none) and
  the margin, share of ours alive minus of theirs. Men fallen tell the most from few battles, even
  ones too, so they are what stops an arm; what goes in is decided by odds and men lost.
- The second table is what a battle cost us: dead and maimed (struck down, but lived with a
  permanent injury), injuries of one living and days these heal, hitpoints and armor lost, and
  **risk**. Dead and maimed aren't as rolled but by the chance each of the struck down had to live:
  33 %, 61 with Nine Lives, 89 with Survivor, 0 after a fatality. Risk is chances to be struck down,
  or killed for good, summed over all blows, those missed too. On the average it is the number of
  these with less luck in it. Battles cut as too long have none.
- **Meant and done**, `intent.nut`: of walks to strike, shoot or play, of waits for foes, steps to
  safety and places of an order, how many a fight and how many came true by the end of his next
  turn, why others didn't. Then what is foolish by itself: there and back with nothing done between,
  a turn ended idle with a foe in reach. Counted from the behaviors picked, so for older versions of
  Autopilot New too; why an order is off it says itself, `order.off`. An order that ended by its own
  rule before the lines met is told apart from one not kept.
- **UNFOLLOWED** beside a verdict: the arm did what it is about in too small a part, so its "no use"
  tells nothing of the idea. At best it may save what it saved at best divided by that part, over
  half a man: a rough guess, as if the gain grew with the share. Under 2/3 done is told in any case.
- Then the same by conditions: who attacked, day or level, party, kind, landscape. They tell where
  to switch a move on, but rows are many and one in 20 is off zero by chance (those of under 8
  battles get no mark): check such a one on battles of its own, `--kinds`, `--levels`, `--land`,
  `--party`.
- `--log` adds a row to `../_docs/autopilot_ai/log.md`, with commits and the stand's version.
- Results of another version of the stand, men or common mods (`sim.py pin`) are never mixed in a
  pair. Whole pairs of the older versions `_work/pins/like.json` names for this one count.
- `pin` copies bbtales and the engine too, battles run under these copies. Their new versions,
  as those of the common mods, are taken by `pin` alone.

## The record

`trace` writes a file a fight, a line an event:

`event|round|id|column,row,height|nearest foe,foes beside,hitpoints %,armor %,AP|more`

- `meant`: an intention come to its end: kind, `done` or why not, the round it began, tiles walked
  there and back;
- `man`: side (`ours`, `ally` as a dog let loose, `foe`), class, name, main and off hand, as the
  battle starts or as he comes into it;
- `start`, `end` of a turn, `wait`, `flee`, `rally`; `end` says `holds` when his side defends;
- `skill`, before it is used: its name and tile, then for an attack the target's id, melee or
  ranged and how many of its foes stand beside the target;
- `roll`, for each one attacked: the skill, his id and the chance to hit him;
- `hurt`, for each blow or wound that lands: who did it and by what, hitpoints and armor lost;
- `morale`, for each check: what set it off, the change asked, morale before and after, the
  difficulty, his resolve, friends and foes beside him, the type of the check;
- `death`: the killer's id and skill.
- `think`, each time a beast of Accessory Companions picks what to do: scores of its behaviors, its
  skills with how many foes each may be used on now, its fatigue in %, foes a snake has in range of
  its drag and what is in the way, `may` if nothing.

`Sim.Beasts=3&Sim.Beast=Snake&Sim.BeastLevel=5` gives beasts to men behind, names are of AC's
`TypeList`; an arm with `Sim.Beasts`, 0 too, has Accessory Companions at master.

## New companies

A start company comes from a career of 40 days fought by autopilot, with what it looted and bought,
as it was on days 3, 10, 20 and 40; an item is written with its wear, `armor/gambeson@45`. Grown
ones: `men/mkgrow.py tales OUT 28 42`, run the tales by bbtales, then
`men/mkgrow.py men DIR RUN_DIR...`. Each number is a company of its own, those of `men/check` are
others. With other men the bank of even battles starts over.

Grown companies of levels 11 and 15 have a bannerman in place of the second polearm, `Sim.Second`
puts there another or nobody: `bard`, `none`. Such a man is grown by his role in
`men/seconds_grow.nut`: `men/mkgrow.py tales OUT 0 28 sergeant`, then
`men/mkgrow.py second sergeant RUN_DIR...`. An arm with a bard alone has Proper Bard at master.

`Sim.Mix=SpdTf` is another make-up of a grown company in the same armor, letters are told in
`battle.nut`. It doesn't touch the bank either.

Vibe's level-up cards are dealt without the page, `men/deal.nut`. Its weights come from JS of the
pinned mods: after `sim.py pin` run `men/mktables.py RANDOM_PERK_DIR VIBE_DIR`.
