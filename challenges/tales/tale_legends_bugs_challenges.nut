// mode: campaign seed=bbtest-battle fresh=1
// matrix: legends19, legends20
// mods: mod_challenges@dev stdlib@dev
//       legends19: mod_legends==19.4.23
//       legends20: mod_legends==20.0.0
// include: lib/helpers.nut legends/level_up_body.nut

// Challenges on real Legends 19.4.23 and 20.0.0.

// KNOWN_BUGS "Others": "can't level up bros, no button" with Legends. The button is the character screen's JS;
// headless only the UI data it is built from can be checked (same values in tale_legends_control_challenges.nut).
test("CH-KB1 legends: a bro with level-ups gets level-up data for the UI", function (t) {
    local d = ::CHL_levelUpData();
    t.probe("ui data", d);
    t.eq([d.levelUps > 0, d.hasLevelUpValues], [true, true], "[has level-ups, levelUp values in the UI data]");
});

// CH-L1: Legends replaces retinue_manager.getFollowersForUI per instance (mods_hookNewObject),
// shadowing a class hook on it, so banned followers were still offered.
// Legends 20 hires camp upgrades instead and hides every follower: the bans are locked, as under Pandora's Hobby.
local legends20 = ::Tales.factor("legends20");
local skip = @(_name, _fn) null;
(legends20 ? skip : test)("CH-L1: banned followers are left out of the hire list under Legends", function (t) {
    local all = ::CHT.hireIDs();
    local banned = ::CHT.with({"ban_follower.cook": true, "ban_follower.scout": true}, ::CHT.hireIDs);
    t.probe("getFollowersForUI source", ::World.Retinue.getFollowersForUI.getinfos().src);
    t.eq([all.find("follower.cook") != null, all.find("follower.scout") != null], [true, true], "offered by default");
    t.eq(banned, all.filter(@(_, id) id != "follower.cook" && id != "follower.scout"), "cook and scout gone");
});

// CH-L2: Legends replaces these wholesale, so Challenges must wrap on top of it
test("CH-L2: Challenges' hooks wrap Legends' replacements", function (t) {
    local src = @(_f) _f.getinfos().src;
    t.eq({
        getValue = src(::new("scripts/items/supplies/bread_item").getValue),
        getDailyCost = src(t.roster()[0].getDailyCost),
        updateStrength = src(::World.State.getPlayer().updateStrength),
        gatherLoot = src(::new("scripts/states/tactical_state").gatherLoot),
    }, {getValue = "challenges/costs.nut", getDailyCost = "challenges/costs.nut",
        updateStrength = "challenges/enemies.nut", gatherLoot = "challenges/loot.nut"}, "outermost wrapper of each");
});

(legends20 ? test : skip)("legends 20: follower bans locked", function (t) {
    t.eq(::Challenges.Followers.map(@(f) ::CHT.setting("ban_" + f[0]).isLocked()), ::Challenges.Followers.map(@(_) true),
         "every ban locked");
});
