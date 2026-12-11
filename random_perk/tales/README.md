# Random Perk — game-scenario tests

- `tale_smoke.nut`: boot, AI battle, days, save/load.
- `tale_ui_roll.nut` (`needs: ui`): the hotkey rolls, three cards show, the picked perk is unlocked; the offer
  survives a reload, passed over perks weigh 1/3, then 1/2; favored perks,
  more for the player character; potential perks weigh 24 / cards in a roll; base skills 10 apart make a bro ranged or melee, the other style perks half as likely; ranged masteries favor Quick Hands, Bags and Belts; vanilla stand-in groups; settings turn off special weights and groups. Passes with `-r mod_reforged` too.
- `tale_ui_reforged.nut` (`needs: ui`): taken perks add +100% to their weapon group, +50% to others.
- `probe_shots.nut`: frames of a roll, to look at the animation; run by name.
