# Autopilot New — headless game-scenario tests

Real game scripts on modern-bb-engine through `~/projects/bbm/bbtales` (see its README), the mod
zipped from this working tree (HEAD, 8 unreleased commits after 2.9.0). The AI button is pressed
the way the turn bar's button and `Q` do (`onAIButtonPressed` + the popup's Ok), so the bros are
played by **Autopilot's own agents**, not by the runner's `military_melee_agent` hand-over:
`t.battle({player = ...})` with `fight` off, and `tale_core.nut` asserts every bro's agent is
Autopilot's and none was handed over by the runner. Tests named `KB<n>: ...` or `A<n>: ...`
(BUGS.md) describe correct behaviour and fail while the bug is open.

```bash
cd ~/projects/bbm/bbtales
./bbtales.py -j 8 ../mods/autopilot/tales/tale_*.nut               # all, ~75 s
./bbtales.py --isolate -j 12 ../mods/autopilot/tales/tale_*.nut    # one launch per test, ~160 s
./bbtales.py -k A2 ../mods/autopilot/tales/tale_known_bugs.nut     # tests whose name has "A2"
./bbtales.py -j 8 -r mod_autopilot_new==2.9.0 ../mods/autopilot/tales/tale_*.nut   # the same against the released 2.9.0
```

Timings on suor-p1 under other runs' load (2026-12-03). `legends_summons_noap` ×3 is xfail: Legends' own bug, shown
without Autopilot.

Packed and `--isolate` runs give the same statuses and the same assert lines; four packed runs in a
row gave the same statuses and asserts (checked 2026-11-12). Vanilla probes repeat too; Reforged's
AI battles don't (frames, skills used and nets thrown vary, runner README), so the Reforged tests
assert on the agent's setup, not on what the AI rolled. Probes of AI choices may also differ between
packed and isolated runs: an AI battle depends on what the earlier tests of the launch left in memory.

## Files

Vanilla 1.5.2 + Modern Hooks + MSU + stdlib, seed `bbtest-battle`, `fresh=1`; the company is the
early-access start (Bertel: woodcutter's axe, Torkel: light crossbow, Wendel: militia spear and
shield), toughened (`::Tales.toughen`), against 3–4 bandit thugs unless said otherwise.

- `tale_core.nut` — the AI button: Autopilot's agents (`military_ranged` for the crossbowman, `_autopilot`
  mode table), a whole battle won with every bro attacking, no "enemy retreats" dialog on AI,
  control handed back after the battle, two battles in a row; hotkeys through
  `tactical_state.onKeyInput`: `Q` (AI), `V` (cancel, then AI again), `H` (mass wait: everybody
  waits once), `N` (mass shield wall); Ignore button; "Auto Player Characters" off; quick switch
  (bag item as the last skill button, its tooltip, number key and click swap it for 4 AP);
  end-of-turn auto skills (reload, cut an adjacent ally free, bandage self, recover; settings off);
  "Verbose AI" on; the behaviors instantiate, an archer's agent setup (no map needed).
- `tale_behaviors.nut` — Autopilot's behaviors in AI battles: unbag and throw a net (Wendel alone, rooted by the Oath of
  Fortification in round 1, a thug put 2 tiles off: the net is the AI's only move), "Throw Nets" off,
  unbag a shield, dogs `at will` / `never` / `defensive` (the dog's turn bar UI data, KB28),
  a javelin thrower (melee agent, throwing mode), a pike bro, and HEAD's `autopilot_cleanse_ally`
  (cut a netted ally free, bandage a bleeding one).
- `tale_edge.nut` — charm on AI and after (one thug, unkillable until Bertel has acted again, next to him), `V` while charmed, retreat while on AI (KB34), a skill
  hotkey during an Autopilot turn (KB36), a bro bleeding to death while idle with "Verbose AI" on (off the roster and the
  turn bar, the battle goes on).
- `tale_dead_bro.nut` — vanilla, Reforged, Legends 19 and 20: a bro dying on a Wait while not player controlled (left on
  the roster by vanilla; the game also keeps him in the turn bar, unstuck as by hand): gone after the battle, the save
  loads; a struck down one stays.
- `tale_ammo.nut` — ranged weapons and the ammo they shoot (Torkel alone, foes rooted 2 tiles off): bolts swapped in for
  powder, a crossbow without bolts never drawn, a dead crossbow traded for a handgonne with powder.
- `tale_seek_weapon.nut` — a bro with an empty main hand (Bertel alone, foes rooted 6 tiles off) walks to his axe on the
  ground 2 tiles behind him and picks it up, passing a knife next to him; with Engage Melee zeroed he stays; one in the
  bag he draws.
- `tale_minstrel.nut` — a minstrel with a lute and a dagger in the bag (Torkel alone, foes rooted 3 tiles off) keeps the
  lute out; a foe next to him, he draws the dagger and goes back to the lute once the foe is gone; behind fit bros, with
  thugs coming, he ends his turns out of their reach (`::APT.behindLine`, as a wounded bro does in `tale_wounded.nut`).
- `tale_fleeing_front.nut` — a pike bro with a fleeing ally between him and rooted foes advances on them; behind a
  steady ally he keeps the spot.
- `tale_known_bugs.nut` — swap quiver, KB2, KB5, KB6, A1, A2, KB8, KB9, KB10 (+ control), KB4, KB29, A4, A5.
- `tale_kb1_throwing.nut`, `tale_kb1_firelance.nut` — KB1, in a launch of their own (`kb1`): while the bug is there,
  each battle runs to its frame limit.
- `tale_kb31.nut`, `tale_kb31_vanilla.nut`, `tale_kb31_reforged.nut` — KB31 with Autopilot, without it, and with
  Reforged (the test is `lib/kb31_body.nut`).
- `tale_reforged.nut` — Reforged 0.9.3 (bros found by their weapons): an AI battle, KB3
  (+ control; a Recover refused after a skill keeps Unstoppable's stacks), KB12 (no ThrowNet behavior with nets off;
  + control), KB20 (swordstaff), KB35 (button tooltips).
- `tale_recover.nut` — Recover next to a foe: not weighed while fresh, at once with no swing left;
  the last swing fatigue allows goes first, Dodge or not, as swings later count less; surrounded and
  dying, he swings; surrounded and sturdy, Recover outweighs his swing, at most twice its score.
- `tale_recover_reforged.nut` — Recover under Reforged: not while Unstoppable's stacks still give
  swings, outweighs the swing without them when worn out.
- `tale_reforged_vigor.nut` — Reforged's Bestial Vigor: tired and engaged, used after the swing fatigue allows, for
  another; kept while fresh.
- `tale_taunt.nut` — Taunt on a foe that threatens a weaker ally: adjacent (before the thrust), a
  rooted marksman (before Shieldwall), a shooter held by an ally, a rooted pikeman at his range, who
  then hits the taunter; not on a foe next to the taunter alone, nor on one out of his range: he
  strikes the ally anyway; not when a blow likely finishes a foe; a foe on several weaker allies
  weighs as on the weakest one, below an attack; one he taunted already makes another weigh less;
  none for a whole ally in mail, well below the attack for one in light armor, above it for a bare
  one a blow from death; a foe's threat counts only attacks fit for the ally (no Split Shield on a
  bro without a shield); an ally in plate with few HP is safe, one a blow from death weighs more
  than a whole one; no taunt while he'd still walk. The taunted marksman shoots the taunter, and
  with "Fix enemy AI bugs" off someone else, as in vanilla (V14, `../../VANILLA_BUGS.md`).
- `tale_taunt_reforged.nut` — Taunt under Reforged: its defense debuff alone doesn't make a foe next
  to the taunter worth it, nor one that would leave a sturdier ally for him.
- `tale_stress_a.nut`, `tale_stress_b.nut`, `tale_stress_c.nut` — six bros on Autopilot against 25 kinds of foes
  (`::Const.World.Spawn` keys, resources 120): each battle must end with no script error and no turn
  longer than 40 s of game time. All pass.
- `tale_ui_page.nut`, `tale_ui_page_vanilla.nut` — in the real UI page, in jsdom and in Chromium (`// needs: ui`, the
  runner's README): Autopilot's turn bar buttons and their hover tooltips; KB4, and KB4 without Autopilot.
- `lib/helpers.nut` — `::APT` helpers (`// include:`): `::APT.pilot(opts)` is the `player` of
  `t.battle` that presses AI, runs setup steps on player turns, ends the turns of bros left under
  human control, and records a turn longer than `stuckFrames` (2400) in `st.stuck` and ends it, so a
  freeze is reported with the entity and round instead of a timeout.
- `mod_ap_probe/` — a test-only mod (zipped as is) that records every `skill.use()` and every AI
  behavior picked while `::APProbe.on`, with whether the actor was on Autopilot.

## Released 2.9.0 vs HEAD

`run_released.sh`: every bug test above fails on 2.9.0 too, with the same asserts: none of the
findings depends on unreleased code. What differs is HEAD's new features: dog modes (2.9.0 has an
on/off "dogs" setting, so `at will` isn't there), `autopilot_cleanse_ally` and bandages (absent:
both cleanse tests and the bandage part of "end of turn" fail; the bandage test errors on the missing
`AP_CleanseAlly` id and stops its launch).

## Not covered

- UI/JS: the buttons themselves, hiding them on AI, the status bar icons (KB4 is checked at the
  Squirrel UI-data level only and passes there), Enter/Esc on popups (JS keyup), Extra Keybinds' F1–F4.
  The Squirrel handlers the buttons and hotkeys call are driven directly.
- Mods not loadable here: Legends (KB9, KB16, KB21), SSU (KB11), Stronghold (KB8 is checked with a
  vanilla guest), NgGH (KB14), AC (KB15, KB28 beyond vanilla dogs), Hardened (KB33), Druid, Pandora's
  Hobby, Fantasy Brothers, BP (heal_ally's skills). A non-player actor under the player's control
  (Legends summons, NgGH beasts) is stood in for by a bandit thug in the player's faction with a
  player's agent.
- KB7 (Recover while swallowed): a swallowed bro gets no turn in vanilla, so no end of turn to test;
  the Ghouls stress battles pass.
- KB32 (Reforged Kata Step script missing): engine-level "Failed to load script" lines don't reach
  `::logError`; the Reforged AI battle passes.
