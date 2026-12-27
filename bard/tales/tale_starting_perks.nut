// mode: campaign seed=bbtest-battle fresh=1
// matrix: vanilla, reforged
// mods: mod_bard@dev mod_background_perks@dev mod_msu mod_hooks stdlib@dev
//       reforged: mod_reforged

// A bard may come knowing his own perks, with Starting Perks by Background

test("a lucky bard comes with Music and Rousing, others' chances stay", function (t) {
    local chances = ::BgPerks.chances.minstrel, sure = {};
    foreach (perk, _ in chances) sure[perk] <- 100;
    ::BgPerks.chances.minstrel = sure;
    local bro = ::Tales.recruit("minstrel_background"), skills = bro.getSkills();
    ::BgPerks.chances.minstrel = chances;
    t.eq([skills.hasSkill("perk.bard_music"), skills.hasSkill("perk.bard_rousing"),
          bro.m.PerkPoints, bro.m.PerkPointsSpent, chances.rally_the_troops],
         [true, true, 0, 0, 40], "Music, Rousing, points, spent, Rally the Troops chance");
});
