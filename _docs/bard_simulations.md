# Proper Bard: log of balance simulations

Read it before a new series, add a row after. Rules are in the workshop's `docs/simulations.md`. Raw
results and stands are in `bard/gfx/bard/_gen/sims/` (not in git), a series is a `bal*` dir there.

## Setups to use

- **Horn: a hybrid or a thrower**, a sword in the bag. In the first row a horn man with a sword and
  no shield gains little, so he never stands for "the horn". If measured, he is a man for it: high
  Melee Defense, and the AI keeps him out of the thick of it.
- **Lute**: second row, a sword in the bag.
- **Drum**: second row, a sword in the bag.
- Baselines: nobody, a pike for the second row, a sword and shield for the first, the same thrower
  or hybrid without a horn.
- Music taken in all. Reforged gives Recover to everybody, no perk is spent on it there.
- **Balanced now: Reforged with The Rogue Vibe only**, levels 11 and 15. Men are grown by its own
  level-up cards, a perk is taken only from those offered (`bal21/grow.nut`, dumped to `men.nut`).
  Bards are minstrels, a baseline is the same man without Music and Rousing: another perk offered
  at that level instead.
- Rousing: two AIs, one plays it for foes in reach the +30 Initiative overtakes, Dodge and
  Overwhelm, the other just takes turns with the song.

## Series

Wins %, ± is about 6 at 275-336 battles a setup.

| Date | Dir | Company | Battles a setup | Vanilla | Reforged |
| --- | --- | --- | --- | --- | --- |
| 12-25 | balance | hand-set stats, level 6 | 280 | nobody 35, pike 47, lute 49, banner 52, Rally 60 | - |
| 12-26 | bal5 | same | 275 | pike 49, lute 58, lute and Rousing 61, Rally 65 | - |
| 12-26 | bal8-11 | same | 275 / 375 | horn thrower 65, lute 61-63, horn hybrid 58, horn swordsman 52, thrower 43-51, hybrid 49, swordsman 47 | Rally 70, lute 64-66, horn thrower 60-63, horn hybrid 59, horn swordsman 56, pike 54, thrower 52, hybrid 52, swordsman 52 |
| 12-29 | bal13 | same | 264 / 359 | lute 64, pike 55, drum 49, drum and trance 51 | lute 70, pike 60, drum 50, drum and trance 57 |
| 12-29 | bal14 | same | 264 / 358 | horn hybrid 63, horn swordsman 59, shield 49 | horn hybrid 64, horn swordsman 57, shield 56 |
| 12-29 | bal16 | grown by levels, 8 and 11 | 336 | lute 53, pike 48, trance 42, drum 40 | pike 49, lute 48, trance 42, drum 37 |
| 12-30 | bal17, bal19 | same, songs AI of `bard-ai` | 336 | lute 60, horn swordsman 52, pike 50, shield 48, trance 45, drum 43, nobody 38 | lute 52, pike 48, shield 45, trance 44, horn swordsman 43, drum 36, nobody 36 |
| 12-30 | bal21, 4 easy blocks | Vibe men, 11 and 15 | 96 | - | horn hybrid 86 (without the horn 72), lute 82, lute and Rousing 86, thrower 81, horn thrower 77, horn swordsman 75-82, pike 78, shield 77 |
| 12-30 | bal21, 4 hard blocks | Vibe men, 11 and 15, no Bash on the lute | 96 | - | horn hybrid 25 (without the horn 23), lute 26, lute and Rousing 24, thrower 20, horn thrower 20, horn swordsman 19-23, pike 21, shield 28 |
| 12-30 | bal21, 10 even blocks | the same | 240 | - | horn hybrid 48 (without the horn 39), lute 44, lute and Rousing 44, thrower 44, horn thrower 46, horn swordsman 40-42, pike 42, shield 42 |
| 12-30 | bal21, all three | the same | 432 | - | gains: horn to a hybrid +9±5, to a thrower -1±4; lute over pike +3±4; horn swordsman over shield -3±4; honest Rousing +1±3; the swordsman: "no walking to a foe if the song is worth more" -2±4.5 (`man` over `manW`), never walking to melee +2±4 (`manH` over `man`) |
| 12-31 | bal21, men with their own trees and stars, strength rolled by fight | Vibe men, 11 and 15 | 288 | 44 | horn hybrid 44 (without the horn 45), lute 46, thrower 42, horn thrower 49, horn swordsman 44-47, pike 40, shield 44; lute over pike +6±4 by seeds, horn to a thrower +7±7, to a hybrid -1±4 |
| 12-31 | bal21, all 33 seeds | the same, by seeds | 792 | - | lute over pike +4±3, horn to a hybrid +5±3 (none in the last series), to a thrower +3±3, horn thrower over pike +4±3; horn swordsman over shield -1±3; never walking to melee +2±3 |
| 12-31 | bal21, foes attack, seeds 6000-6001 | the same, pike only | 48 | - | 41 battles the same to the last number as when we attack; 7 differ, all with bandits, nomads or barbarians, the same winner and as many of ours alive in each: no series of it |
| 01-01 | stand `_sim`, geists, 64 even battles x2 | Vibe men, 7, 11 and 15 | 128 | - | lute and Rousing 43, pike 39, a sergeant with a standard and Rally 74; men alive over the pike +0.8±0.9 and +3.4±1.1 |

Everything above was fought before bbtales 5780de4 and the engine afc7dc6 of 12-31: the same seeds give
other battles since, so don't compare new runs with these, fight the base again.

Between series numbers aren't compared: companies, enemies and the AI differ.

## Mistakes made

- **Rousing on lute and horn was never measured before bal20**: the AI played it 0.02-0.06 times a
  battle, only to shake something off, never for the Initiative. "No gain from Rousing" is void.
- **bal17 and bal19 took the horn by a swordsman**, though bal8-11 had shown a thrower gains more.
- **Reforged men of level 11 spent a perk on Recover** in bal16-19.
- **"Blows made" counted hits**: a skill's `use` returns false on a miss. Wins are not affected.
- **Average fatigue of the company hides the tired**: the back row and two-handers are fresh while
  men with shields end turns at 70-80%. Look by role, at the end of a turn, and at missed second
  blows.
- The trance at half fatigue did nothing in vanilla: weapon skills overwrite the multiplier set
  through MSU. It has to be done in `getFatigueCost`.
- **A thrower without a horn drew his sword on the first turn and ran at the foes alone**, all
  throwers before bal21 did if they had one: the gain of a horn over the same man is overstated in
  bal8-14. A free throw by Reforged's Opportunist froze his turn, too. Both fixed in `bard-ai`.
- Throws are counted for the first bundle only, a new one has skills of its own.
- **The first 4 blocks of bal21 were too easy**, 80% won, nomads always: little room for a gain to
  show. The enemies' resources were raised by the wins of each fight, aiming at a half.
- **The next 4 were too hard**, 23% won: resources were guessed from one point, while +15-25% of
  them turns 90% of wins into 10%. Take the middle between two measured strengths, by each fight.
- **bal21's men lost their perk trees and stars between growing and fighting**: stats, traits and
  perks were those grown, the tree a random one. Professional and Weapon Master, which give perks by
  the tree, worked wrong. A quarter of the men of level 15 also took a mastery of a foreign weapon.
- **One roll of enemies' strength for all 24 fights of a seed in bal21**: wins went from 9% to 77% by
  seed, "too easy" and "too hard" blocks were partly that. Differences are fair, ± by seeds is the same.
  Lost trees and stars changed nothing seen: 3 wins of 48 with them, 5 without on the same seeds.
- **All battles here are started by us**, `t.battle` knows no other way: foes may hold their ground
  then. Those who attack the company nearly always come on, that isn't measured.
- Rousing valued by what it gives is played 0.2-0.5 times a battle: a horn with it is the same man
  measured twice.
- An old series left running took half of the cores: stop it by pid before a new one.
- An AI tuned on some seeds gains less on others: a tuned value is checked on new ones.

## Before a long run

1. The setups are the best known from the table above.
2. In a few battles count what the setup is for: songs of each kind, throws, blows.
3. Watch one with `--watch`, see the men's screens.
