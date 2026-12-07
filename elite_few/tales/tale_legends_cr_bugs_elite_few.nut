// mode: campaign seed=bbtest-battle fresh=1
// matrix: legends19, legends20
// mods: mod_clever_recruiter==2.1.8 mod_elite_few@dev stdlib@dev
//       legends19: mod_legends==19.4.23
//       legends20: mod_legends==20.0.0
// include: lib/helpers.nut lib/cr_bugs_body.nut

test("EF-KB8 cr218: CR's temp player with Elite Few on all masters builds without an error", ::EFCR.tempPlayer);
test("EF-KB8 cr218: a town's recruits refresh with Elite Few on all masters", ::EFCR.refresh);
test("EF2 cr218: Elite Few rolls a recruit's master once", ::EFCR.masterOnce);
