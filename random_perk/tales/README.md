# Random Perk — game-scenario tests

- `tale_smoke.nut`: boot, AI battle, days, save/load.
- `tale_ui_roll.nut` (`needs: ui`): the hotkey rolls, three cards show, the picked perk is unlocked; the offer
  survives a reload, passed over perks weigh 1/3, then 1/2; favored perks,
  more for the player character; potential perks weigh 9, with Stupid Game 99; base skills 10 apart make a bro ranged or melee, the other style perks half as likely; ranged masteries favor Quick Hands, Bags and Belts; vanilla stand-in groups +100%; settings turn off special weights and groups; druid perks together are in half the offers, necro ones too, and Rally, Fortified Mind, Polearm Mastery and Inspiring Presence in 3/4 with a banner, Supporter, Command and polearm perks x3; the weapon and shield at hand favor their perks; throwing weapons at hand or in the bag their perks, Quick Hands and both pockets x3, any weapon in the bag Quick Hands x2, a heavy one-handed one Bags and Belts x2, none of it once a perk doing the same is taken; with Stupid Game its own weights, by the weapon at hand too. Passes with `-r mod_reforged` and `-r mod_stupid_game@dev` too.
- `tale_ui_reforged.nut` (`needs: ui`): each taken perk adds +100% to its group.
- `probe_shots.nut`: frames of a roll, to look at the animation; run by name.
